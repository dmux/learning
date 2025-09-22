# Objetivo 1: Entender os Conceitos de Infraestrutura como Código (IaC)

Este é o ponto de partida e um dos conceitos mais importantes para a prova e para o dia a dia.

## O que é Infraestrutura como Código (IaC)?

Infraestrutura como Código (IaC) é a prática de gerenciar e provisionar infraestrutura de TI (redes, máquinas virtuais, balanceadores de carga, etc.) através de arquivos de configuração legíveis por máquina, em vez de configuração manual ou ferramentas interativas.

Em vez de um administrador clicar em uma interface web para criar uma máquina virtual, ele descreve essa máquina em um arquivo de código. Esse código pode então ser versionado, reutilizado e compartilhado.

## Benefícios da IaC

- **Repetibilidade e Consistência:** Garante que a mesma infraestrutura seja implantada todas as vezes, eliminando desvios de configuração entre ambientes (desenvolvimento, homologação, produção).
- **Velocidade e Eficiência:** Automatiza o provisionamento, tornando-o muito mais rápido do que a configuração manual.
- **Versionamento:** A infraestrutura pode ser tratada como código de aplicação. Você pode usar Git para controlar versões, revisar alterações (Pull Requests) e ter um histórico completo de quem mudou o quê e quando.
- **Redução de Custos:** A automação reduz o esforço manual e a velocidade de implantação permite que os recursos sejam criados e destruídos sob demanda, otimizando os custos.
- **Documentação:** O próprio código serve como uma documentação viva e atualizada da sua infraestrutura.

O Terraform é a ferramenta da HashiCorp que implementa o conceito de IaC de forma declarativa.

## O que é uma Abordagem Declarativa?

No contexto da IaC, "declarativo" significa que você descreve o **estado final** desejado da sua infraestrutura, e a ferramenta (neste caso, o Terraform) se encarrega de descobrir como chegar lá.

**Exemplo:**

> "Eu quero uma máquina virtual do tipo `t2.micro` com a imagem `ami-0c55b159cbfafe1f0`."

Você não precisa dizer ao Terraform "verifique se a máquina existe, se não existir, crie-a, se existir mas com um tipo diferente, destrua e crie de novo". Você apenas declara o que quer, e o Terraform faz o resto.

Isso contrasta com a abordagem **imperativa**, onde você precisa escrever os passos exatos para alcançar o estado desejado.

---

Com este conceito em mente, podemos avançar para o próximo módulo, onde escreveremos nosso primeiro código Terraform.
