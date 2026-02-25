# Especificação: Orders Service v1.0 (Migration from Legacy PHP)

## 1. Visão Geral & Motivação

### Objetivo

Migrar API de pedidos de **PHP legado** (sem documentação, sem testes) para **Node.js + Express** com:
- Documentação formal (OpenAPI 3.1)
- Segurança integrada (JWT authentication)
- Testes automatizados (unit, integration, contract)
- Arquitetura escalável (MVC layers)

### Contexto

**Problema Atual**:
- API PHP antiga (v0.x) sem spec, sem tipagem
- Múltiplos consumidores (web mobile, parceiros): contrato não documentado
- Impossível gerar SDKs tipados
- Não há testes de contrato (API drift)
- Segurança não modelada na interface

**Solução SDD**:
- Spec OpenAPI é **fonte única de verdade (SSOT)**
- Implementação segue spec (validação automática)
- Clientes integram com mock server em paralelo
- Testes validam contrato

---

## 2. Stack Tecnológico - Decisões & Justificativas

### 2.1 Por que TypeScript?

**Escolha**: TypeScript (ECMAScript + tipos estáticos)

**Justificativas**:
- ✅ Tipos detectam erros em **compile time** (não em production)
- ✅ Melhor **DX** (autocompletar, refactoring seguro)
- ✅ **Padrão em times modernos** (GitHub, Microsoft, Google)
- ✅ Transpila para JavaScript (rodao Node.js 18+)

**Alternativa não escolhida**:
- ❌ JavaScript puro: menos segurança de tipos, mais erros em runtime

**Versão**: Node.js **20 LTS** (recomendada em 2026, ou mais recente)

---

### 2.2 Por que Express.js?

**Escolha**: Express.js v4.18+

**Justificativas**:
- ✅ Framework REST **minimalista** (fácil entender fluxo)
- ✅ Middleware pattern **alinhado com OpenAPI validator**
- ✅ **Ecossistema maduro** (4000+ pacotes npm compatíveis)
- ✅ **Comunidade grande** (Stack Overflow, documentação)

**Alternativas consideradas**:
- ⚠️ Fastify: mais performance, mas overkill para MVP
- ⚠️ Nest.js: mais enterprise, mais overhead

---

### 2.3 Por que PostgreSQL + Docker?

**Escolha**: PostgreSQL 15+ (relacional) + Docker Compose (orquestração local)

**Justificativas**:
- ✅ PostgreSQL: BD **relacional estabelecida**, ACID, JSON support
- ✅ Docker: **Ambiente reproduzível** (dev ≈ staging ≈ production)
- ✅ **docker-compose.yml simples**: `docker-compose up` = sistema rodando localmente

**Alternativas**:
- ❌ MongoDB: NoSQL, mas nossa data é relacional (Orders → Items)
- ❌ Instalação local: sem Docker → dev machine setup frágil

---

### 2.4 Por que Jest + Supertest?

**Escolha**: Jest (framework) + Supertest (HTTP requests)

**Justificativas**:
- ✅ Jest: **Padrão Node.js** desde 2016, em ~80% dos projetos
- ✅ Supertest: **Testa HTTP requests de verdade** (não mocks)
- ✅ **Fixtures reutilizáveis** (Jest beforeEach, afterEach)
- ✅ **Snapshots úteis** para respostas complexas

**Alternativas**:
- ⚠️ Mocha: mais antigo, setup mais verboso
- ⚠️ Vitest: novo, imaturo para 2026

---

### 2.5 Por que Pact para Contract Testing?

**Escolha**: Pact (contract testing framework)

**Justificativas**:
- ✅ **Valida se implementação respeita OpenAPI spec**
- ✅ **Previne API drift** (implementação diverge de spec)
- ✅ **Consumer-driven**: cliente define expectativa, provider valida
- ✅ **Industry standard**: usado por Amazon, Google, Microsoft

**Alternativas**:
- ⚠️ Schemathesis: mais para property-based testing
- ⚠️ Dredd: mais focado em REST, Pact é agnóstico

---

## 3. Arquitetura

### 3.1 Diagrama de Camadas

```
┌─────────────────────────────────────────────────────────┐
│  HTTP Request (Express Request)                         │
├─────────────────────────────────────────────────────────┤
│  Middleware Pipeline:                                   │
│  1. CORS (permissões cross-origin)                     │
│  2. Auth Middleware (JWT validation)                   │
│  3. OpenAPI Validator (req/res validation vs spec)     │
│  4. Error Handler (captura exceptions, formata erro)   │
├─────────────────────────────────────────────────────────┤
│  Controller Layer (orders-controller.ts)               │
│  - Extrair dados do request (já validados)             │
│  - Chamar service                                       │
│  - Formatar resposta HTTP (status, body)               │
│  - Passar erros para middleware                        │
├─────────────────────────────────────────────────────────┤
│  Service Layer (orders-service.ts)                     │
│  - LÓGICA DE NEGÓCIO pura                              │
│  - Validações de domínio (ex: items não vazio)         │
│  - Transações                                          │
│  - Chama repository para persistir                     │
│  - Lança erros de domínio (ValidationError, etc.)      │
├─────────────────────────────────────────────────────────┤
│  Repository Layer (orders-repository.ts)               │
│  - SQL queries (SELECT, INSERT, UPDATE, DELETE)        │
│  - Abstrai detalhes de BD                              │
│  - Raw data ↔ Domain models conversion                |
├─────────────────────────────────────────────────────────┤
│  Database Layer (PostgreSQL)                           │
│  - Persistência permanente                             │
└─────────────────────────────────────────────────────────┘
```

### 3.2 Estrutura de Pastas

```
orders-migration/
│
├── src/
│   ├── index.ts                    # Entry point: criar app, middleware, routes
│   │
│   ├── routes/
│   │   └── v1/
│   │       └── orders.routes.ts    # Express Router para /v1/orders/*
│   │
│   ├── controllers/
│   │   └── orders.controller.ts    # Lógica HTTP (req/res mapping)
│   │
│   ├── services/
│   │   └── orders.service.ts       # Lógica de negócio, validações
│   │
│   ├── repositories/
│   │   └── orders.repository.ts    # SQL queries via driver
│   │
│   ├── models/
│   │   ├── order.model.ts          # TypeScript interfaces (Order, CreateOrderRequest, etc.)
│   │   └── error.model.ts          # Tipos de erro padronizado
│   │
│   ├── middleware/
│   │   ├── auth.middleware.ts      # JWT token validation
│   │   ├── openapi-validator.mw.ts # Valida req/res contra OpenAPI spec
│   │   ├── error-handler.mw.ts     # Global exception handling
│   │   └── cors.mw.ts              # CORS configuration
│   │
│   ├── config/
│   │   ├── database.ts             # Conexão PostgreSQL (Pool)
│   │   ├── env.ts                  # Environment variables (.env)
│   │   └── logger.ts               # Logging estruturado (pino ou winston)
│   │
│   └── utils/
│       ├── errors.ts               # Custom error classes
│       └── helpers.ts              # Funções utilitárias
│
├── tests/
│   ├── unit/
│   │   └── orders.service.test.ts  # Jest: testa services isoladamente
│   │
│   ├── integration/
│   │   └── orders.integration.test.ts  # Supertest: testa fluxos HTTP
│   │
│   └── contract/
│       └── orders.pact.test.ts     # Pact: valida contra OpenAPI spec
│
├── spec/
│   ├── SPEC.md                     # Este arquivo (ground truth)
│   └── orders-openapi.yaml         # Contrato formal OpenAPI 3.1
│
├── .github/
│   └── workflows/
│       ├── ci.yml                  # GitHub Actions: testes + lint + contract
│       └── deploy.yml              # GitHub Actions: build + push image
│
├── docker-compose.yml              # PostgreSQL + app
├── Dockerfile                      # Container image
├── .env.example                    # Environment variables template
├── package.json                    # npm dependencies
├── tsconfig.json                   # TypeScript config
├── jest.config.js                  # Jest config
├── .eslintrc.json                  # ESLint recommendations
├── HOW_TO_USE_SPEC.md             # Instruções: como gerar código com IA
└── README.md                        # Quick start
```

### 3.3 Decisões de Arquitetura

| Decisão | Escolha | Justificativa |
|---------|---------|----------------|
| **Padrão de camadas** | MVC (Controller/Service/Repository) | Separa concerns, facilita testes unitários |
| **Validação de entrada** | Middleware OpenAPI + Service | Middleware valida schema, Service valida lógica |
| **Tratamento de erros** | Try/catch + Global middleware | Padroniza respostas de erro consistently |
| **Banking patterns** | **NÃO usar transactions** no MVP | Simplified, depois evoluir se needed |
| **Caching** | **SEM caching** no MVP | Évita bugs de invalidação, later optimize |
| **Logging** | Estruturado em JSON | Pronto para produção (ELK, DataDog, etc.) |
| **Rate limiting** | Middleware simples (express-rate-limit) | Previne abuse, configurável |
| **Security** | JWT stateless | Escalável, sem session storage |

---

## 4. Escopo do MVP (Minimal Viable Product)

### ✅ DENTRO do Escopo (Será Implementado)

#### 4.1 Operação: `POST /v1/orders` (Criar Pedido)

**Descrição**: Cria novo pedido no sistema.

**Request**:
```json
{
  "customerId": "550e8400-e29b-41d4-a716-446655440000",
  "items": [
    { "productId": "p123", "quantity": 2, "pricePerUnit": 99.99 },
    { "productId": "p456", "quantity": 1, "pricePerUnit": 49.99 }
  ]
}
```

**Response (201 Created)**:
```json
{
  "id": "ord-uuid",
  "customerId": "550e8400-e29b-41d4-a716-446655440000",
  "status": "pending",
  "total": 249.97,
  "items": [...],
  "createdAt": "2026-02-25T10:30:00Z"
}
```

**Erros Possíveis**:
- `400 Bad Request`: items vazio, pricePerUnit negativo, etc.
- `401 Unauthorized`: sem token JWT
- `403 Forbidden`: escopo insuficiente
- `429 Too Many Requests`: rate limit excedido

**Segurança**:
- ✅ Requer JWT (Authorization: Bearer <token>)
- ✅ Requer escopo `orders:write`
- ✅ Campo `customerId` é PII — mascarado em logs
- ✅ Rate limit: 10 reqs/min por user

---

#### 4.2 Operação: `GET /v1/orders/{orderId}` (Obter Pedido)

**Descrição**: Retorna detalhes completos de um pedido.

**Path Parameters**:
- `orderId` (UUID): ID do pedido

**Response (200 OK)**:
```json
{
  "id": "ord-uuid",
  "customerId": "550e8400-e29b-41d4-a716-446655440000",
  "status": "pending",
  "total": 249.97,
  "items": [...],
  "createdAt": "2026-02-25T10:30:00Z"
}
```

**Erros Possíveis**:
- `401 Unauthorized`: sem token
- `403 Forbidden`: usuário tentando acessar pedido de outro user (apenas seu próprio ou admin)
- `404 Not Found`: pedido não existe

**Segurança**:
- ✅ Requer JWT
- ✅ **Autorização**: Usuário só vê seus próprios pedidos (customerId match), EXCEPT admin
- ✅ customerId mascarado em logs

---

#### 4.3 Operação: `GET /v1/orders` (Listar Pedidos)

**Descrição**: Lista todos os pedidos do usuário autenticado (paginado).

**Query Parameters**:
- `limit` (integer, default=20, max=100): Quantos resultados retornar
- `offset` (integer, default=0): Pátina (para paginação)
- `status` (string, optional): Filtrar por status: `pending|confirmed|shipped|delivered`

**Response (200 OK)**:
```json
{
  "data": [
    { "id": "ord-1", "customerId": "...", "status": "pending", ... },
    { "id": "ord-2", "customerId": "...", "status": "confirmed", ... }
  ],
  "totalCount": 42,
  "limit": 20,
  "offset": 0
}
```

**Erros Possíveis**:
- `401 Unauthorized`: sem token
- `400 Bad Request`: limit > 100, invertido offset/limit

**Segurança**:
- ✅ Requer JWT
- ✅ User vê só seus pedidos (filtro automático por customerId)
- ✅ Admin vê todos

---

### ❌ FORA do Escopo (Versão 2.0+)

- ❌ Payment integration (Stripe, PayPal)
- ❌ Email notifications (SendGrid)
- ❌ GraphQL API (REST only neste MVP)
- ❌ Webhooks (order.created events)
- ❌ Caching distribuído (Redis)
- ❌ Real-time subscriptions (WebSockets)
- ❌ Admin dashboard
- ❌ Refund management
- ❌ Tracking/shipping integration
- ❌ Search/filtering avançado (Elasticsearch)

### ✅ Checklist de Completude MVP

- [ ] SPEC.md definido (este documento)
- [ ] OpenAPI 3.1 YAML escrito (`spec/orders-openapi.yaml`)
- [ ] Scaffolding criado: `src/` com estrutura de pastas
- [ ] Models TypeScript definidos (`src/models/`)
- [ ] Controllers implementados (`src/controllers/`)
- [ ] Services implementados (`src/services/`)
- [ ] Repositories implementados (`src/repositories/`)
- [ ] Middleware implementado: auth, openapi-validator, error-handler
- [ ] Testes unitários (services) → cobertura 80%+
- [ ] Testes integração (fluxos HTTP) → todos paths cobertos
- [ ] Contract tests (Pact) → response valida contra OpenAPI
- [ ] SAST passou (Semgrep/SonarQube) → sem vulns críticas
- [ ] README.md com instruções de rodar
- [ ] `docker-compose.yml` com PostgreSQL
- [ ] CI/CD pipeline básico (GitHub Actions)
- [ ] Pode fazer PR → merge

---

## 5. Segurança (Security-By-Spec)

### 5.1 Autenticação

**Mecanismo**: JWT (JSON Web Token)

**Fluxo**:
1. Cliente faz `POST /auth/login` com credenciais (não em escopo MVP, mas documentado)
2. Backend retorna JWT token (ex: `eyJhb...`)
3. Cliente inclui em headers: `Authorization: Bearer eyJhb...`
4. Middleware valida assinatura + expiração

**Implementação**:
- Usar `jsonwebtoken` npm package
- Secret em `process.env.JWT_SECRET`
- TTL: 24 horas (recomendado em 2026)
- Algorithm: `HS256` (simples) ou `RS256` (complexo, criptografia assimétrica)

---

### 5.2 Autorização (RBAC)

**Escopos** (permissões granulares):
- `orders:read` — Pode listar/obter pedidos
- `orders:write` — Pode criar/atualizar pedidos
- `admin` — Pode tudo

**Por Operação**:
- `POST /orders` → requer `orders:write`
- `GET /orders/{id}` → requer `orders:read`
- `GET /orders` → requer `orders:read`

**Implementação**:
- JWT payload contém `scopes: ["orders:write", "orders:read"]`
- Middleware verifica: `req.user.scopes.includes("orders:write")`

---

### 5.3 Campos Sensíveis (PII)

**Identificadas**:
- `customerId` — Identificação pessoal (LGPD Article 5)
- `customerEmail` — Se incluir em futuro (Email é PII)

**Tratamento**:
- ✅ Mascarar em logs (ex: `cust_***400000`)
- ✅ Transmitir via HTTPS criptografado (assumed)
- ✅ Não incluir em error messages
- ✅ Manter encrypted at rest (opcional, pode omitir em MVP)

**Exemplo log correto**:
```
[INFO] Created order ord-123 for cust_***500 with total $250
✅ OK (masked customerId)

[ERROR] Failed to create order for customer 550e8400-e29b-41d4-a716-446655440000
❌ BAD (full UUID exposto)
```

---

### 5.4 Rate Limiting

**Objetivo**: Prevenir abuse (brute force, DDoS)

**Configuração**:
- 10 requisições por minuto por usuário (authenticated)
- 5 requisições por minuto por IP (unauthenticated)
- Header response: `RateLimit-Limit`, `RateLimit-Remaining`, `RateLimit-Reset`

**Implementação**:
- npm: `express-rate-limit` package
- Store em memória (simples) ou Redis (distribuído)

---

### 5.5 Versionamento de Segurança

**Política**: Se mudança de segurança, versionar API

**Exemplos**:
- v1 → v2: "Agora requer novo escopo `orders:delete`"
- v1 → v2: "JWT TTL reduzido de 7 dias para 1 dia"
- v1 → v2: "HTTPS obrigatório (não era antes)"

**Não fazer**: Silent patches de segurança (quebra confiança)

---

## 6. Testes

### 6.1 Testes Unitários (Jest)

**Arquivo**: `tests/unit/orders.service.test.ts`

**O que testa**: Service layer em isolamento (mock repository)

**Exemplo estructura**:
```typescript
describe('OrdersService', () => {
  describe('createOrder', () => {
    it('deve criar pedido se customerId + items válidos', () => {
      // Arrange: preparar dados
      const input = { customerId: 'u123', items: [{...}] };
      
      // Act: chamar função
      const result = service.createOrder(input);
      
      // Assert: verificar resultado
      expect(result.status).toBe('pending');
      expect(result.total).toBeGreaterThan(0);
    });

    it('deve rejeitar se items está vazio', () => {
      const input = { customerId: 'u123', items: [] };
      
      expect(() => service.createOrder(input))
        .toThrow('Items cannot be empty');
    });

    it('deve rejeitar se pricePerUnit é negativo', () => {
      const input = {
        customerId: 'u123',
        items: [{ productId: 'p1', qty: 2, pricePerUnit: -99.99 }]
      };
      
      expect(() => service.createOrder(input))
        .toThrow('Price cannot be negative');
    });
  });
});
```

**Cobertura esperada**: 80%+ do arquivo `services/orders.service.ts`

---

### 6.2 Testes de Integração (Supertest + Jest)

**Arquivo**: `tests/integration/orders.integration.test.ts`

**O que testa**: Fluxos HTTP completos (controller + service + repository)

**Pré-requisitos**:
- BD viva (PostgreSQL) — usar testcontainers ou docker-compose
- Servidor Express rodando
- JWT token de teste

**Exemplo estructura**:
```typescript
describe('Orders API', () => {
  let app: Express.Application;
  let token: string; // JWT válido

  beforeAll(() => {
    app = createApp();
    token = generateTestJWT({ customerId: 'user-123', scopes: ['orders:write'] });
  });

  describe('POST /v1/orders', () => {
    it('deve retornar 201 com pedido criado', async () => {
      const response = await request(app)
        .post('/v1/orders')
        .set('Authorization', `Bearer ${token}`)
        .send({
          customerId: 'user-123',
          items: [{ productId: 'p1', quantity: 2, pricePerUnit: 99.99 }]
        });
      
      expect(response.status).toBe(201);
      expect(response.body.id).toBeDefined();
      expect(response.body.status).toBe('pending');
      expect(response.body.total).toBe(199.98);
    });

    it('deve retornar 401 se sem token', async () => {
      const response = await request(app)
        .post('/v1/orders')
        .send({ customerId: 'user-123', items: [...] });
      
      expect(response.status).toBe(401);
    });

    it('deve retornar 400 se items vazio', async () => {
      const response = await request(app)
        .post('/v1/orders')
        .set('Authorization', `Bearer ${token}`)
        .send({ customerId: 'user-123', items: [] });
      
      expect(response.status).toBe(400);
      expect(response.body.code).toBe('VALIDATION_ERROR');
    });
  });

  describe('GET /v1/orders/{id}', () => {
    it('deve retornar 200 com detalhes do pedido', async () => {
      // Primeiro cria pedido
      const createRes = await request(app)
        .post('/v1/orders')
        .set('Authorization', `Bearer ${token}`)
        .send({ customerId: 'user-123', items: [...] });
      
      // Depois obtem
      const getRes = await request(app)
        .get(`/v1/orders/${createRes.body.id}`)
        .set('Authorization', `Bearer ${token}`);
      
      expect(getRes.status).toBe(200);
      expect(getRes.body.id).toBe(createRes.body.id);
    });

    it('deve retornar 403 se user tenta acessar pedido de outro', async () => {
      // Pedido de user-123
      const createRes = await request(app)
        .post('/v1/orders')
        .set('Authorization', `Bearer ${token123}`)
        .send({ customerId: 'user-123', items: [...] });
      
      // user-456 tenta acessar
      const tokenOtherUser = generateTestJWT({ customerId: 'user-456', scopes: ['orders:read'] });
      const getRes = await request(app)
        .get(`/v1/orders/${createRes.body.id}`)
        .set('Authorization', `Bearer ${tokenOtherUser}`);
      
      expect(getRes.status).toBe(403);
    });

    it('deve retornar 404 se pedido não existe', async () => {
      const res = await request(app)
        .get(`/v1/orders/non-existent-uuid`)
        .set('Authorization', `Bearer ${token}`);
      
      expect(res.status).toBe(404);
    });
  });

  describe('GET /v1/orders (list)', () => {
    it('deve retornar 200 com lista paginada', async () => {
      // Cria 3 pedidos
      ...
      
      // Lista
      const res = await request(app)
        .get('/v1/orders?limit=2&offset=0')
        .set('Authorization', `Bearer ${token}`);
      
      expect(res.status).toBe(200);
      expect(res.body.data.length).toBe(2);
      expect(res.body.totalCount).toBe(3);
    });

    it('deve filtrar por status', async () => {
      ...
      
      const res = await request(app)
        .get('/v1/orders?status=pending')
        .set('Authorization', `Bearer ${token}`);
      
      expect(res.body.data.every(o => o.status === 'pending')).toBe(true);
    });
  });
});
```

**Cobertura esperada**: Todos os paths do spec, happy path + edge cases (401, 403, 404, 400, etc.)

---

### 6.3 Contract Tests (Pact)

**Arquivo**: `tests/contract/orders.pact.test.ts`

**O que testa**: Response IMPLEMENTADA respeita SCHEMA SPEC (OpenAPI)

**Exemplo estructura**:
```typescript
describe('Orders Service Contract (vs OpenAPI)', () => {
  const openApiSpec = loadOpenApiSpec('spec/orders-openapi.yaml');
  const validator = new OpenApiValidator(openApiSpec);

  it('POST /orders response deve validar contra schema Order', async () => {
    // Fazer request real
    const response = await request(app)
      .post('/v1/orders')
      .set('Authorization', `Bearer ${token}`)
      .send({...});

    // Validar contra spec
    expect(() => {
      validator.validateResponse(
        'POST',
        '/orders',
        201,  // status code
        response.body
      );
    }).not.toThrow();
  });

  it('GET /orders/{id} response deve validar contra schema Order', async () => {
    const response = await request(app)
      .get('/v1/orders/some-id')
      .set('Authorization', `Bearer ${token}`);

    expect(() => {
      validator.validateResponse('GET', '/orders/{id}', 200, response.body);
    }).not.toThrow();
  });
});
```

**Benefício**: Previne que desenvolvimento **diverga da spec** inadvertidamente

---

## 7. Conformidade com SDD (Proof of Spec-Driven Development)

Este exemplo demonstra SDD porque:

1. ✅ **Spec em Markdown guia TUDO**
   - Este SPEC.md é source of truth
   - Cada seção (Stack, Arquitetura, MVP, Segurança, Testes) foi aprovada ANTES de escrever código

2. ✅ **Spec formal (OpenAPI YAML) é gerado/mantido junto**
   - `spec/orders-openapi.yaml` é referência para OpenAPI validator
   - Qualidade code is secondary to quality of spec

3. ✅ **Testes validam CONTRA spec**
   - Contract tests garantem implementação never diverge de OpenAPI schema
   - No API drift

4. ✅ **Estrutura de código segue padrão CLARO**
   - Controllers/Services/Repositories definidos em Seção 3.2
   - Cada dev sabe onde colocar cada coisa

5. ✅ **Segurança é parte da spec**
   - Auth, authorization, PII masking modelado em Seção 5
   - Não é "added later"

6. ✅ **MVP bem delimitado**
   - 3 operações listadas (POST, GET /{id}, GET)
   - Fora do scope explícito (não de fazer depois "just in case")

7. ✅ **Nada é implementado sem estar na spec**
   - Seção 4: MVP checklist força que tudo foi specced
   - Prevents scope creep

---

## 8. Como Usar Este Exemplo

### Passo 1: Ler a Spec (Este Documento)

**Tempo**: 30-45 min

- Entenda motivação (Seção 1)
- Entenda stack + decisões (Seção 2)
- Entenda arquitetura (Seção 3)
- Entenda MVP scope (Seção 4)
- Entenda segurança (Seção 5)
- Entenda testes (Seção 6)

**Resultado**: Você sabe exatamente o que será implementado + por quê

---

### Passo 2: Explorar OpenAPI Spec

**Arquivo**: `spec/orders-openapi.yaml`

**Tempo**: 10-15 min

- Leia paths, schemas, securitySchemes
- Compare com Seção 4 (MVP operations)
- Verifique que OpenAPI é **completo** (todas operações, todos campos, todas respostas)

**Resultado**: Você entende contrato HTTP formal

---

### Passo 3: Rodar Localmente

**Comandos**:
```bash
# Clone/cd
cd examples/orders-migration

# Setup .env (if needed)
cp .env.example .env

# Subir BD
docker-compose up -d

# (Next step: user will generate code + install deps + run)
npm install
npm run dev          # Start server
npm test             # Run all tests
npm run test:contract  # Run contract tests
npm run lint:sast    # Run SAST security
```

**Resultado**: Você tem sistema rodando localmente

---

### Passo 4: Explorar Código (Depois que Gerado)

**Estrutura em `src/`** (depois IA gerar):
- `routes/` → Express routing
- `controllers/` → HTTP request/response
- `services/` → Business logic
- `repositories/` → Database queries
- `models/` → TypeScript types
- `middleware/` → Express middleware (auth, validation, errors)

**Mapear cada arquivo → Seção 3.2 de SPEC.md**

**Resultado**: Code follows spec exactly

---

### Passo 5: Adicionar Feature Nova (Iteração 2.0)

**Processo SDD**:
1. **Atualize SPEC.md** — Adicione nova operação (ex: PATCH /orders/{id})
2. **Atualize OpenAPI** — Adicione path + schema
3. **Gere código** — Use IA com "gere PATCH endpoint conforme spec"
4. **Rode testes** — Validar

**NÃO faça ao contrário** (código primeiro, depois spec — isso é NOT SDD)

---

## 9. Referências

**Dentro deste Repo**:
- [ks/SPEC_TEMPLATE.md](/ks/SPEC_TEMPLATE.md) — Template master para qualquer spec
- [ks/services/node/README.md](/ks/services/node/README.md) — Node.js template
- [docs/fundamentals/concepts.md](/docs/fundamentals/concepts.md) — SDD princípios
- [docs/fundamentals/workflow.md](/docs/fundamentals/workflow.md) — SDD workflow
- [docs/security/sdd-security.md](/docs/security/sdd-security.md) — Security-By-Spec
- [docs/ai-ides/ai-enhanced-sdd.md](/docs/ai-ides/ai-enhanced-sdd.md) — IA + SDD

**Externos**:
- [OpenAPI 3.1 Spec](https://spec.openapis.org/oas/v3.1.0)
- [Express.js Docs](https://expressjs.com/)
- [Jest Testing Framework](https://jestjs.io/)
- [Pact Reference](https://docs.pact.foundation/)

---

**SPEC Versão**: 1.0.0  
**Status**: APPROVED  
**Última Atualização**: 2026-02-25  
**Owner**: SDD Documentation Team

