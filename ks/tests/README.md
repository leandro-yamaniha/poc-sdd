# Testing Examples for Spec-Driven Development

Este diretório contém **exemplos práticos de testes** para projetos seguindo **Spec-Driven Development (SDD)**.

## ⚠️ Nota Importante

Estes são **templates de referência** e **exemplos práticos**. Copie e adapte para seu projeto, personalizando conforme suas necessidades específicas.

---

## Princípios de Testes em SDD

### 1. **Spec é a Única Fonte de Verdade**
Todos os testes validam contra a spec OpenAPI/AsyncAPI, não contra implementação arbitrária.

### 2. **Pirâmide de Testes SDD**

```mermaid
graph TD
    A[E2E Tests<br/>10%] --> B[Contract Tests<br/>20%]
    B --> C[Integration Tests<br/>30%]
    C --> D[Unit Tests<br/>40%]
    
    style A fill:#ffebee
    style B fill:#fff3e0
    style C fill:#e3f2fd
    style D fill:#e8f5e9
```

**Diferença da pirâmide tradicional**: Contract tests têm peso maior em SDD, garantindo aderência à spec.

### 3. **Test-First (opcional) vs Spec-First (obrigatório)**

```
❌ Traditional TDD:
   Write test → Write code → Pass test

✅ SDD Flow:
   Write spec → Generate code/tests → Validate against spec → Implement business logic → Pass all tests
```

---

## Estrutura de Testes

```
ks/tests/
├── README.md                        # Este arquivo
├── unit/
│   ├── node/                        # Node.js/TypeScript examples
│   ├── python/                      # Python/FastAPI examples
│   └── java/                        # Java/Spring Boot examples
├── integration/
│   ├── node/
│   ├── python/
│   └── java/
├── contract/
│   ├── dredd/                       # Dredd examples (Node.js)
│   ├── schemathesis/                # Schemathesis examples (Python)
│   └── pact/                        # Pact examples (Java/Node.js/Python)
├── e2e/
│   ├── playwright/                  # Playwright examples (UI E2E)
│   ├── postman/                     # Postman collections
│   └── k6/                          # k6 load testing
└── fixtures/
    ├── data-generators/             # Generate test data from specs
    └── mocks/                       # Mock servers based on specs
```

---

## Tipos de Testes em SDD

### 1. **Unit Tests** (40%)

Testa unidades isoladas (funções, classes, métodos) sem dependências externas.

**Características**:
- Rápidos (ms)
- Mocks/stubs para dependências
- Foco em lógica de negócio

**Exemplo**:
```typescript
// unit/node/order-service.test.ts
describe('OrderService', () => {
  it('should validate order against spec schema', () => {
    const order = { id: 1, total: 100 };
    const result = validateOrderSchema(order);
    expect(result.valid).toBe(true);
  });
});
```

**Ver exemplos**:
- [unit/node/](unit/node/) - Jest + TypeScript
- [unit/python/](unit/python/) - pytest + Pydantic
- [unit/java/](unit/java/) - JUnit 5 + Mockito

---

### 2. **Integration Tests** (30%)

Testa integração entre componentes (controller → service → repository → database).

**Características**:
- Médios (segundos)
- Usa containers (Testcontainers, Docker Compose)
- Valida fluxos completos

**Exemplo**:
```python
# integration/python/test_order_api.py
def test_create_order_integration(client, db):
    response = client.post("/orders", json={"items": [...]})
    assert response.status_code == 201
    assert db.query(Order).count() == 1
```

**Ver exemplos**:
- [integration/node/](integration/node/) - Supertest + Postgres
- [integration/python/](integration/python/) - TestClient + SQLAlchemy
- [integration/java/](integration/java/) - Spring Test + Testcontainers

---

### 3. **Contract Tests** (20%) - **CRÍTICO EM SDD**

Valida que implementação **adere exatamente** à spec OpenAPI/AsyncAPI.

**Características**:
- Rápidos a médios
- Compara requests/responses com spec
- Detecta breaking changes

**Ferramentas**:
- **Dredd** (Node.js) - Spec-driven HTTP testing
- **Schemathesis** (Python) - Property-based testing
- **Pact** (Multi-language) - Consumer-driven contracts

**Exemplo Dredd**:
```bash
dredd specs/api.yaml http://localhost:3000
```

**Exemplo Schemathesis**:
```python
import schemathesis

schema = schemathesis.from_uri("http://localhost:8000/openapi.json")

@schema.parametrize()
def test_api(case):
    response = case.call()
    case.validate_response(response)
```

**Ver exemplos**:
- [contract/dredd/](contract/dredd/) - Dredd + Hooks
- [contract/schemathesis/](contract/schemathesis/) - Schemathesis + Hypothesis
- [contract/pact/](contract/pact/) - Pact provider/consumer tests

---

### 4. **E2E Tests** (10%)

Testa sistema completo (UI → API → Database → External APIs).

**Características**:
- Lentos (minutos)
- Ambiente staging/production-like
- Cenários de usuário reais

**Ferramentas**:
- **Playwright** - UI testing
- **Postman** - API testing
- **k6** - Load testing

**Exemplo Playwright**:
```typescript
test('user can create order', async ({ page }) => {
  await page.goto('/orders');
  await page.click('[data-test="create-order"]');
  await page.fill('[name="customer"]', 'John Doe');
  await page.click('[type="submit"]');
  await expect(page.locator('.success')).toBeVisible();
});
```

**Ver exemplos**:
- [e2e/playwright/](e2e/playwright/) - UI E2E tests
- [e2e/postman/](e2e/postman/) - API collections
- [e2e/k6/](e2e/k6/) - Performance tests

---

## Fixtures e Mocks

### Data Generators

Gera dados de teste a partir de schemas OpenAPI:

```typescript
// fixtures/data-generators/openapi-faker.ts
import { faker } from '@faker-js/faker';
import { generateMockDataFromSchema } from 'openapi-schema-faker';

const order = generateMockDataFromSchema(openapiSpec, 'Order');
// { id: 1, customer: "John Doe", total: 123.45, ... }
```

**Ver exemplos**:
- [fixtures/data-generators/](fixtures/data-generators/)

### Mock Servers

Cria mock servers baseados em specs:

```bash
# Prism mock server
prism mock specs/api.yaml

# Microcks
docker run -p 8080:8080 quay.io/microcks/microcks
```

**Ver exemplos**:
- [fixtures/mocks/](fixtures/mocks/)

---

## Estratégias de Teste por Camada

### Controllers

```typescript
// Foco: HTTP layer (req/res parsing, status codes)
describe('OrderController', () => {
  it('should return 400 for invalid request body', async () => {
    const response = await request(app).post('/orders').send({});
    expect(response.status).toBe(400);
    expect(response.body).toMatchSchema(errorSchema); // Valida contra spec
  });
});
```

### Services

```typescript
// Foco: Business logic, validações, orquestração
describe('OrderService', () => {
  it('should calculate total from items', () => {
    const items = [{ price: 10, quantity: 2 }, { price: 5, quantity: 3 }];
    const total = orderService.calculateTotal(items);
    expect(total).toBe(35);
  });
});
```

### Repositories

```typescript
// Foco: Queries, data persistence
describe('OrderRepository', () => {
  it('should save order to database', async () => {
    const order = await orderRepository.save(mockOrder);
    expect(order.id).toBeDefined();
  });
});
```

---

## Cobertura de Testes

### Metas SDD

| Tipo | Cobertura Mínima | Ideal |
|------|------------------|-------|
| **Unit Tests** | 70% | 80%+ |
| **Integration Tests** | 60% | 75%+ |
| **Contract Tests** | 100% endpoints | 100% |
| **E2E Tests** | Happy paths | Critical flows |

### Como Medir

**Node.js (Jest)**:
```bash
npm run test:coverage
```

**Python (pytest)**:
```bash
pytest --cov=app --cov-report=html
```

**Java (JaCoCo)**:
```bash
mvn test jacoco:report
```

---

## CI/CD Integration

Todos os testes devem rodar em CI (ver [ks/ci/](../ci/)):

```yaml
# GitHub Actions example
jobs:
  test:
    steps:
      - run: npm run test:unit
      - run: npm run test:integration
      - run: npm run test:contract
      - run: npm run test:e2e
```

---

## Debugging Tests

### Node.js

```bash
# Debug com VSCode
node --inspect-brk node_modules/.bin/jest --runInBand

# Debug específico
npm test -- --testNamePattern="should create order"
```

### Python

```bash
# Debug com pytest
pytest -vv -s tests/test_orders.py::test_create_order

# Com breakpoint
pytest --pdb
```

### Java

```bash
# Maven debug
mvn test -Dmaven.surefire.debug

# Gradle debug
./gradlew test --debug-jvm
```

---

## Melhores Práticas

### ✅ DO

- ✅ Escreva tests que validam contra spec OpenAPI
- ✅ Use factories/builders para dados de teste
- ✅ Isole tests (sem estado compartilhado)
- ✅ Nomeie tests de forma descritiva (`should_create_order_when_valid_data`)
- ✅ Use Testcontainers para databases em testes
- ✅ Gere dados de teste a partir de schemas OpenAPI
- ✅ Rode contract tests em todo commit

### ❌ DON'T

- ❌ Hardcode valores de teste sem relação com spec
- ❌ Compartilhe estado entre tests
- ❌ Faça tests dependentes de ordem de execução
- ❌ Ignore contract tests ("vou fazer depois")
- ❌ Use dados de produção em tests
- ❌ Faça tests frágeis (dependentes de timings, ordem aleatória)

---

## Recursos Adicionais

### Documentação

- [SDD Workflow](../../docs/fundamentals/workflow.md)
- [CI/CD Templates](../ci/README.md)
- [VS Code Integration](../../docs/coding-practices/vscode-integration.md)

### Ferramentas

| Ferramenta | Tipo | Link |
|------------|------|------|
| **Jest** | Unit/Integration (Node.js) | [jestjs.io](https://jestjs.io/) |
| **pytest** | Unit/Integration (Python) | [pytest.org](https://pytest.org/) |
| **JUnit 5** | Unit/Integration (Java) | [junit.org](https://junit.org/) |
| **Dredd** | Contract (Node.js) | [dredd.org](https://dredd.org/) |
| **Schemathesis** | Contract (Python) | [schemathesis.io](https://schemathesis.io/) |
| **Pact** | Contract (Multi-lang) | [pact.io](https://pact.io/) |
| **Testcontainers** | Integration | [testcontainers.org](https://testcontainers.org/) |
| **Playwright** | E2E | [playwright.dev](https://playwright.dev/) |
| **Prism** | Mock server | [stoplight.io/prism](https://stoplight.io/prism) |

---

## Troubleshooting

### ❌ "Contract tests failing for valid implementation"

**Causa**: Spec e código dessincroni zados

**Solução**:
1. Verifique que spec está atualizada
2. Rode `spectral lint specs/api.yaml`
3. Compare response schema com implementação

### ❌ "Integration tests flaky"

**Causa**: Estado compartilhado, race conditions

**Solução**:
1. Use Testcontainers (isolated databases)
2. Reset estado entre tests
3. Use `beforeEach` / `afterEach` properly

### ❌ "Tests too slow"

**Causa**: Muitos E2E, poucos unit tests

**Solução**:
1. Mova lógica para unit tests
2. Paraleliza testes (`jest --maxWorkers=4`)
3. Use in-memory databases para unit tests

---

## Contribuindo

Encontrou um problema ou tem sugestão de melhoria? Abra uma issue ou PR seguindo [MAINTENANCE.md](../../docs/MAINTENANCE.md).
