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

# 1. Criamos uma VPC para que o nosso Security Group tenha onde ser associado.
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "VpcPrincipal"
  }
}

# 2. CHAMADA DO MÓDULO
# Aqui usamos o nosso módulo local para criar um security group.
module "sg_web" {
  # 'source' aponta para o diretório do módulo.
  source = "./modules/sg_web"

  # Passamos os valores para as variáveis exigidas pelo módulo.
  vpc_id  = aws_vpc.main.id
  sg_name = "meu-web-sg-via-modulo"
}
