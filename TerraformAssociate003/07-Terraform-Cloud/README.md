# Objetivo 7: Capacidades do Terraform Cloud

Terraform Cloud é uma plataforma gerenciada pela HashiCorp que estende as funcionalidades do Terraform CLI. Ele oferece uma alternativa mais robusta e colaborativa para o gerenciamento de estado e a execução de operações do Terraform do que o backend S3.

Este é um tópico mais teórico para o exame, mas é importante entender os benefícios que a plataforma oferece.

## Principais Funcionalidades

- **Gerenciamento de Estado Remoto:** Assim como o backend S3, o Terraform Cloud armazena seu estado remotamente, mas com uma interface de usuário para visualizá-lo e gerenciá-lo. O setup é mais simples, pois você não precisa criar buckets ou tabelas.

- **Execução Remota:** Em vez de executar `terraform apply` na sua máquina, você pode configurar o Terraform Cloud para executar as operações em seus próprios agentes. Isso garante um ambiente de execução consistente para toda a equipe.

- **Controle de Acesso:** Oferece gerenciamento de permissões para que você possa definir quem pode planejar, aplicar ou destruir a infraestrutura em determinados workspaces.

- **Registro de Módulos Privados (Private Module Registry):** Permite que sua organização crie e compartilhe módulos internamente, facilitando a padronização e a reutilização de código.

- **Integração com VCS (Version Control System):** Conecta-se diretamente a repositórios Git (GitHub, GitLab, etc.). Uma nova alteração no código (como um merge para a branch `main`) pode acionar automaticamente um `plan` e, opcionalmente, um `apply`.

## Bloco `cloud`

Para usar o Terraform Cloud, você substitui o bloco `backend` por um bloco `cloud` no seu código. A configuração é mais simples.

```hcl
# Exemplo de configuração para o Terraform Cloud
terraform {
  cloud {
    # Nome da sua organização no Terraform Cloud
    organization = "minha-organizacao"

    # Nome do workspace onde o estado será gerenciado
    workspaces {
      name = "meu-projeto-aws"
    }
  }
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
```

Após configurar, você executaria `terraform login` para se autenticar e depois `terraform init` para que ele se conecte ao workspace correto na nuvem.

Para a prova, o importante é entender **quais problemas o Terraform Cloud resolve** e quais são suas **principais funcionalidades** em comparação com o fluxo de trabalho de código aberto.
