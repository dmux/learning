# Arquivo de variáveis para o módulo sg_web

variable "vpc_id" {
  description = "ID da VPC onde o Security Group será criado."
  type        = string
  # Nao tem default, forçando o usuário do módulo a passar este valor.
}

variable "sg_name" {
  description = "Nome do Security Group."
  type        = string
  default     = "web-sg"
}
