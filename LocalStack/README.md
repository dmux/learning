# Treinamento Completo LocalStack - Desenvolvimento AWS Local

Bem-vindo ao treinamento completo de LocalStack!

Este repositório foi criado para ensinar como usar o LocalStack de forma prática e eficiente, permitindo que você desenvolva e teste aplicações AWS localmente, sem custos e com máxima agilidade.

## O que é LocalStack?

LocalStack é uma plataforma de desenvolvimento em nuvem que roda completamente local. Ela fornece um ambiente de teste fácil de usar para aplicações em nuvem, emulando mais de 80+ serviços da AWS em sua máquina local.

### Principais Benefícios

- **Desenvolvimento Offline**: Trabalhe sem conexão com a internet
- **Sem Custos**: Zero custos com recursos AWS durante desenvolvimento
- **Velocidade**: Testes e deploys instantâneos
- **Isolamento**: Ambiente controlado e reproduzível
- **Integração**: Funciona com AWS CLI, CDK, Terraform, SAM, etc.

## Pré-requisitos

Antes de começar este treinamento, certifique-se de ter:

1. **Docker instalado**: LocalStack roda em containers Docker
2. **Python 3.8+**: Para instalar o LocalStack CLI
3. **AWS CLI**: Para interagir com os serviços (opcional, mas recomendado)
4. **Conhecimentos básicos de AWS**: Familiaridade com serviços como S3, Lambda, SQS, etc.

### Serviços AWS Suportados

O LocalStack suporta uma ampla gama de serviços AWS, incluindo:

- **Compute**: Lambda, ECS, EKS
- **Storage**: S3, EFS
- **Database**: DynamoDB, RDS, DocumentDB
- **Messaging**: SQS, SNS, EventBridge
- **Networking**: API Gateway, CloudFront, Route53
- **Security**: IAM, Secrets Manager, SSM
- **Analytics**: Kinesis, Elasticsearch
- **E muito mais...**

---

## Estrutura do Treinamento

Este treinamento está organizado em módulos progressivos:

### 🏁 [01 - Introdução ao LocalStack](./01-Introducao-LocalStack)

- **Tópicos**: O que é LocalStack, casos de uso, arquitetura
- **Duração**: 30 minutos
- **Objetivo**: Entender conceitos fundamentais

### ⚙️ [02 - Instalação e Configuração](./02-Instalacao-Config)

- **Tópicos**: Docker setup, LocalStack CLI, configuração inicial
- **Duração**: 45 minutos
- **Objetivo**: Ambiente pronto para desenvolvimento

### 🚀 [03 - Primeiros Passos](./03-Primeiros-Passos)

- **Tópicos**: Iniciando LocalStack, AWS CLI local, primeiro serviço (S3)
- **Duração**: 1 hora
- **Objetivo**: Executar comandos básicos

### 🛠️ [04 - Serviços Essenciais](./04-Servicos-Essenciais)

- **Tópicos**: S3, DynamoDB, SQS, SNS, Lambda
- **Duração**: 2 horas
- **Objetivo**: Trabalhar com serviços fundamentais

### 🔗 [05 - Integrações](./05-Integracoes)

- **Tópicos**: Terraform + LocalStack, SAM, CDK, Docker Compose
- **Duração**: 1.5 horas
- **Objetivo**: Integrar LocalStack com ferramentas de IaC

### ⚡ [06 - Projetos Práticos](./06-Projetos-Praticos)

- **Tópicos**: Aplicação serverless completa, API + Lambda + DynamoDB
- **Duração**: 2 horas
- **Objetivo**: Construir aplicações reais

### 🎯 [07 - Recursos Avançados](./07-Recursos-Avancados)

- **Tópicos**: Debugging, persistência de dados, CI/CD, Pro features
- **Duração**: 1 hora
- **Objetivo**: Técnicas avançadas e produtividade

---

## Como Usar Este Treinamento

1. **Siga a sequência**: Os módulos são progressivos e se complementam
2. **Pratique**: Execute todos os exemplos em sua máquina
3. **Experimente**: Modifique os códigos e teste suas próprias ideias
4. **Documente**: Anote suas descobertas e adaptações

### Estrutura dos Módulos

Cada módulo contém:

- **README.md**: Teoria, conceitos e explicações
- **Exemplos práticos**: Código funcional para executar
- **Exercícios**: Desafios para praticar
- **Troubleshooting**: Problemas comuns e soluções

---

## Links Úteis

- [Documentação Oficial LocalStack](https://docs.localstack.cloud/)
- [GitHub LocalStack](https://github.com/localstack/localstack)
- [LocalStack Samples](https://github.com/localstack/localstack-samples)
- [Comunidade LocalStack](https://discuss.localstack.cloud/)

---

## Contribuindo

Encontrou um erro ou tem uma sugestão? Sinta-se à vontade para:

- Abrir uma issue
- Propor melhorias
- Compartilhar seus próprios exemplos

---

**Tempo total estimado**: 8-10 horas
**Nível**: Iniciante a Intermediário
**Formato**: Hands-on com exemplos práticos

Bons estudos e que sua jornada com LocalStack seja produtiva! 🚀
