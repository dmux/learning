# Módulo 04 - Serviços Essenciais

## Objetivos de Aprendizagem

Ao final deste módulo, você será capaz de:

- Trabalhar com AWS Lambda no LocalStack
- Configurar API Gateway
- Integrar múltiplos serviços
- Debuggar aplicações serverless localmente
- Criar uma aplicação completa

---

## Preparação

Certifique-se de que o LocalStack está rodando com Lambda habilitado:

```bash
# Parar LocalStack se estiver rodando
localstack stop

# Iniciar com configuração para Lambda
LAMBDA_EXECUTOR=docker localstack start

# Verificar se Lambda está disponível
curl -s http://localhost:4566/health | jq '.services.lambda'
```

---

## Trabalhando com AWS Lambda

### Criando sua Primeira Função Lambda

Vamos criar uma função Lambda simples em Python:

```bash
# Criar diretório do projeto
mkdir lambda-exemplo
cd lambda-exemplo

# Criar função Python
cat > lambda_function.py << 'EOF'
import json
import boto3
from datetime import datetime

def lambda_handler(event, context):
    """
    Função Lambda que processa um evento e salva em DynamoDB
    """

    # Log do evento recebido
    print(f"Evento recebido: {json.dumps(event)}")

    try:
        # Conectar ao DynamoDB (LocalStack)
        dynamodb = boto3.resource('dynamodb',
                                endpoint_url='http://host.docker.internal:4566',
                                region_name='us-east-1')

        table = dynamodb.Table('eventos')

        # Extrair dados do evento
        nome = event.get('nome', 'Desconhecido')
        mensagem = event.get('mensagem', 'Sem mensagem')

        # Salvar no DynamoDB
        response = table.put_item(
            Item={
                'id': context.aws_request_id,
                'nome': nome,
                'mensagem': mensagem,
                'timestamp': datetime.now().isoformat(),
                'source': event.get('source', 'unknown')
            }
        )

        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': f'Evento processado com sucesso para {nome}',
                'id': context.aws_request_id
            })
        }

    except Exception as e:
        print(f"Erro: {str(e)}")
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': f'Erro interno: {str(e)}'
            })
        }
EOF
```

### Criando Package da Função

```bash
# Criar requirements.txt
cat > requirements.txt << 'EOF'
boto3>=1.26.0
EOF

# Criar script de build
cat > build.sh << 'EOF'
#!/bin/bash
rm -rf package lambda-deployment.zip
pip install -r requirements.txt -t package
cp lambda_function.py package/
cd package && zip -r ../lambda-deployment.zip . && cd ..
EOF

chmod +x build.sh
./build.sh
```

### Preparar DynamoDB

Primeiro, vamos criar a tabela que a Lambda vai usar:

```bash
# Alias para facilitar
alias awslocal="aws --profile localstack --endpoint-url=http://localhost:4566"

# Criar tabela de eventos
awslocal dynamodb create-table \
    --table-name eventos \
    --attribute-definitions \
        AttributeName=id,AttributeType=S \
    --key-schema \
        AttributeName=id,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST
```

### Deploy da Função Lambda

```bash
# Criar IAM role (necessário mesmo no LocalStack)
awslocal iam create-role \
    --role-name lambda-execution-role \
    --assume-role-policy-document '{
        "Version": "2012-10-17",
        "Statement": [
            {
                "Effect": "Allow",
                "Principal": {"Service": "lambda.amazonaws.com"},
                "Action": "sts:AssumeRole"
            }
        ]
    }'

# Criar função Lambda
awslocal lambda create-function \
    --function-name ProcessarEvento \
    --runtime python3.9 \
    --role arn:aws:iam::123456789012:role/lambda-execution-role \
    --handler lambda_function.lambda_handler \
    --zip-file fileb://lambda-deployment.zip \
    --timeout 30

# Verificar se foi criada
awslocal lambda list-functions
```

### Testando a Função Lambda

```bash
# Criar evento de teste
cat > evento-teste.json << 'EOF'
{
    "nome": "João Silva",
    "mensagem": "Teste da função Lambda no LocalStack",
    "source": "manual-test"
}
EOF

# Invocar função
awslocal lambda invoke \
    --function-name ProcessarEvento \
    --payload file://evento-teste.json \
    --cli-binary-format raw-in-base64-out \
    response.json

# Ver resposta
cat response.json

# Verificar se salvou no DynamoDB
awslocal dynamodb scan --table-name eventos
```

---

## Configurando API Gateway

### Criando REST API

```bash
# Criar API REST
API_ID=$(awslocal apigateway create-rest-api \
    --name 'API-Eventos' \
    --description 'API para processar eventos via Lambda' \
    --output text --query 'id')

echo "API ID: $API_ID"

# Obter root resource ID
ROOT_ID=$(awslocal apigateway get-resources \
    --rest-api-id $API_ID \
    --output text --query 'items[0].id')

echo "Root Resource ID: $ROOT_ID"
```

### Criando Resource e Method

```bash
# Criar resource /eventos
RESOURCE_ID=$(awslocal apigateway create-resource \
    --rest-api-id $API_ID \
    --parent-id $ROOT_ID \
    --path-part eventos \
    --output text --query 'id')

echo "Resource ID: $RESOURCE_ID"

# Criar method POST
awslocal apigateway put-method \
    --rest-api-id $API_ID \
    --resource-id $RESOURCE_ID \
    --http-method POST \
    --authorization-type NONE

# Configurar integração com Lambda
awslocal apigateway put-integration \
    --rest-api-id $API_ID \
    --resource-id $RESOURCE_ID \
    --http-method POST \
    --type AWS_PROXY \
    --integration-http-method POST \
    --uri arn:aws:apigateway:us-east-1:lambda:path/2015-03-31/functions/arn:aws:lambda:us-east-1:123456789012:function:ProcessarEvento/invocations

# Configurar response
awslocal apigateway put-method-response \
    --rest-api-id $API_ID \
    --resource-id $RESOURCE_ID \
    --http-method POST \
    --status-code 200

# Deploy da API
awslocal apigateway create-deployment \
    --rest-api-id $API_ID \
    --stage-name dev
```

### Testando API Gateway

```bash
# URL da API
API_URL="http://localhost:4566/restapis/$API_ID/dev/_user_request_/eventos"

echo "URL da API: $API_URL"

# Testar POST
curl -X POST $API_URL \
    -H "Content-Type: application/json" \
    -d '{
        "nome": "Maria Santos",
        "mensagem": "Teste via API Gateway",
        "source": "api-gateway"
    }'

# Verificar no DynamoDB
awslocal dynamodb scan --table-name eventos --output table
```

---

## Integrações Avançadas

### Lambda + SQS + SNS

Vamos criar um sistema onde:

1. API Gateway → Lambda
2. Lambda → SQS (para processamento assíncrono)
3. SQS → outra Lambda → SNS (notificação)

#### Passo 1: Criar Recursos SQS e SNS

```bash
# Criar fila SQS
QUEUE_URL=$(awslocal sqs create-queue \
    --queue-name processamento-eventos \
    --output text --query 'QueueUrl')

# Criar tópico SNS
TOPIC_ARN=$(awslocal sns create-topic \
    --name notificacoes-eventos \
    --output text --query 'TopicArn')

echo "Queue URL: $QUEUE_URL"
echo "Topic ARN: $TOPIC_ARN"
```

#### Passo 2: Atualizar Lambda Principal

```bash
cat > lambda_function_v2.py << 'EOF'
import json
import boto3
from datetime import datetime

def lambda_handler(event, context):
    """
    Função Lambda que processa evento e envia para SQS
    """
    print(f"Evento recebido: {json.dumps(event)}")

    try:
        # Conectar aos serviços
        dynamodb = boto3.resource('dynamodb',
                                endpoint_url='http://host.docker.internal:4566')
        sqs = boto3.client('sqs',
                          endpoint_url='http://host.docker.internal:4566')

        # Processar dados do API Gateway
        if 'body' in event:
            body = json.loads(event['body'])
        else:
            body = event

        nome = body.get('nome', 'Desconhecido')
        mensagem = body.get('mensagem', 'Sem mensagem')

        # Salvar no DynamoDB
        table = dynamodb.Table('eventos')
        event_id = context.aws_request_id

        table.put_item(
            Item={
                'id': event_id,
                'nome': nome,
                'mensagem': mensagem,
                'timestamp': datetime.now().isoformat(),
                'status': 'processando'
            }
        )

        # Enviar para SQS para processamento assíncrono
        sqs.send_message(
            QueueUrl='http://host.docker.internal:4566/000000000000/processamento-eventos',
            MessageBody=json.dumps({
                'event_id': event_id,
                'nome': nome,
                'mensagem': mensagem,
                'action': 'notify'
            })
        )

        return {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            'body': json.dumps({
                'message': f'Evento {event_id} iniciado para {nome}',
                'id': event_id,
                'status': 'processando'
            })
        }

    except Exception as e:
        print(f"Erro: {str(e)}")
        return {
            'statusCode': 500,
            'headers': {'Content-Type': 'application/json'},
            'body': json.dumps({'error': str(e)})
        }
EOF

# Atualizar função
cp lambda_function_v2.py package/lambda_function.py
cd package && zip -r ../lambda-deployment-v2.zip . && cd ..

awslocal lambda update-function-code \
    --function-name ProcessarEvento \
    --zip-file fileb://lambda-deployment-v2.zip
```

#### Passo 3: Criar Lambda de Notificação

```bash
cat > notification_lambda.py << 'EOF'
import json
import boto3

def lambda_handler(event, context):
    """
    Processa mensagens SQS e envia notificações SNS
    """
    print(f"Processando mensagens SQS: {json.dumps(event)}")

    try:
        dynamodb = boto3.resource('dynamodb',
                                endpoint_url='http://host.docker.internal:4566')
        sns = boto3.client('sns',
                          endpoint_url='http://host.docker.internal:4566')

        table = dynamodb.Table('eventos')

        # Processar cada mensagem SQS
        for record in event['Records']:
            message = json.loads(record['body'])
            event_id = message['event_id']
            nome = message['nome']

            # Atualizar status no DynamoDB
            table.update_item(
                Key={'id': event_id},
                UpdateExpression='SET #status = :status',
                ExpressionAttributeNames={'#status': 'status'},
                ExpressionAttributeValues={':status': 'concluído'}
            )

            # Enviar notificação SNS
            sns.publish(
                TopicArn='arn:aws:sns:us-east-1:123456789012:notificacoes-eventos',
                Message=f'Evento processado com sucesso para {nome}',
                Subject=f'Processamento Concluído - {event_id}'
            )

        return {
            'statusCode': 200,
            'body': json.dumps('Notificações enviadas')
        }

    except Exception as e:
        print(f"Erro: {str(e)}")
        raise e
EOF

# Criar package para função de notificação
mkdir -p notification-package
cp notification_lambda.py notification-package/lambda_function.py
cd notification-package && zip -r ../notification-deployment.zip . && cd ..

# Criar função de notificação
awslocal lambda create-function \
    --function-name NotificarEvento \
    --runtime python3.9 \
    --role arn:aws:iam::123456789012:role/lambda-execution-role \
    --handler lambda_function.lambda_handler \
    --zip-file fileb://notification-deployment.zip
```

#### Passo 4: Configurar Event Source Mapping

```bash
# Conectar SQS com Lambda de notificação
awslocal lambda create-event-source-mapping \
    --event-source-arn arn:aws:sqs:us-east-1:123456789012:processamento-eventos \
    --function-name NotificarEvento \
    --batch-size 10
```

### Testando o Sistema Completo

```bash
# Testar via API Gateway
curl -X POST $API_URL \
    -H "Content-Type: application/json" \
    -d '{
        "nome": "Sistema Completo",
        "mensagem": "Testando integração completa",
        "source": "integration-test"
    }'

# Aguardar um pouco para processamento assíncrono
sleep 5

# Verificar DynamoDB (deve mostrar status 'concluído')
awslocal dynamodb scan --table-name eventos --output table

# Verificar se mensagens foram processadas
awslocal sqs get-queue-attributes \
    --queue-url $QUEUE_URL \
    --attribute-names ApproximateNumberOfMessages
```

---

## Monitoramento e Debugging

### Visualizando Logs

```bash
# Ver logs da Lambda principal
awslocal logs describe-log-groups

# Criar log group se não existir
awslocal logs create-log-group --log-group-name /aws/lambda/ProcessarEvento

# Ver streams de log
awslocal logs describe-log-streams --log-group-name /aws/lambda/ProcessarEvento

# Ver logs (substitua STREAM_NAME)
# awslocal logs get-log-events \
#     --log-group-name /aws/lambda/ProcessarEvento \
#     --log-stream-name STREAM_NAME
```

### Debugging com LocalStack

```bash
# Ativar debug mode
DEBUG=1 localstack start

# Ver logs em tempo real
docker logs -f localstack_main

# Verificar status detalhado
curl http://localhost:4566/_localstack/health | jq .
```

---

## Projeto Prático: Sistema de Blog

Vamos criar um sistema de blog completo:

### Arquitetura

```mermaid
graph TD
    A[API Gateway] --> B[Lambda CRUD Posts]
    B --> C[(DynamoDB)]

    A --> D[Lambda Upload Imagem]
    D --> E[S3 Bucket]

    B --> F[SQS Queue]
    F --> G[Lambda Processar]
    G --> H[SNS Topic]
    H --> I[Notificações]
```

### Setup

```bash
mkdir blog-system
cd blog-system

# Criar tabela de posts
awslocal dynamodb create-table \
    --table-name blog-posts \
    --attribute-definitions \
        AttributeName=id,AttributeType=S \
        AttributeName=author,AttributeType=S \
    --key-schema \
        AttributeName=id,KeyType=HASH \
    --global-secondary-indexes \
        IndexName=author-index,KeySchema='[{AttributeName=author,KeyType=HASH}]',Projection='{ProjectionType=ALL}',ProvisionedThroughput='{ReadCapacityUnits=5,WriteCapacityUnits=5}' \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5

# Criar bucket para imagens
awslocal s3 mb s3://blog-images

# Recursos para notificações
awslocal sqs create-queue --queue-name blog-notifications
awslocal sns create-topic --name blog-updates
```

### Lambda CRUD de Posts

```python
# blog_lambda.py
import json
import boto3
import uuid
from datetime import datetime

dynamodb = boto3.resource('dynamodb', endpoint_url='http://host.docker.internal:4566')
table = dynamodb.Table('blog-posts')

def lambda_handler(event, context):
    http_method = event['httpMethod']

    try:
        if http_method == 'GET':
            return get_posts(event)
        elif http_method == 'POST':
            return create_post(event)
        elif http_method == 'PUT':
            return update_post(event)
        elif http_method == 'DELETE':
            return delete_post(event)
        else:
            return {
                'statusCode': 405,
                'body': json.dumps({'error': 'Método não permitido'})
            }
    except Exception as e:
        return {
            'statusCode': 500,
            'body': json.dumps({'error': str(e)})
        }

def get_posts(event):
    # Listar todos os posts ou filtrar por autor
    query_params = event.get('queryStringParameters') or {}

    if 'author' in query_params:
        response = table.query(
            IndexName='author-index',
            KeyConditionExpression='author = :author',
            ExpressionAttributeValues={':author': query_params['author']}
        )
    else:
        response = table.scan()

    return {
        'statusCode': 200,
        'headers': {'Content-Type': 'application/json'},
        'body': json.dumps(response['Items'], default=str)
    }

def create_post(event):
    body = json.loads(event['body'])

    post = {
        'id': str(uuid.uuid4()),
        'title': body['title'],
        'content': body['content'],
        'author': body['author'],
        'created_at': datetime.now().isoformat(),
        'updated_at': datetime.now().isoformat()
    }

    table.put_item(Item=post)

    return {
        'statusCode': 201,
        'headers': {'Content-Type': 'application/json'},
        'body': json.dumps(post, default=str)
    }

def update_post(event):
    post_id = event['pathParameters']['id']
    body = json.loads(event['body'])

    table.update_item(
        Key={'id': post_id},
        UpdateExpression='SET title = :title, content = :content, updated_at = :updated_at',
        ExpressionAttributeValues={
            ':title': body['title'],
            ':content': body['content'],
            ':updated_at': datetime.now().isoformat()
        }
    )

    return {
        'statusCode': 200,
        'body': json.dumps({'message': 'Post atualizado com sucesso'})
    }

def delete_post(event):
    post_id = event['pathParameters']['id']

    table.delete_item(Key={'id': post_id})

    return {
        'statusCode': 200,
        'body': json.dumps({'message': 'Post deletado com sucesso'})
    }
```

Este sistema demonstra como integrar múltiplos serviços AWS usando LocalStack de forma prática e realista.

---

## Próximos Passos

No próximo módulo, exploraremos:

1. **Integração com Terraform**
2. **Docker Compose workflows**
3. **CI/CD com LocalStack**
4. **Testing strategies**

---

**⏰ Tempo gasto**: ~2 horas  
**📍 Próximo**: [05 - Integrações](../05-Integracoes/README.md)

---

> 💡 **Dica**: Salve seus scripts e templates! Eles servirão como base para projetos reais na AWS.
