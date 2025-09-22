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

# TÓPICO DE PROVA: Blocos Dinâmicos (dynamic)

# Cenário: Queremos criar um Security Group, mas as portas que precisam ser abertas
# podem variar. Poderíamos criar múltiplos blocos 'ingress', mas isso não é flexível.
# E se a lista de portas vier de uma variável?

variable "portas_de_entrada" {
  description = "Uma lista de números de porta para abrir no Security Group."
  type        = list(number)
  default     = [80, 443, 8080] # HTTP, HTTPS e uma porta de aplicação
}

resource "aws_security_group" "web_sg" {
  name        = "sg-com-blocos-dinamicos"
  description = "Security Group criado com regras de entrada dinâmicas."

  # --- Exemplo com dynamic block ---

  # O bloco 'dynamic' permite criar múltiplos blocos aninhados a partir de uma lista ou mapa.
  # Ele é usado para construir blocos como 'ingress', 'egress', 'setting', etc.

  # Para cada porta na nossa variável 'portas_de_entrada', um bloco 'ingress' será gerado.
  dynamic "ingress" {
    # 'for_each' é a lista sobre a qual vamos iterar.
    for_each = var.portas_de_entrada

    # 'content' é o template para cada bloco 'ingress' que será criado.
    content {
      # Dentro do 'content', usamos 'ingress.value' para acessar o item da iteração (a porta).
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  # Regra de saída padrão
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# CONCLUSÃO PARA A PROVA:
# - O bloco 'dynamic' é a solução quando você precisa gerar blocos de configuração repetidos
#   com base em uma variável ou em uma lista.
# - A sintaxe é 'dynamic "<NOME_DO_BLOCO>"' e ele sempre contém um 'for_each' e um bloco 'content'.
