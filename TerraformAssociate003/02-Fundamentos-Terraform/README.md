# Objetivo 2: Fundamentos do Terraform

Nesta seção, vamos criar nosso primeiro recurso na AWS usando Terraform. Aqui você aprenderá sobre os blocos de construção mais básicos da linguagem HCL (HashiCorp Configuration Language).

## Blocos Essenciais

### `provider`

O bloco `provider` é usado para especificar qual provedor de nuvem ou serviço queremos usar (AWS, Google Cloud, Azure, etc.) e configurá-lo. É aqui que informamos ao Terraform como se autenticar e para qual região enviar nossos recursos.

### `resource`

O bloco `resource` é o mais importante. Ele define um objeto de infraestrutura que queremos criar e gerenciar. Pode ser uma instância EC2, um bucket S3, um banco de dados, etc.

A sintaxe é: `resource "<TIPO_DO_RECURSO>" "<NOME_LOCAL>" { ... }`

- **`TIPO_DO_RECURSO`**: Um tipo de recurso específico do provedor (ex: `aws_instance`).
- **`NOME_LOCAL`**: Um nome que você dá ao recurso para referenciá-lo em outras partes do seu código (ex: `meu_servidor_web`). Este nome não aparece na AWS, é apenas para uso interno do Terraform.

Dentro do bloco, definimos os argumentos (configurações) para aquele recurso, como o tipo de instância ou a imagem a ser usada.

---

No arquivo `main.tf` ao lado, temos um exemplo que cria uma pequena instância EC2 na AWS. Analise o código e seus comentários.
