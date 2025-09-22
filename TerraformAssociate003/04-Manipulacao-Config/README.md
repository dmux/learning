# Objetivo 4: Manipulação de Configuração

Nesta seção, vamos tornar nosso código mais dinâmico e reutilizável usando variáveis, e também aprender a extrair informações da nossa infraestrutura com outputs e data sources.

## Input Variables (`variables.tf`)

Variáveis permitem que você parametrize suas configurações. Em vez de ter valores fixos (hardcoded) no seu código, você os define como variáveis, que podem ser alteradas facilmente.

- **Declaração:** Usamos um bloco `variable` para definir uma variável, seu tipo e, opcionalmente, um valor padrão e uma descrição.
- **Uso:** Para usar a variável no código, usamos a sintaxe `var.<NOME_DA_VARIAVEL>`.

## Output Values (`outputs.tf`)

Outputs são usados para expor informações sobre os recursos que o Terraform criou. Isso é útil para obter valores gerados dinamicamente (como o endereço IP de uma máquina) ou para passar informações para outros workspaces do Terraform.

- **Declaração:** Usamos um bloco `output` e definimos seu valor com base em um atributo de um recurso.

## Data Sources (`data`)

Data sources permitem que o Terraform busque informações de fora da sua configuração. Pode ser uma informação da AWS (como o ID de uma AMI) ou de outro serviço.

- **Declaração:** Usamos um bloco `data` para definir o tipo de dado que queremos buscar e os filtros para encontrá-lo.
- **Uso:** Podemos então referenciar os atributos desse data source no nosso código.

---

Os arquivos nesta pasta demonstram esses três conceitos:

- `variables.tf`: Define variáveis para o tipo de instância e o nome da tag.
- `main.tf`: Usa as variáveis e um data source para buscar a AMI mais recente do Amazon Linux 2.
- `outputs.tf`: Expõe o endereço IP público da instância criada.
