# Módulo 02 - Instalação e Configuração

## Objetivos de Aprendizagem

Ao final deste módulo, você será capaz de:

- Instalar Docker no macOS
- Instalar LocalStack CLI
- Iniciar LocalStack pela primeira vez
- Configurar AWS CLI para usar LocalStack
- Verificar se tudo está funcionando

---

## Pré-requisitos

Antes de começar, certifique-se de que você tem:

- macOS (este guia é específico para Mac)
- Acesso de administrador
- Conexão com internet para downloads iniciais
- Pelo menos 4GB de RAM livres
- 2GB de espaço em disco

---

## Passo 1: Instalação do Docker

LocalStack roda em containers Docker, então precisamos instalar Docker primeiro.

### Opção A: Docker Desktop (Recomendado)

1. **Baixe o Docker Desktop:**

   - Acesse: <https://www.docker.com/products/docker-desktop>
   - Baixe para macOS (Intel ou Apple Silicon)

2. **Instale o Docker Desktop:**

   ```bash
   # Abra o arquivo .dmg baixado e arraste Docker para Applications
   # Depois execute:
   open /Applications/Docker.app
   ```

3. **Verifique a instalação:**

   ```bash
   docker --version
   # Saída esperada: Docker version 20.x.x, build...

   docker run hello-world
   # Deve baixar e executar um container de teste
   ```

### Opção B: Homebrew

```bash
# Instale Homebrew se não tiver
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Instale Docker
brew install --cask docker

# Inicie o Docker
open /Applications/Docker.app
```

### ⚠️ Solução de Problemas Docker

**Problema**: "Docker daemon is not running"

```bash
# Solução: Inicie o Docker Desktop
open /Applications/Docker.app
# Aguarde aparecer o ícone da baleia na barra de menu
```

**Problema**: "Permission denied"

```bash
# Solução: Adicione seu usuário ao grupo docker
sudo dscl . -append /Groups/docker GroupMembership $USER
```

---

## Passo 2: Instalação do LocalStack

### Método 1: Python pip (Recomendado)

```bash
# Verifique se tem Python 3.8+
python3 --version
# Saída esperada: Python 3.8.x ou superior

# Instale LocalStack
pip3 install localstack

# Verifique a instalação
localstack --version
# Saída esperada: localstack 2.x.x
```

### Método 2: Docker (Alternativo)

```bash
# Puxe a imagem do LocalStack
docker pull localstack/localstack

# Crie um alias para facilitar
echo 'alias localstack="docker run --rm -it -p 4566:4566 -p 4571:4571 -v /var/run/docker.sock:/var/run/docker.sock localstack/localstack"' >> ~/.zshrc

# Recarregue o shell
source ~/.zshrc
```

### Método 3: Homebrew

```bash
brew install localstack/tap/localstack-cli
```

---

## Passo 3: Configuração Inicial

### Configurar Variáveis de Ambiente

Crie um arquivo de configuração:

```bash
# Crie o arquivo de configuração
touch ~/.localstack
```

Adicione as configurações básicas:

```bash
# Edite o arquivo
nano ~/.localstack

# Adicione estas linhas:
LOCALSTACK_HOST=localhost
EDGE_PORT=4566
DEBUG=1
SERVICES=s3,lambda,dynamodb,sqs,sns,apigateway
DATA_DIR=/tmp/localstack/data
```

### Configurar Profile no Shell

```bash
# Adicione ao seu .zshrc ou .bash_profile
echo 'export LOCALSTACK_HOST=localhost:4566' >> ~/.zshrc
echo 'export AWS_ACCESS_KEY_ID=test' >> ~/.zshrc
echo 'export AWS_SECRET_ACCESS_KEY=test' >> ~/.zshrc
echo 'export AWS_DEFAULT_REGION=us-east-1' >> ~/.zshrc

# Recarregue
source ~/.zshrc
```

---

## Passo 4: Primeira Execução

### Iniciar LocalStack

```bash
# Inicie LocalStack (primeira vez pode demorar - vai baixar images)
localstack start

# Em outro terminal, verifique se está rodando
curl http://localhost:4566/health
```

**Saída esperada:**

```json
{
  "services": {
    "s3": "available",
    "lambda": "available",
    "dynamodb": "available"
  }
}
```

### Parar LocalStack

```bash
# Para parar LocalStack
localstack stop

# Ou use Ctrl+C no terminal onde está rodando
```

---

## Passo 5: Configurar AWS CLI

### Instalar AWS CLI

```bash
# Instale AWS CLI v2
curl "https://awscli.amazonaws.com/AWSCLIV2.pkg" -o "AWSCLIV2.pkg"
sudo installer -pkg AWSCLIV2.pkg -target /

# Verifique
aws --version
# Saída: aws-cli/2.x.x Python/3.x.x Darwin/...
```

### Configurar Profile para LocalStack

```bash
# Configure um profile específico para LocalStack
aws configure set aws_access_key_id test --profile localstack
aws configure set aws_secret_access_key test --profile localstack
aws configure set region us-east-1 --profile localstack
aws configure set endpoint_url http://localhost:4566 --profile localstack
```

### Testar Configuração

```bash
# Inicie LocalStack se não estiver rodando
localstack start &

# Teste criando um bucket S3
aws s3 mb s3://meu-primeiro-bucket --profile localstack --endpoint-url=http://localhost:4566

# Liste buckets
aws s3 ls --profile localstack --endpoint-url=http://localhost:4566

# Deve mostrar: 2023-12-XX XX:XX:XX meu-primeiro-bucket
```

---

## Passo 6: Configuração Avançada (Opcional)

### Docker Compose Setup

Crie um arquivo `docker-compose.yml`:

```yaml
version: "3.8"
services:
  localstack:
    container_name: localstack_main
    image: localstack/localstack:latest
    ports:
      - "4566:4566"
      - "4571:4571"
    environment:
      - SERVICES=s3,lambda,dynamodb,sqs,sns,apigateway,iam
      - DEBUG=1
      - DATA_DIR=/tmp/localstack/data
      - LAMBDA_EXECUTOR=docker
      - DOCKER_HOST=unix:///var/run/docker.sock
    volumes:
      - "/tmp/localstack:/tmp/localstack"
      - "/var/run/docker.sock:/var/run/docker.sock"
    networks:
      - localstack-net

networks:
  localstack-net:
    name: localstack_network
```

### Usar com Docker Compose

```bash
# Inicie com docker-compose
docker-compose up -d

# Pare com docker-compose
docker-compose down
```

### Configurar LocalStack Pro (Opcional)

Se você tem uma licença Pro:

```bash
# Adicione sua auth key
echo 'export LOCALSTACK_AUTH_TOKEN=your-auth-token' >> ~/.zshrc
source ~/.zshrc

# Inicie com recursos Pro
LOCALSTACK_AUTH_TOKEN=your-token localstack start
```

---

## Verificação Final

Execute este checklist para garantir que tudo está funcionando:

### ✅ Checklist de Verificação

```bash
# 1. Docker está rodando?
docker ps
# Deve mostrar containers ou estar vazio (sem erros)

# 2. LocalStack está instalado?
localstack --version
# Deve mostrar versão

# 3. AWS CLI está instalado?
aws --version
# Deve mostrar versão

# 4. LocalStack está rodando?
localstack start &
curl http://localhost:4566/health
# Deve retornar JSON com serviços

# 5. AWS CLI funciona com LocalStack?
aws s3 ls --profile localstack --endpoint-url=http://localhost:4566
# Deve executar sem erros (pode estar vazio)
```

### 🔧 Script de Teste Completo

Salve este script como `test-localstack.sh`:

```bash
#!/bin/bash

echo "🧪 Testando LocalStack Setup..."

# Inicia LocalStack
echo "📋 Iniciando LocalStack..."
localstack start &
sleep 10

# Testa health check
echo "🏥 Verificando saúde dos serviços..."
curl -s http://localhost:4566/health | jq .

# Testa S3
echo "🪣 Testando S3..."
aws s3 mb s3://test-bucket --profile localstack --endpoint-url=http://localhost:4566
aws s3 ls --profile localstack --endpoint-url=http://localhost:4566

# Testa DynamoDB
echo "🗃️ Testando DynamoDB..."
aws dynamodb create-table \
    --table-name test-table \
    --attribute-definitions AttributeName=id,AttributeType=S \
    --key-schema AttributeName=id,KeyType=HASH \
    --billing-mode PAY_PER_REQUEST \
    --profile localstack \
    --endpoint-url=http://localhost:4566

aws dynamodb list-tables --profile localstack --endpoint-url=http://localhost:4566

echo "✅ Testes concluídos! LocalStack está funcionando."

# Para LocalStack
localstack stop
```

Execute o teste:

```bash
chmod +x test-localstack.sh
./test-localstack.sh
```

---

## Problemas Comuns e Soluções

### Problema: Port 4566 in use

```bash
# Encontre o processo usando a porta
lsof -i :4566

# Mate o processo
kill -9 PID_DO_PROCESSO
```

### Problema: Docker não inicia

```bash
# Reinicie o Docker
pkill Docker && open /Applications/Docker.app
```

### Problema: LocalStack não responde

```bash
# Limpe tudo e reinicie
docker system prune -a
localstack stop
localstack start
```

### Problema: Permissão negada

```bash
# Verifique permissões do Docker
sudo chown -R $USER /var/run/docker.sock
```

---

## Próximos Passos

🎉 **Parabéns!** Você agora tem LocalStack funcionando!

No próximo módulo, você vai:

1. Fazer seus primeiros comandos AWS
2. Criar recursos S3, DynamoDB
3. Entender os endpoints LocalStack
4. Explorar a interface web

---

## Resumo dos Comandos Importantes

```bash
# Gerenciar LocalStack
localstack start              # Iniciar
localstack stop               # Parar
localstack status             # Status
localstack logs               # Ver logs

# AWS CLI com LocalStack
aws s3 ls --profile localstack --endpoint-url=http://localhost:4566
aws dynamodb list-tables --profile localstack --endpoint-url=http://localhost:4566

# Health check
curl http://localhost:4566/health

# Docker management
docker ps                     # Ver containers
docker logs CONTAINER_ID      # Ver logs de container
```

---

**⏰ Tempo gasto**: ~45 minutos  
**📍 Próximo**: [03 - Primeiros Passos](../03-Primeiros-Passos/README.md)

---

> 💡 **Dica**: Salve os comandos que você mais usa como aliases no seu `.zshrc` para acelerar o desenvolvimento!
