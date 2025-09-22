# Bloco de configuração do Terraform
terraform {
  # Define os provedores necessários para esta configuração.
  required_providers {
    # O provedor AWS é necessário.
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Bloco de configuração do provedor AWS.
# Aqui definimos a região onde os recursos serão criados.
# O Terraform usará as credenciais configuradas no seu ambiente (AWS CLI).
provider "aws" {
  region = "us-east-1"
}

# Bloco de recurso para criar uma instância EC2.
# 'aws_instance' é o TIPO do recurso.
# 'app_server' é o NOME LOCAL que damos a ele dentro do Terraform.
resource "aws_instance" "app_server" {
  # Argumento 'ami': Define o ID da Amazon Machine Image.
  # Esta AMI corresponde ao Amazon Linux 2 na região us-east-1.
  ami = "ami-0c55b159cbfafe1f0"

  # Argumento 'instance_type': Define o tamanho da instância.
  # 't2.micro' é elegível para o nível gratuito da AWS.
  instance_type = "t2.micro"

  # Argumento 'tags': Adiciona metadados à instância.
  # Tags são úteis para organização e faturamento.
  tags = {
    Name = "ServidorDeExemplo"
  }
}
