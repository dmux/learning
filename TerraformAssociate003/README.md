# Roteiro de Estudos para Certificação Terraform Associate 003 com AWS

Bem-vindo ao seu roteiro de estudos prático para a certificação Terraform Associate (003)!

Este repositório foi criado para fornecer exemplos práticos e aplicáveis dos conceitos exigidos no exame, utilizando o provedor da AWS. O objetivo é ir além da teoria, permitindo que você execute e veja o Terraform em ação.

## Pré-requisitos

Antes de começar, garanta que você tenha:

1. **Uma conta na AWS:** Os exemplos criarão recursos reais que podem ter custos.
2. **AWS CLI instalada e configurada:** Suas credenciais (`aws_access_key_id` e `aws_secret_access_key`) devem estar configuradas.
3. **Terraform instalado:** [Instale o Terraform](https://learn.hashicorp.com/tutorials/terraform/install-cli) em sua máquina.

### Alternativa: Usando LocalStack para Evitar Custos

Se você não quiser usar uma conta real da AWS e incorrer em custos, uma excelente alternativa é o [LocalStack](https://localstack.cloud/). Ele é uma ferramenta que simula os serviços da AWS na sua máquina local.

Para usá-lo com os exemplos deste roteiro, você precisa:

1. **Instalar e iniciar o LocalStack** (geralmente via Docker).
2. **Modificar o bloco `provider`** em cada exemplo `main.tf` para apontar para os serviços locais do LocalStack.

Veja como o bloco `provider` modificado deve se parecer:

```hcl
# Exemplo de configuração do provider para o LocalStack
provider "aws" {
  region                      = "us-east-1"
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  # Aponta os serviços para o endpoint do LocalStack
  endpoints {
    s3     = "http://localhost:4566"
    ec2    = "http://localhost:4566"
    iam    = "http://localhost:4566"
    dynamodb = "http://localhost:4566"
    # Adicione outros serviços conforme necessário
  }
}
```

**Nota:** O LocalStack é fantástico para os recursos básicos abordados na certificação, mas pode não ter paridade total com todos os serviços e funcionalidades avançadas da AWS.

## Estrutura do Roteiro

O roteiro está dividido em pastas, cada uma correspondendo a um objetivo da certificação. A recomendação é seguir a ordem numérica para um aprendizado progressivo.

| Pasta | Objetivo | Descrição |
| :--- | :--- | :--- |
| **`01-Introducao-IaC`** | Entender os conceitos de IaC | Uma introdução teórica sobre o que é Infraestrutura como Código. |
| **`02-Fundamentos-Terraform`** | Fundamentos do Terraform | Seu primeiro código Terraform, provisionando um recurso simples na AWS. |
| **`03-CLI-Terraform`** | Comandos da CLI | Um guia sobre os comandos essenciais: `init`, `validate`, `plan`, `apply` e `destroy`. |
| **`04-Manipulacao-Config`** | Variáveis, Outputs e Datasources | Como tornar seu código dinâmico com variáveis, expor dados com outputs e consultar informações com data sources. |
| **`05-Modulos`** | Uso de Módulos | Como reutilizar e organizar seu código com módulos locais. |
| **`06-Estado-Terraform`** | Gerenciamento de Estado | A importância do arquivo de estado e como gerenciá-lo remotamente com um backend S3. |
| **`07-Terraform-Cloud`** | Terraform Cloud | Uma introdução sobre as funcionalidades do Terraform Cloud. |
| **`08-Recursos-Avancados`** | Recursos Avançados da HCL | Conceitos avançados (`for_each`, `lifecycle`, `provisioners`) essenciais para a prova. |

## Como Usar

1. Navegue para cada pasta em ordem sequencial.
2. Leia o arquivo `README.md` dentro de cada pasta para entender o conceito.
3. Analise os arquivos `.tf` para ver o exemplo prático.
4. Execute os comandos do Terraform (`init`, `plan`, `apply`) para ver a mágica acontecer.
5. **IMPORTANTE:** Lembre-se de executar `terraform destroy` ao final de cada estudo para não manter recursos ativos na AWS e evitar custos.

Bons estudos!
