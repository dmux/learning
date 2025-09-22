# Arquivo de outputs do módulo sg_web

output "security_group_id" {
  description = "O ID do Security Group criado."
  value       = aws_security_group.web_sg.id
}
