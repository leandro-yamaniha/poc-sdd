# CI/CD Templates for Spec-Driven Development

Este diretório contém **templates de CI/CD** prontos para uso com serviços seguindo **Spec-Driven Development (SDD)**.

## ⚠️ Nota Importante

Estes são **templates de referência**. Copie e adapte para seu projeto, personalizando:
- Nome do serviço
- Variáveis de ambiente
- Secrets (tokens de ferramentas)
- Estratégias de deploy específicas

---

## Princípios dos Workflows

### 1. **Spec-First Validation**
Specs OpenAPI/AsyncAPI são validadas **antes** do código:
```
Spec Validation → Code Lint → Tests → Security Scans → Build → Deploy
```

### 2. **Multi-Layer Security**
```mermaid
graph LR
    A[Spec Security<br/>42Crunch, Spectral] --> B[Code Security<br/>Semgrep, SonarCloud]
    B --> C[Dependency Security<br/>npm audit, Snyk]
    C --> D[Secret Detection<br/>GitGuardian, TruffleHog]
    D --> E[Deploy]
```

### 3. **Contract Testing**
Valida que implementação **adere** exatamente à spec:
- Testes Pact (consumer-driven)
- Testes Dredd (spec-driven)
- Testes Schemathesis (property-based)

### 4. **Fast Feedback**
```
Quick checks (lint, spec validation): 1-2 min
Unit tests: 2-3 min
Integration tests: 3-5 min
Security scans: 5-10 min
Total: < 15 min
```

---

## Estrutura dos Templates

```
ks/ci/
├── README.md                    # Este arquivo
├── workflows/
│   ├── node-service.yml         # Node.js/TypeScript REST services
│   ├── python-service.yml       # Python/FastAPI REST services
│   ├── java-service.yml         # Java/Spring Boot REST services
│   └── spec-validation.yml      # Validação standalone de specs
├── config/
│   ├── .spectral.yaml           # Regras Spectral para OpenAPI 3.1
│   ├── .semgrep.yml             # Regras Semgrep customizadas
│   └── sonar-project.properties # Config SonarQube/SonarCloud
└── scripts/
    ├── validate-spec.sh         # Script de validação de specs
    └── contract-test.sh         # Script de testes de contrato
```

---

## Workflows Disponíveis

### 1. Node.js Service (`workflows/node-service.yml`)

**Stack**: Node.js 20, TypeScript, Express.js, Jest

**Etapas**:
1. ✅ Spec validation (Spectral + 42Crunch)
2. ✅ Code lint (ESLint)
3. ✅ Unit tests (Jest)
4. ✅ Integration tests
5. ✅ Contract tests (Dredd)
6. ✅ SAST (Semgrep, SonarCloud)
7. ✅ SCA (npm audit, Snyk)
8. ✅ Secret detection (TruffleHog)
9. ✅ Build Docker image
10. ✅ Push to registry

**Uso**:
```bash
# Copiar para seu projeto
cp ks/ci/workflows/node-service.yml .github/workflows/ci.yml

# Configurar secrets no GitHub
# Settings > Secrets and variables > Actions > New repository secret
SONAR_TOKEN=<seu-token>
SNYK_TOKEN=<seu-token>
DOCKER_USERNAME=<seu-usuario>
DOCKER_PASSWORD=<seu-password>
```

---

### 2. Python Service (`workflows/python-service.yml`)

**Stack**: Python 3.11+, FastAPI, pytest, SQLAlchemy

**Etapas**:
1. ✅ Spec validation (Spectral + 42Crunch)
2. ✅ Code lint (Ruff, Black, mypy)
3. ✅ Unit tests (pytest)
4. ✅ Integration tests
5. ✅ Contract tests (Schemathesis)
6. ✅ SAST (Bandit, Semgrep)
7. ✅ SCA (pip-audit, Safety)
8. ✅ Secret detection
9. ✅ Build Docker image
10. ✅ Push to registry

**Uso**:
```bash
cp ks/ci/workflows/python-service.yml .github/workflows/ci.yml
# Configure secrets conforme Node.js
```

---

### 3. Java Service (`workflows/java-service.yml`)

**Stack**: Java 21, Spring Boot 3, Maven, JUnit 5

**Etapas**:
1. ✅ Spec validation
2. ✅ Code lint (Checkstyle, SpotBugs)
3. ✅ Unit tests (JUnit 5)
4. ✅ Integration tests (Spring Test)
5. ✅ Contract tests (Pact)
6. ✅ SAST (SpotBugs, SonarCloud)
7. ✅ SCA (OWASP Dependency Check)
8. ✅ Build JAR
9. ✅ Build Docker image
10. ✅ Push to registry

---

### 4. Spec Validation (`workflows/spec-validation.yml`)

**Uso**: Projetos que só têm specs (sem código ainda)

**Etapas**:
1. ✅ OpenAPI/AsyncAPI schema validation
2. ✅ Spectral linting (estilo, consistência)
3. ✅ Security audit (42Crunch)
4. ✅ Breaking change detection
5. ✅ Documentation generation

**Triggers**:
- Push em `specs/**/*.yaml`
- Pull requests modificando specs

---

## Configurações Necessárias

### Secrets do GitHub

| Secret | Descrição | Obrigatório? |
|--------|-----------|--------------|
| `SONAR_TOKEN` | Token SonarCloud/SonarQube | ✅ Sim (SAST) |
| `SNYK_TOKEN` | Token Snyk | ⚠️ Opcional (SCA) |
| `GITGUARDIAN_API_KEY` | Token GitGuardian | ⚠️ Opcional (Secret scan) |
| `DOCKER_USERNAME` | Usuário Docker Hub/Registry | ✅ Sim (Build) |
| `DOCKER_PASSWORD` | Senha/Token Docker Registry | ✅ Sim (Build) |
| `GITHUB_TOKEN` | Token GitHub (auto-provided) | ✅ Automático |

### Configuração do SonarCloud

1. Criar projeto em [sonarcloud.io](https://sonarcloud.io)
2. Gerar token: My Account > Security > Generate Token
3. Adicionar `SONAR_TOKEN` nos secrets do GitHub
4. Configurar `sonar-project.properties`:

```properties
# ks/ci/config/sonar-project.properties
sonar.projectKey=your-org_your-service
sonar.organization=your-org
sonar.sources=src
sonar.exclusions=**/tests/**,**/node_modules/**
sonar.tests=tests
sonar.javascript.lcov.reportPaths=coverage/lcov.info
```

---

## Personalização dos Workflows

### Exemplo: Adicionar Deploy ao Kubernetes

```yaml
# No final do workflow node-service.yml
deploy:
  needs: [build]
  runs-on: ubuntu-latest
  if: github.ref == 'refs/heads/main'
  steps:
    - name: Deploy to Kubernetes
      uses: azure/k8s-deploy@v4
      with:
        manifests: |
          k8s/deployment.yaml
          k8s/service.yaml
        images: |
          ${{ secrets.DOCKER_USERNAME }}/service:${{ github.sha }}
        namespace: production
```

### Exemplo: Adicionar Notificações Slack

```yaml
# Adicionar ao final de cada job
- name: Notify Slack
  if: failure()
  uses: slackapi/slack-github-action@v1
  with:
    webhook-url: ${{ secrets.SLACK_WEBHOOK_URL }}
    payload: |
      {
        "text": "❌ Build failed: ${{ github.repository }} - ${{ github.event.head_commit.message }}"
      }
```

---

## Scripts Auxiliares

### `scripts/validate-spec.sh`

Valida specs localmente antes de commit:

```bash
#!/bin/bash
# Executa validações de spec
spectral lint specs/*.yaml
audit-api specs/api.yaml --min-score 75
```

**Uso**:
```bash
chmod +x ks/ci/scripts/validate-spec.sh
./ks/ci/scripts/validate-spec.sh
```

### `scripts/contract-test.sh`

Executa testes de contrato localmente:

```bash
#!/bin/bash
# Node.js: Dredd
dredd specs/api.yaml http://localhost:3000

# Python: Schemathesis
schemathesis run specs/api.yaml --base-url http://localhost:8000

# Java: Pact
./mvnw test -Dtest=ContractTests
```

---

## Estratégias de Branch

### Gitflow (Recomendado para SDD)

```yaml
on:
  push:
    branches:
      - main        # Production
      - develop     # Staging
      - feature/*   # CI básico (lint + tests)
  pull_request:
    branches:
      - main
      - develop
```

**Jobs condicionais**:
```yaml
jobs:
  quick-checks:
    if: startsWith(github.ref, 'refs/heads/feature/')
    # Apenas lint + unit tests
  
  full-pipeline:
    if: github.ref == 'refs/heads/develop' || github.ref == 'refs/heads/main'
    # Pipeline completo + security scans
  
  deploy-staging:
    if: github.ref == 'refs/heads/develop'
    # Deploy em staging
  
  deploy-production:
    if: github.ref == 'refs/heads/main'
    # Deploy em production
```

---

## Otimizações de Performance

### 1. **Cache de Dependências**

```yaml
- uses: actions/cache@v3
  with:
    path: ~/.npm
    key: ${{ runner.os }}-node-${{ hashFiles('**/package-lock.json') }}
    restore-keys: |
      ${{ runner.os }}-node-
```

### 2. **Paralelização de Jobs**

```yaml
jobs:
  lint:
    runs-on: ubuntu-latest
  
  test:
    runs-on: ubuntu-latest
  
  security:
    runs-on: ubuntu-latest
  
  # Rodam em paralelo!
```

### 3. **Matrix Strategy** (Testar múltiplas versões)

```yaml
strategy:
  matrix:
    node-version: [18.x, 20.x]
    os: [ubuntu-latest, windows-latest]
steps:
  - uses: actions/setup-node@v3
    with:
      node-version: ${{ matrix.node-version }}
```

---

## Troubleshooting

### ❌ "Spectral não encontrado"

**Solução**:
```yaml
- name: Install Spectral
  run: npm install -g @stoplight/spectral-cli@latest
```

### ❌ "SonarCloud: Project not found"

**Solução**:
1. Verificar `sonar.projectKey` em `sonar-project.properties`
2. Confirmar projeto existe em sonarcloud.io
3. Verificar `SONAR_TOKEN` nos secrets

### ❌ "Docker build failed: permission denied"

**Solução**:
```yaml
- name: Login to Docker Hub
  uses: docker/login-action@v2
  with:
    username: ${{ secrets.DOCKER_USERNAME }}
    password: ${{ secrets.DOCKER_PASSWORD }}
```

---

## Recursos Adicionais

- [Spec-Driven Development Workflow](../../docs/fundamentals/workflow.md)
- [SAST Tools Guide](../../docs/security/sast-tools.md)
- [Docker Security & Performance](../../docs/migration/docker-security-performance.md)
- [VS Code Integration](../../docs/coding-practices/vscode-integration.md)

---

## Contribuindo

Encontrou um problema ou tem sugestão de melhoria? Abra uma issue ou PR seguindo as diretrizes em [MAINTENANCE.md](../../docs/MAINTENANCE.md).
