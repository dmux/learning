# Lógica principal do módulo sg_web

# Cria um AWS Security Group
resource "aws_security_group" "web_sg" {
  # Usa as variáveis de entrada do módulo
  name        = var.sg_name
  description = "Permite tráfego web (HTTP/HTTPS)"
  vpc_id      = var.vpc_id

  # Regra de entrada (ingress) para HTTP
  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Regra de entrada (ingress) para HTTPS
  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Regra de saída (egress) - permite todo o tráfego de saída
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = var.sg_name
  }
}
