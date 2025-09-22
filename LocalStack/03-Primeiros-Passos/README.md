# Módulo 03 - Primeiros Passos

## Objetivos de Aprendizagem

Ao final deste módulo, você será capaz de:

- Executar comandos básicos AWS no LocalStack
- Criar e gerenciar buckets S3
- Trabalhar com DynamoDB local
- Entender os endpoints do LocalStack
- Usar a interface web (quando disponível)

---

## Preparação do Ambiente

Antes de começar, certifique-se de que:

```bash
# 1. LocalStack está rodando
localstack start

# 2. Aguarde todos os serviços ficarem disponíveis
curl http://localhost:4566/health
```

### Configurar Alias Úteis

Para facilitar o trabalho, vamos criar alguns aliases:

```bash
# Adicione ao seu ~/.zshrc
echo 'alias awslocal="aws --profile localstack --endpoint-url=http://localhost:4566"' >> ~/.zshrc
echo 'alias lshealth="curl -s http://localhost:4566/health | jq ."' >> ~/.zshrc

# Recarregue o shell
source ~/.zshrc
```

Agora você pode usar `awslocal` em vez do comando completo!

---

## Primeiro Comando: Health Check

Vamos começar verificando quais serviços estão disponíveis:

```bash
# Verificar saúde dos serviços
lshealth

# Saída esperada:
{
  "services": {
    "s3": "available",
    "lambda": "available",
    "dynamodb": "available",
    "sqs": "available",
    "sns": "available"
  }
}
```

---

## Trabalhando com S3

### Criando Buckets

```bash
# Criar um bucket
awslocal s3 mb s3://meu-bucket-teste

# Listar buckets
awslocal s3 ls

# Saída: 2023-12-XX XX:XX:XX meu-bucket-teste
```

### Upload e Download de Arquivos

```bash
# Criar um arquivo de teste
echo "Olá LocalStack!" > teste.txt

# Fazer upload
awslocal s3 cp teste.txt s3://meu-bucket-teste/

# Listar objetos no bucket
awslocal s3 ls s3://meu-bucket-teste/

# Fazer download
awslocal s3 cp s3://meu-bucket-teste/teste.txt teste-download.txt

# Verificar conteúdo
cat teste-download.txt
# Saída: Olá LocalStack!
```

### Gerenciamento Avançado de S3

```bash
# Sincronizar pasta
mkdir -p exemplo-pasta
echo "arquivo 1" > exemplo-pasta/file1.txt
echo "arquivo 2" > exemplo-pasta/file2.txt

# Sincronizar pasta com bucket
awslocal s3 sync exemplo-pasta/ s3://meu-bucket-teste/pasta/

# Listar recursivamente
awslocal s3 ls s3://meu-bucket-teste/ --recursive

# Definir política de bucket (exemplo)
cat > bucket-policy.json << EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "PublicReadGetObject",
      "Effect": "Allow",
      "Principal": "*",
      "Action": "s3:GetObject",
      "Resource": "arn:aws:s3:::meu-bucket-teste/*"
    }
  ]
}
EOF

awslocal s3api put-bucket-policy --bucket meu-bucket-teste --policy file://bucket-policy.json
```

---

## Trabalhando com DynamoDB

### Criando Tabela

```bash
# Criar uma tabela de usuários
awslocal dynamodb create-table \
    --table-name usuarios \
    --attribute-definitions \
        AttributeName=id,AttributeType=S \
        AttributeName=email,AttributeType=S \
    --key-schema \
        AttributeName=id,KeyType=HASH \
    --global-secondary-indexes \
        IndexName=email-index,KeySchema='[{AttributeName=email,KeyType=HASH}]',Projection='{ProjectionType=ALL}',ProvisionedThroughput='{ReadCapacityUnits=5,WriteCapacityUnits=5}' \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5

# Listar tabelas
awslocal dynamodb list-tables
```

### Inserindo Dados

```bash
# Inserir um usuário
awslocal dynamodb put-item \
    --table-name usuarios \
    --item '{
        "id": {"S": "user-001"},
        "nome": {"S": "João Silva"},
        "email": {"S": "joao@email.com"},
        "idade": {"N": "30"}
    }'

# Inserir mais usuários
awslocal dynamodb put-item \
    --table-name usuarios \
    --item '{
        "id": {"S": "user-002"},
        "nome": {"S": "Maria Santos"},
        "email": {"S": "maria@email.com"},
        "idade": {"N": "25"}
    }'
```

### Consultando Dados

```bash
# Buscar por ID (chave primária)
awslocal dynamodb get-item \
    --table-name usuarios \
    --key '{"id": {"S": "user-001"}}'

# Scan (buscar todos)
awslocal dynamodb scan --table-name usuarios

# Query usando índice secundário
awslocal dynamodb query \
    --table-name usuarios \
    --index-name email-index \
    --key-condition-expression "email = :email" \
    --expression-attribute-values '{":email": {"S": "joao@email.com"}}'
```

### Atualizando e Deletando

```bash
# Atualizar item
awslocal dynamodb update-item \
    --table-name usuarios \
    --key '{"id": {"S": "user-001"}}' \
    --update-expression "SET idade = :nova_idade" \
    --expression-attribute-values '{":nova_idade": {"N": "31"}}'

# Deletar item
awslocal dynamodb delete-item \
    --table-name usuarios \
    --key '{"id": {"S": "user-002"}}'

# Verificar resultado
awslocal dynamodb scan --table-name usuarios
```

---

## Trabalhando com SQS (Filas)

### Criando Filas

```bash
# Criar uma fila
awslocal sqs create-queue --queue-name minha-fila

# Criar fila FIFO
awslocal sqs create-queue \
    --queue-name minha-fila-fifo.fifo \
    --attributes FifoQueue=true,ContentBasedDeduplication=true

# Listar filas
awslocal sqs list-queues
```

### Enviando e Recebendo Mensagens

```bash
# Obter URL da fila
QUEUE_URL=$(awslocal sqs get-queue-url --queue-name minha-fila --output text --query QueueUrl)
echo "URL da fila: $QUEUE_URL"

# Enviar mensagem
awslocal sqs send-message \
    --queue-url $QUEUE_URL \
    --message-body "Minha primeira mensagem no LocalStack!"

# Enviar mensagem com atributos
awslocal sqs send-message \
    --queue-url $QUEUE_URL \
    --message-body "Mensagem com metadados" \
    --message-attributes '{
        "Autor": {"StringValue": "João", "DataType": "String"},
        "Prioridade": {"StringValue": "Alta", "DataType": "String"}
    }'

# Receber mensagens
awslocal sqs receive-message --queue-url $QUEUE_URL

# Receber com todos os atributos
awslocal sqs receive-message \
    --queue-url $QUEUE_URL \
    --message-attribute-names All \
    --max-number-of-messages 10
```

---

## Trabalhando com SNS (Notificações)

### Criando Tópicos

```bash
# Criar tópico
awslocal sns create-topic --name meu-topico

# Listar tópicos
awslocal sns list-topics

# Obter ARN do tópico
TOPIC_ARN=$(awslocal sns list-topics --output text --query 'Topics[0].TopicArn')
echo "ARN do tópico: $TOPIC_ARN"
```

### Criando Subscrições

```bash
# Subscrever email (não funciona localmente, mas demonstra sintaxe)
awslocal sns subscribe \
    --topic-arn $TOPIC_ARN \
    --protocol email \
    --notification-endpoint teste@email.com

# Subscrever SQS
awslocal sns subscribe \
    --topic-arn $TOPIC_ARN \
    --protocol sqs \
    --notification-endpoint $QUEUE_URL

# Listar subscrições
awslocal sns list-subscriptions-by-topic --topic-arn $TOPIC_ARN
```

### Publicando Mensagens

```bash
# Publicar mensagem simples
awslocal sns publish \
    --topic-arn $TOPIC_ARN \
    --message "Olá do SNS LocalStack!"

# Verificar se chegou na fila SQS
awslocal sqs receive-message --queue-url $QUEUE_URL
```

---

## Explorando Endpoints e APIs

### Endpoints Principais

LocalStack expõe todos os serviços através de endpoints padronizados:

```bash
# Endpoint principal (todos os serviços)
http://localhost:4566

# Exemplos de endpoints específicos:
# S3: http://localhost:4566 (usa path-style)
# DynamoDB: http://localhost:4566 (compatível com AWS SDK)
# SQS: http://localhost:4566 (mesma API da AWS)
```

### APIs REST Diretas

Você também pode chamar as APIs diretamente via HTTP:

```bash
# Listar buckets S3 via REST
curl http://localhost:4566/

# Health check detalhado
curl http://localhost:4566/_localstack/health

# Informações do LocalStack
curl http://localhost:4566/_localstack/info
```

---

## Interface Web (LocalStack Pro)

Se você tiver LocalStack Pro, pode acessar a interface web:

```bash
# Iniciar com interface web (Pro only)
LOCALSTACK_AUTH_TOKEN=your-token localstack start

# Acessar no navegador:
# http://localhost:4566/_localstack/cockpit
```

### Alternativa: AWS NoSQL Workbench

Para visualizar dados DynamoDB, você pode usar o AWS NoSQL Workbench:

1. Baixe: [AWS NoSQL Workbench](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/workbench.html)
2. Configure conexão para: `http://localhost:4566`
3. Use credenciais: `test/test`

---

## Limpeza e Reset

### Limpando Recursos Específicos

```bash
# Deletar bucket S3 (deve estar vazio)
awslocal s3 rm s3://meu-bucket-teste --recursive
awslocal s3 rb s3://meu-bucket-teste

# Deletar tabela DynamoDB
awslocal dynamodb delete-table --table-name usuarios

# Deletar fila SQS
awslocal sqs delete-queue --queue-url $QUEUE_URL

# Deletar tópico SNS
awslocal sns delete-topic --topic-arn $TOPIC_ARN
```

### Reset Completo

```bash
# Parar LocalStack
localstack stop

# Limpar dados (se configurado para persistir)
rm -rf /tmp/localstack

# Reiniciar
localstack start
```

---

## Script de Exemplo Completo

Salve este script como `exemplo-completo.sh`:

```bash
#!/bin/bash

echo "🚀 Iniciando exemplo completo LocalStack..."

# Aguardar LocalStack estar pronto
echo "⏳ Aguardando LocalStack..."
while ! curl -s http://localhost:4566/health > /dev/null; do
    sleep 1
done
echo "✅ LocalStack pronto!"

# Configurar alias
alias awslocal="aws --profile localstack --endpoint-url=http://localhost:4566"

echo "📦 Criando bucket S3..."
awslocal s3 mb s3://exemplo-bucket

echo "📝 Criando arquivo e fazendo upload..."
echo "Hello LocalStack $(date)" > exemplo.txt
awslocal s3 cp exemplo.txt s3://exemplo-bucket/

echo "🗃️ Criando tabela DynamoDB..."
awslocal dynamodb create-table \
    --table-name exemplo-tabela \
    --attribute-definitions AttributeName=id,AttributeType=S \
    --key-schema AttributeName=id,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST

echo "💾 Inserindo dados..."
awslocal dynamodb put-item \
    --table-name exemplo-tabela \
    --item '{"id": {"S": "1"}, "nome": {"S": "Teste LocalStack"}}'

echo "📋 Criando fila SQS..."
awslocal sqs create-queue --queue-name exemplo-fila

echo "📢 Criando tópico SNS..."
awslocal sns create-topic --name exemplo-topico

echo "🎉 Exemplo completo criado!"
echo ""
echo "📊 Resumo dos recursos criados:"
echo "S3 Buckets:"
awslocal s3 ls
echo ""
echo "DynamoDB Tables:"
awslocal dynamodb list-tables
echo ""
echo "SQS Queues:"
awslocal sqs list-queues
echo ""
echo "SNS Topics:"
awslocal sns list-topics
```

Execute o script:

```bash
chmod +x exemplo-completo.sh
./exemplo-completo.sh
```

---

## Exercícios Práticos

### Exercício 1: Blog Simples

Crie uma estrutura para um blog usando LocalStack:

1. **S3**: Bucket para imagens
2. **DynamoDB**: Tabela de posts
3. **SQS**: Fila para processamento de comentários

```bash
# Sua implementação aqui
# Dica: Use os exemplos acima como base
```

### Exercício 2: Sistema de Notificações

Implemente um sistema onde:

1. Mensagens chegam via SQS
2. SNS notifica múltiplos destinos
3. S3 armazena logs das notificações

### Exercício 3: API de Usuários

Crie uma API básica usando:

1. DynamoDB para armazenar usuários
2. S3 para fotos de perfil
3. SQS para processamento assíncrono

---

## Próximos Passos

🎯 **Excelente trabalho!** Você já sabe usar os serviços básicos do LocalStack!

No próximo módulo, vamos aprofundar em:

1. Lambda functions locais
2. API Gateway
3. Integração entre serviços
4. Debugging e troubleshooting

---

## Comandos de Referência Rápida

```bash
# LocalStack
localstack start/stop/status
curl http://localhost:4566/health

# Alias útil
alias awslocal="aws --profile localstack --endpoint-url=http://localhost:4566"

# S3 básico
awslocal s3 mb/ls/cp/rm/sync

# DynamoDB básico
awslocal dynamodb create-table/put-item/get-item/scan/query

# SQS básico
awslocal sqs create-queue/send-message/receive-message

# SNS básico
awslocal sns create-topic/subscribe/publish
```

---

**⏰ Tempo gasto**: ~1 hora  
**📍 Próximo**: [04 - Serviços Essenciais](../04-Servicos-Essenciais/README.md)

---

> 💡 **Dica**: Experimente combinar diferentes serviços! A beleza do LocalStack está na capacidade de testar integrações complexas localmente.
