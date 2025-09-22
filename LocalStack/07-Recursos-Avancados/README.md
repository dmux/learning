# Módulo 07 - Recursos Avançados

## Objetivos de Aprendizagem

- Debugging avançado no LocalStack
- Persistência de dados
- Configurações de performance
- Recursos LocalStack Pro
- Boas práticas de produtividade

---

## Debugging e Troubleshooting

### Logs Detalhados

```bash
# Ativar debug completo
DEBUG=1 localstack start

# Ver logs em tempo real
docker logs -f localstack_main

# Logs específicos de serviço
curl http://localhost:4566/_localstack/logs
```

### Debugging Lambda

```bash
# Variável para debugging Lambda
LAMBDA_DOCKER_FLAGS="-p 9229:9229" localstack start

# Conectar debugger Node.js na porta 9229
# Para Python, usar pdb ou debugpy
```

---

## Persistência de Dados

### Configurar Persistência

```bash
# Via variável de ambiente
PERSISTENCE=1 DATA_DIR=/tmp/localstack-data localstack start

# Via Docker Compose
```

```yaml
services:
  localstack:
    image: localstack/localstack:latest
    environment:
      - PERSISTENCE=1
      - DATA_DIR=/tmp/localstack/data
    volumes:
      - "./localstack-data:/tmp/localstack"
```

### Backup e Restore

```bash
# Backup manual
tar -czf localstack-backup.tar.gz ./localstack-data/

# Restore
tar -xzf localstack-backup.tar.gz
```

---

## Performance e Otimização

### Configurações de Performance

```bash
# Usar executor otimizado para Lambda
LAMBDA_EXECUTOR=local localstack start

# Limitar serviços apenas aos necessários
SERVICES=s3,lambda,dynamodb localstack start

# Aumentar timeout
LAMBDA_RUNTIME_EXECUTOR_TIMEOUT=60 localstack start
```

### Docker Resources

```yaml
services:
  localstack:
    image: localstack/localstack:latest
    deploy:
      resources:
        limits:
          memory: 2G
          cpus: "1.0"
    environment:
      - LOCALSTACK_HOST=0.0.0.0
```

---

## LocalStack Pro Features

### Recursos Avançados

- **Advanced Lambda**: Debugging, hot reload
- **RDS/Aurora**: Bancos relacionais
- **EKS**: Kubernetes
- **Cloud Pods**: Persistência na nuvem
- **Chaos Engineering**: Teste de falhas

### Ativação Pro

```bash
# Configurar auth token
export LOCALSTACK_AUTH_TOKEN=your-pro-token

# Iniciar com recursos Pro
localstack start
```

---

## Scripts de Automação

### Script de Setup Completo

```bash
#!/bin/bash
# setup-localstack.sh

set -e

echo "🚀 Configurando ambiente LocalStack..."

# Verificar dependências
command -v docker >/dev/null || { echo "Docker não encontrado!"; exit 1; }
command -v aws >/dev/null || { echo "AWS CLI não encontrado!"; exit 1; }

# Iniciar LocalStack
echo "📋 Iniciando LocalStack..."
localstack start -d

# Aguardar estar pronto
echo "⏳ Aguardando LocalStack..."
timeout 60 bash -c 'until curl -s http://localhost:4566/health >/dev/null 2>&1; do sleep 1; done'

# Configurar aliases
echo "⚙️ Configurando aliases..."
alias awslocal="aws --endpoint-url=http://localhost:4566 --region=us-east-1"

# Criar recursos básicos
echo "🏗️ Criando recursos básicos..."
awslocal s3 mb s3://dev-bucket
awslocal dynamodb create-table \
    --table-name dev-table \
    --attribute-definitions AttributeName=id,AttributeType=S \
    --key-schema AttributeName=id,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST

echo "✅ LocalStack configurado e pronto!"
echo "🌐 Health check: http://localhost:4566/health"
echo "📊 Dashboard: http://localhost:4566/_localstack/cockpit (Pro)"
```

### Script de Limpeza

```bash
#!/bin/bash
# cleanup-localstack.sh

echo "🧹 Limpando ambiente LocalStack..."

# Parar LocalStack
localstack stop

# Remover containers órfãos
docker system prune -f

# Limpar dados (cuidado!)
read -p "Remover dados persistentes? [y/N]: " -n 1 -r
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf ./localstack-data
    echo "🗑️ Dados removidos"
fi

echo "✨ Limpeza concluída!"
```

---

## Boas Práticas

### Desenvolvimento

1. **Use profiles específicos** para LocalStack
2. **Mantenha scripts de setup** versionados
3. **Configure timeouts apropriados**
4. **Use Docker Compose** para ambientes complexos
5. **Implemente health checks** em scripts

### Testing

1. **Testes isolados** - cada teste limpa seus recursos
2. **Fixtures** para dados de teste
3. **Mocks** quando LocalStack não for necessário
4. **Integração contínua** com LocalStack

### Produção

1. **Nunca use LocalStack** em produção
2. **Valide na AWS real** antes do deploy final
3. **Documente diferenças** entre LocalStack e AWS
4. **Mantenha versões sincronizadas**

---

## Troubleshooting Comum

### Problema: Lambda não executa

```bash
# Verificar logs
docker logs localstack_main | grep lambda

# Verificar executor
echo $LAMBDA_EXECUTOR

# Reset completo
localstack stop
docker system prune -f
localstack start
```

### Problema: Performance lenta

```bash
# Usar executor local
LAMBDA_EXECUTOR=local localstack start

# Limitar serviços
SERVICES=s3,lambda localstack start

# Verificar recursos Docker
docker stats localstack_main
```

### Problema: Dados não persistem

```bash
# Verificar configuração
echo $PERSISTENCE
echo $DATA_DIR

# Verificar volumes Docker
docker inspect localstack_main | jq '.Mounts'
```

---

## Recursos Adicionais

### Comunidade

- [Discord LocalStack](https://discord.gg/localstack)
- [GitHub Discussions](https://github.com/localstack/localstack/discussions)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/localstack)

### Ferramentas

- **LocalStack Desktop**: Interface gráfica
- **LocalStack CLI**: Comandos avançados
- **Terraform Provider**: Recursos específicos
- **CDK Constructs**: Construções customizadas

---

## Certificação e Próximos Passos

### Validação de Conhecimento

1. Criar aplicação completa com 5+ serviços
2. Implementar CI/CD com LocalStack
3. Configurar monitoramento e debugging
4. Otimizar performance e recursos

### Caminhos Avançados

- **AWS SAM + LocalStack**
- **CDK + LocalStack**
- **Serverless Framework + LocalStack**
- **Pulumi + LocalStack**

---

## Conclusão

🎉 **Parabéns!** Você completou o treinamento LocalStack!

### O que você aprendeu

- ✅ Conceitos fundamentais do LocalStack
- ✅ Instalação e configuração completa
- ✅ Uso de serviços AWS essenciais
- ✅ Desenvolvimento de aplicações serverless
- ✅ Integrações com IaC e CI/CD
- ✅ Projetos práticos e reais
- ✅ Debugging e troubleshooting
- ✅ Boas práticas de desenvolvimento

### Próximos passos sugeridos

1. **Aplique em projetos reais**
2. **Explore recursos Pro** se necessário
3. **Contribua para a comunidade**
4. **Mantenha-se atualizado** com releases
5. **Compartilhe conhecimento** com sua equipe

---

**⏰ Tempo total**: ~8-10 horas  
**🎯 Nível alcançado**: Intermediário a Avançado

---

> 💡 **Dica Final**: LocalStack é uma ferramenta em constante evolução. Mantenha-se atualizado com as novidades e contribua para a comunidade quando possível!

Bons estudos e desenvolvimento produtivo! 🚀
