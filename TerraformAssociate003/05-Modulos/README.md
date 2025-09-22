# Objetivo 5: Uso de Módulos

À medida que sua infraestrutura cresce, manter tudo em um único arquivo `main.tf` se torna inviável. Módulos são a principal ferramenta do Terraform para organizar, encapsular e reutilizar código.

## O que é um Módulo?

Um módulo é um conjunto de arquivos `.tf` em um diretório que são gerenciados como um grupo. Pense nele como uma "função" ou "classe" em uma linguagem de programação: você o cria uma vez e pode chamá-lo várias vezes com diferentes parâmetros.

Até agora, todo o código que escrevemos estava no **módulo raiz (root module)**.

## Benefícios dos Módulos

- **Organização:** Agrupa recursos relacionados (ex: um módulo para sua VPC, outro para sua aplicação).
- **Reutilização:** Evita a repetição de código. Crie um módulo para um servidor web e o reutilize para criar vários servidores idênticos.
- **Encapsulamento:** Esconde a complexidade. Você pode usar um módulo sem precisar saber todos os detalhes de sua implementação, apenas quais variáveis de entrada ele precisa.
- **Consistência:** Garante que os mesmos padrões sejam aplicados em toda a sua infraestrutura.

## Módulos Locais

Neste exemplo, vamos criar e usar um **módulo local**. Um módulo local é simplesmente um subdiretório dentro da sua configuração.

---

### Estrutura do Exemplo

Nesta pasta, temos a seguinte estrutura:

```text
. 
├── main.tf # Módulo raiz que CHAMA o nosso módulo
├── outputs.tf # Outputs do módulo raiz
└── modules/ # Diretório padrão para módulos locais
    └── sg_web/ # Nosso módulo que CRIA um Security Group
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

1. O diretório `modules/sg_web` contém a lógica para criar um grupo de segurança (Security Group) que libera as portas 80 (HTTP) e 443 (HTTPS).
2. O arquivo `main.tf` no diretório raiz cria uma VPC e depois usa um bloco `module "sg_web"` para invocar nosso módulo, passando o ID da VPC recém-criada como parâmetro.
