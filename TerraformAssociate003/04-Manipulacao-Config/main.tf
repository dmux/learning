terraform {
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

# DATA SOURCE
# Este bloco busca informações na AWS.
# Aqui, estamos pedindo a AMI (imagem) mais recente que corresponde aos filtros.
data "aws_ami" "latest_amazon_linux" {
  # Queremos a imagem mais recente.
  most_recent = true

  # O "dono" da imagem oficial do Amazon Linux é a Amazon.
  owners = ["amazon"]

  # Filtros para encontrar a imagem correta.
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# O recurso agora usa valores dinâmicos.
resource "aws_instance" "app_server" {
  # O ID da AMI vem do nosso data source.
  ami = data.aws_ami.latest_amazon_linux.id

  # O tipo da instância vem da nossa variável.
  instance_type = var.instance_type

  tags = {
    # O nome da tag também vem de uma variável.
    Name = var.instance_name
  }
}
