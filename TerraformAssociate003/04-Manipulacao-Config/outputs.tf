# VALORES DE SAÍDA

# Declaração de um output para o IP público da instância.
output "instance_public_ip" {
  # Descrição do que este output representa.
  description = "Endereço de IP público da instância EC2 criada."
  
  # O valor do output é o atributo 'public_ip' do nosso recurso 'aws_instance.app_server'.
  # A sintaxe é <TIPO>.<NOME_LOCAL>.<ATRIBUTO>
  value = aws_instance.app_server.public_ip
}

# Declaração de um output para o ID da instância.
output "instance_id" {
  description = "ID da instância EC2 criada."
  value       = aws_instance.app_server.id
}
