# Objetivo 8: Recursos Avançados e Tópicos Essenciais para a Prova

Esta seção agrupa vários conceitos avançados da linguagem HCL e do fluxo de trabalho do Terraform que são **extremamente importantes** para a prova de certificação.

Dominar estes tópicos é o que diferencia um conhecimento básico de um conhecimento sólido e preparado para a certificação.

## Tópicos Abordados

Os arquivos nesta pasta são independentes e demonstram conceitos específicos. Recomenda-se estudá-los na ordem apresentada.

1. **`1-for_each_e_count.tf`**: Demonstra como criar múltiplos recursos usando as meta-argumentações `count` e `for_each`. O foco principal é entender a diferença crucial entre eles e por que `for_each` é geralmente a escolha preferida e mais segura.

2. **`2-lifecycle_rules.tf`**: Explica as três regras de ciclo de vida (`lifecycle`) que você deve saber:
    * `create_before_destroy`: Para garantir a disponibilidade durante atualizações.
    * `prevent_destroy`: Para proteger recursos críticos.
    * `ignore_changes`: Para gerenciar recursos que são modificados por processos externos.

3. **`3-provisioners.tf`**: Mostra como usar provisionadores (`local-exec`) para executar ações fora do escopo da API da AWS. O ponto mais importante aqui é entender que eles são um **último recurso** e as alternativas devem ser sempre consideradas primeiro.

4. **`4-dynamic_blocks.tf`**: Ensina como criar blocos de configuração aninhados de forma dinâmica, tornando o código mais limpo e adaptável, especialmente para recursos como `aws_security_group`.

---

Estude cada arquivo com atenção, leia os comentários e execute `terraform plan` e `terraform apply` para ver o comportamento de cada conceito na prática.
