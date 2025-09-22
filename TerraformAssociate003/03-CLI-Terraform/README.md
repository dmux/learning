# Objetivo 3: Comandos da CLI do Terraform (Core Workflow)

O fluxo de trabalho principal do Terraform é baseado em alguns comandos essenciais. Você usará esses comandos o tempo todo.

Use o arquivo `main.tf` da pasta anterior (`02-Fundamentos-Terraform`) para praticar este fluxo.

## 1. `terraform init`

- **O que faz?** Inicializa o diretório de trabalho.
- **Quando usar?** É o primeiro comando que você deve executar em uma nova configuração do Terraform ou após adicionar um novo provedor ou módulo.

Este comando faz duas coisas principais:

1. **Baixa os Provedores:** Ele lê os blocos `provider` no seu código e baixa os plugins necessários (como o provedor da AWS).
2. **Prepara o Backend:** Configura o backend para o armazenamento do arquivo de estado (por padrão, é um arquivo local chamado `terraform.tfstate`).

## 2. `terraform validate`

- **O que faz?** Verifica se a sintaxe dos seus arquivos de configuração está correta.
- **Quando usar?** Use-o para uma verificação rápida de erros de sintaxe sem precisar acessar a nuvem ou criar um plano.

## 3. `terraform plan`

- **O que faz?** Cria um plano de execução.
- **Quando usar?** Sempre antes de aplicar as mudanças.

O Terraform compara o estado desejado (seu código) com o estado atual (a infraestrutura real) e mostra o que será feito:

- `+` **Create:** Recursos que serão criados.
- `-` **Destroy:** Recursos que serão destruídos.
- `~` **Update:** Recursos que serão modificados no local (in-place).

O plano é a sua chance de revisar as alterações antes que elas aconteçam. **Sempre analise o plano com atenção!**

## 4. `terraform apply`

- **O que faz?** Executa o plano de execução.
- **Quando usar?** Quando você estiver satisfeito com o plano e quiser aplicar as mudanças na sua infraestrutura.

Por padrão, o `apply` mostrará o plano novamente e pedirá uma confirmação (`yes`).

## 5. `terraform destroy`

- **O que faz?** Destrói todos os recursos gerenciados por esta configuração do Terraform.
- **Quando usar?** Quando você não precisar mais da infraestrutura. É crucial para ambientes de teste e estudo para evitar custos.

Assim como o `apply`, ele mostrará um plano de destruição e pedirá confirmação.
