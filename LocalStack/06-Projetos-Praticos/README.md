# Módulo 06 - Projetos Práticos

## Projeto: API de E-commerce Serverless

### Arquitetura

- **API Gateway**: Endpoints REST
- **Lambda**: Lógica de negócio
- **DynamoDB**: Produtos, pedidos, usuários
- **S3**: Imagens de produtos
- **SQS**: Processamento de pedidos
- **SNS**: Notificações

### Setup Rápido

```bash
# Criar recursos
awslocal dynamodb create-table --table-name products --attribute-definitions AttributeName=id,AttributeType=S --key-schema AttributeName=id,KeyType=HASH --billing-mode PAY_PER_REQUEST
awslocal dynamodb create-table --table-name orders --attribute-definitions AttributeName=id,AttributeType=S --key-schema AttributeName=id,KeyType=HASH --billing-mode PAY_PER_REQUEST
awslocal s3 mb s3://ecommerce-images
awslocal sqs create-queue --queue-name order-processing
awslocal sns create-topic --name order-notifications
```

### Lambda de Produtos

```python
import json
import boto3
import uuid

dynamodb = boto3.resource('dynamodb', endpoint_url='http://host.docker.internal:4566')
s3 = boto3.client('s3', endpoint_url='http://host.docker.internal:4566')

def lambda_handler(event, context):
    method = event['httpMethod']

    if method == 'GET':
        return list_products()
    elif method == 'POST':
        return create_product(json.loads(event['body']))

def list_products():
    table = dynamodb.Table('products')
    response = table.scan()

    return {
        'statusCode': 200,
        'body': json.dumps(response['Items'])
    }

def create_product(product_data):
    table = dynamodb.Table('products')

    product = {
        'id': str(uuid.uuid4()),
        'name': product_data['name'],
        'price': product_data['price'],
        'description': product_data.get('description', ''),
        'stock': product_data.get('stock', 0)
    }

    table.put_item(Item=product)

    return {
        'statusCode': 201,
        'body': json.dumps(product)
    }
```

---

**⏰ Tempo gasto**: ~2 horas  
**📍 Próximo**: [07 - Recursos Avançados](../07-Recursos-Avancados/README.md)
