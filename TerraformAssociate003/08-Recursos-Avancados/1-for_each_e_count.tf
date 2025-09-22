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

# TÓPICO DE PROVA: for_each vs. count

# --- Exemplo com count ---

# 'count' é usado para criar um número fixo de recursos.
# Ele itera sobre números (0, 1, 2...).
# O problema: se você remover um item do meio da lista 'iam_users_list',
# o Terraform irá renomear os usuários subsequentes, em vez de apenas remover o usuário desejado.
# Isso acontece porque a associação é feita pelo índice numérico (0, 1, 2).

variable "iam_users_list" {
  description = "Lista de nomes de usuários para criar com count."
  type        = list(string)
  default     = ["user.one", "user.two", "user.three"]
}

resource "aws_iam_user" "user_count" {
  # Cria um número de usuários igual ao tamanho da lista.
  count = length(var.iam_users_list)
  # Acessa o nome do usuário pelo seu índice na lista.
  name = var.iam_users_list[count.index]
}

# --- Exemplo com for_each ---

# 'for_each' é a forma moderna e preferida. Ele itera sobre um mapa ou um conjunto de strings.
# A grande vantagem: cada recurso é associado a uma CHAVE do mapa (ou a um valor do conjunto).
# Se você remover um item do mapa, o Terraform sabe exatamente qual recurso destruir,
# sem afetar os outros. O plano de execução se torna muito mais claro e seguro.

variable "iam_users_map" {
  description = "Mapa de usuários para criar com for_each."
  type        = map(string)
  default = {
    user_a = "user.a@example.com"
    user_b = "user.b@example.com"
    user_c = "user.c@example.com"
  }
}

resource "aws_iam_user" "user_for_each" {
  # Itera sobre o mapa 'iam_users_map'.
  for_each = var.iam_users_map

  # 'each.key' será a chave do mapa (user_a, user_b, ...)
  # 'each.value' será o valor do mapa (o email)
  name = each.key

  tags = {
    Email = each.value
  }
}

# CONCLUSÃO PARA A PROVA:
# - Use 'for_each' sempre que possível, especialmente para recursos que não são idênticos.
# - Use 'count' apenas quando você precisa de um número X de recursos idênticos e a ordem não importa.
# - Espere questões que peçam para você identificar o comportamento de um plano ao remover um item de uma lista usada com 'count'.
