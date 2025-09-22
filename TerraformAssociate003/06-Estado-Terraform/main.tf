# Bloco de configuração do Terraform com backend remoto.
terraform {
  # O bloco 'backend "s3"' instrui o Terraform a usar o S3 para armazenar o estado.
  backend "s3" {
    # ATUALIZE ESTE VALOR para o nome do bucket que você criou.
    # O nome de um bucket S3 é único globalmente.
    bucket = "meu-bucket-de-estado-terraform-12345"

    # O caminho e nome do arquivo de estado dentro do bucket.
    key = "global/s3/terraform.tfstate"

    # A região onde o bucket S3 está localizado.
    region = "us-east-1"

    # ATUALIZE ESTE VALOR para o nome da tabela DynamoDB que você criou.
    # Esta tabela é usada para travar o estado e evitar execuções concorrentes.
    dynamodb_table = "minha-tabela-de-lock"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Exemplo de recurso para demonstrar o estado remoto.
# Após executar 'terraform apply', você pode verificar no seu bucket S3
# que o arquivo 'terraform.tfstate' foi criado no caminho especificado.
resource "aws_s3_bucket" "example_bucket" {
  bucket = "meu-bucket-de-exemplo-gerenciado-pelo-tf-12345"

  tags = {
    Name = "BucketDeExemplo"
  }
}
