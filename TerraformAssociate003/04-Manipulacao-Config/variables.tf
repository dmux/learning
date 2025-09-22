# VARIÁVEIS DE ENTRADA

# Declaração de uma variável para o nome da instância.
variable "instance_name" {
  # Descrição da variável, útil para documentação.
  description = "Nome da instância EC2 que aparecerá na tag Name."
  # Tipo de dado esperado. Ajuda a evitar erros.
  type        = string
  # Valor padrão, caso nenhum seja fornecido.
  default     = "ServidorComVariaveis"
}

# Declaração de uma variável para o tipo da instância.
variable "instance_type" {
  description = "Tipo da instância EC2 (ex: t2.micro, t3.small)."
  type        = string
  default     = "t2.micro"
}
