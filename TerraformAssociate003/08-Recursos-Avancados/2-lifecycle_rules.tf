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

# TÓPICO DE PROVA: Regras de Ciclo de Vida (lifecycle)

# --- Exemplo com create_before_destroy e ignore_changes ---

# Cenário: Temos uma instância EC2. Algumas atualizações forçam o Terraform a recriar a instância (ex: mudar a AMI).
# Se a instância for destruída antes da nova ser criada, teremos um tempo de indisponibilidade.

resource "aws_instance" "app_server" {
  ami           = "ami-0c55b159cbfafe1f0" # Amazon Linux 2
  instance_type = "t2.micro"

  tags = {
    Name = "ServidorComLifecycle"
  }

  # O bloco 'lifecycle' muda o comportamento padrão do Terraform para este recurso.
  lifecycle {
    # 1. create_before_destroy = true
    # Garante que, ao recriar um recurso, a nova instância seja criada PRIMEIRO.
    # Somente após a criação bem-sucedida, a instância antiga é destruída.
    # Isso é crucial para minimizar a indisponibilidade.
    create_before_destroy = true

    # 2. ignore_changes = [tags]
    # Instruí o Terraform a ignorar quaisquer alterações feitas no atributo 'tags'.
    # Útil quando um processo externo (como um script de monitoramento) adiciona ou modifica tags
    # e você não quer que o Terraform desfaça essas alterações no próximo 'apply'.
    # Para ignorar todas as tags, use [tags], para tags específicas use [tags.Name, tags.Outro]
    # O argumento all (ex: ignore_changes = all) também pode ser usado para ignorar todas as alterações de atributos.
    ignore_changes = [tags]
  }
}

# --- Exemplo com prevent_destroy ---

# Cenário: Temos um bucket S3 que armazena dados críticos ou um banco de dados RDS.
# A destruição acidental desses recursos seria catastrófica.

resource "aws_s3_bucket" "dados_criticos" {
  bucket = "meu-bucket-critico-de-dados-123456789"

  lifecycle {
    # 3. prevent_destroy = true
    # Se o Terraform tentar destruir este recurso, ele retornará um erro e interromperá a operação.
    # É uma trava de segurança vital para recursos que não podem ser perdidos.
    # Para destruir o recurso, você precisaria remover esta linha (ou mudar para 'false') e executar 'apply' novamente.
    prevent_destroy = true
  }
}
