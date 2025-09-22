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

# TÓPICO DE PROVA: Provisioners (Provisionadores)

# Provisioners são usados para executar scripts em um recurso local ou remoto.
# A filosofia do Terraform e da prova é: USE APENAS COMO ÚLTIMO RECURSO.
# Sempre prefira alternativas, como usar 'user_data' em instâncias EC2 para passar scripts de inicialização,
# ou usar ferramentas de gerenciamento de configuração (Ansible, Chef, Puppet).

# Cenário: Após criar uma instância, queremos salvar seu IP público em um arquivo na nossa máquina local.
# Não há um recurso Terraform para "escrever em um arquivo local", então um provisioner é uma opção.

resource "aws_instance" "app_server" {
  ami           = "ami-0c55b159cbfafe1f0" # Amazon Linux 2
  instance_type = "t2.micro"

  # --- Exemplo com local-exec ---

  # O provisioner 'local-exec' executa um comando na máquina onde o Terraform está sendo executado.
  provisioner "local-exec" {
    # O comando a ser executado. 
    # Aqui, estamos usando 'echo' para escrever o IP público da instância em um arquivo chamado 'ip_servidor.txt'.
    # O 'self' é uma referência ao próprio recurso onde o provisioner está.
    command = "echo ${self.public_ip} > ip_servidor.txt"
  }

  # --- Sobre o remote-exec ---

  # O 'remote-exec' executa um script em um recurso remoto (como a própria instância EC2 criada).
  # Ele requer uma conexão (SSH ou WinRM) e é mais complexo de configurar.
  # Exemplo (NÃO VAI FUNCIONAR SEM CONFIGURAR CHAVES SSH):
  /*
  provisioner "remote-exec" {
    inline = [
      "sudo yum update -y",
      "sudo yum install -y httpd",
    ]

    connection {
      type        = "ssh"
      user        = "ec2-user"
      private_key = file("~/.ssh/minha-chave.pem")
      host        = self.public_ip
    }
  }
  */
}

# CONCLUSÃO PARA A PROVA:
# - Provisioners criam uma dependência do Terraform com fatores externos, o que é considerado um anti-padrão.
# - Eles não são parte do modelo declarativo do Terraform (são imperativos).
# - Saiba que eles existem e para que servem, mas o mais importante é saber POR QUE e QUANDO evitá-los.
# - Um provisioner só é executado na criação do recurso, a menos que seja especificado o contrário (on_failure).
