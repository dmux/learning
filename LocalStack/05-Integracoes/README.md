# Módulo 05 - Integrações

## Objetivos de Aprendizagem

- Integrar LocalStack com Terraform
- Usar Docker Compose para workflows
- Configurar CI/CD com LocalStack
- Implementar testes automatizados

---

## Terraform + LocalStack

### Configuração do Provider

```hcl
# providers.tf
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region                      = "us-east-1"
  access_key                 = "test"
  secret_key                 = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  endpoints {
    s3         = "http://localhost:4566"
    dynamodb   = "http://localhost:4566"
    lambda     = "http://localhost:4566"
    apigateway = "http://localhost:4566"
    sqs        = "http://localhost:4566"
    sns        = "http://localhost:4566"
  }
}
```

### Exemplo de Infraestrutura

```hcl
# main.tf
resource "aws_s3_bucket" "app_bucket" {
  bucket = "meu-app-localstack"
}

resource "aws_dynamodb_table" "users" {
  name           = "users"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "user_id"

  attribute {
    name = "user_id"
    type = "S"
  }
}

resource "aws_sqs_queue" "notifications" {
  name = "notifications"
}

resource "aws_sns_topic" "alerts" {
  name = "alerts"
}
```

### Executando com LocalStack

```bash
# Iniciar LocalStack
localstack start &

# Aplicar Terraform
terraform init
terraform plan
terraform apply -auto-approve

# Verificar recursos criados
aws s3 ls --endpoint-url=http://localhost:4566
aws dynamodb list-tables --endpoint-url=http://localhost:4566
```

---

## Docker Compose Workflow

### docker-compose.yml Completo

```yaml
version: "3.8"

services:
  localstack:
    image: localstack/localstack:latest
    container_name: localstack_dev
    ports:
      - "4566:4566"
    environment:
      - SERVICES=s3,lambda,dynamodb,sqs,sns,apigateway
      - DEBUG=1
      - DATA_DIR=/tmp/localstack/data
      - PERSISTENCE=1
    volumes:
      - "./tmp/localstack:/tmp/localstack"
      - "/var/run/docker.sock:/var/run/docker.sock"
    networks:
      - app-network

  app:
    build: .
    depends_on:
      - localstack
    environment:
      - AWS_ENDPOINT_URL=http://localstack:4566
      - AWS_ACCESS_KEY_ID=test
      - AWS_SECRET_ACCESS_KEY=test
      - AWS_DEFAULT_REGION=us-east-1
    networks:
      - app-network

networks:
  app-network:
    driver: bridge
```

---

## CI/CD com LocalStack

### GitHub Actions

```yaml
# .github/workflows/test.yml
name: Tests with LocalStack

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest

    steps:
      - uses: actions/checkout@v3

      - name: Start LocalStack
        run: |
          pip install localstack
          docker pull localstack/localstack
          localstack start -d

      - name: Wait for LocalStack
        run: |
          timeout 60 bash -c 'until curl -s http://localhost:4566/health; do sleep 1; done'

      - name: Run Tests
        run: |
          python -m pytest tests/ -v

      - name: Stop LocalStack
        run: localstack stop
```

---

**⏰ Tempo gasto**: ~1.5 horas  
**📍 Próximo**: [06 - Projetos Práticos](../06-Projetos-Praticos/README.md)
