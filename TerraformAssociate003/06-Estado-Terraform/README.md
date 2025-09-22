# Objetivo 6: Gerenciamento de Estado do Terraform

O estado é um componente crucial do Terraform. É como o Terraform sabe quais recursos ele gerencia, qual a configuração deles e qual o estado real na nuvem.

## O que é o `terraform.tfstate`?

Por padrão, o Terraform armazena o estado em um arquivo local chamado `terraform.tfstate`. Este arquivo JSON mapeia os recursos do seu código para os recursos reais na nuvem.

**Problemas do estado local:**

- **Trabalho em equipe:** Se você trabalha em equipe, como você compartilha o arquivo de estado? Enviá-lo por e-mail ou chat é uma péssima ideia e leva a conflitos.
- **Sensibilidade:** O arquivo de estado pode conter dados sensíveis (como senhas de banco de dados) em texto plano.
- **Risco de perda:** Se sua máquina for perdida ou o arquivo for corrompido, o Terraform perde a referência da infraestrutura que ele gerencia.

## Backend Remoto

A solução para esses problemas é usar um **backend remoto**. O backend instrui o Terraform a armazenar o arquivo de estado em um local compartilhado e seguro.

Um dos backends mais comuns para quem usa AWS é o **S3**.

### Backend S3

Para usar o S3 como backend, precisamos de duas coisas na AWS:

1. **Um Bucket S3:** Para armazenar o arquivo `terraform.tfstate`.
2. **Uma Tabela DynamoDB:** Para o **travamento de estado (state locking)**. Isso impede que duas pessoas executem `terraform apply` ao mesmo tempo, o que poderia corromper o estado.

---

### Exemplo de Configuração

O arquivo `main.tf` nesta pasta mostra como configurar o bloco `terraform` para usar um backend S3.

**IMPORTANTE:** Para este exemplo funcionar, você precisa primeiro criar o bucket S3 e a tabela DynamoDB na sua conta AWS. O Terraform não pode criar seu próprio backend.

**Passo a passo (exemplo):**

1. Crie o bucket S3 (nome deve ser único globalmente):
    `aws s3api create-bucket --bucket meu-bucket-de-estado-terraform-12345 --region us-east-1`

2. Crie a tabela DynamoDB com uma chave primária chamada `LockID`:
    `aws dynamodb create-table --table-name minha-tabela-de-lock --attribute-definitions AttributeName=LockID,AttributeType=S --key-schema AttributeName=LockID,KeyType=HASH --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 --region us-east-1`

3. Atualize os nomes no bloco `backend "s3"` no arquivo `main.tf`.

4. Execute `terraform init`. O Terraform irá detectar a mudança de backend e perguntar se você quer migrar o estado existente.
