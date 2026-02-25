# Node.js REST Service Template

Este é um **template scaffold** de como estruturar um serviço REST em Node.js seguindo **SDD (Spec-Driven Development)**.

## ⚠️ Nota Importante

Este diretório **NÃO contém código implementado**. É um **template de arquitetura**, estrutura de pastas e padrões recomendados.

Para **gerar código completo**, use IA (Claude, Copilot, Cursor) com este template como referência contextual.

---

## Princípios

1. **Design-First**: Spec OpenAPI é a fonte única de verdade (SSOT)
2. **MVC Layers**: Controllers → Services → Repositories
3. **TypeScript**: Tipos estáticos para segurança e DX
4. **Express.js**: Framework minimalista, middleware padrão
5. **Validação com OpenAPI**: Middleware valida req/res contra spec
6. **Testes Separados**: Unit tests (services), integration tests (fluxos)

---

## Estrutura de Pastas

```
rest-service-template/
├── src/
│   ├── index.ts                    # Entry point
│   ├── routes/
│   │   └── [domain].routes.ts      # Express Router para /[domain]/*
│   ├── controllers/
│   │   └── [domain].controller.ts  # HTTP layer (req/res)
│   ├── services/
│   │   └── [domain].service.ts     # Business logic, validações
│   ├── repositories/
│   │   └── [domain].repository.ts  # Database queries
│   ├── models/
│   │   ├── [domain].model.ts       # TypeScript interfaces
│   │   └── error.model.ts          # Tipos de erro padronizado
│   ├── middleware/
│   │   ├── auth.middleware.ts      # JWT validation
│   │   ├── openapi-validator.mw.ts # Valida req/res contra spec
│   │   ├── error-handler.mw.ts     # Global error handler
│   │   └── cors.mw.ts              # CORS config
│   ├── config/
│   │   ├── database.ts             # Conexão com BD
│   │   └── logger.ts               # Logging estruturado
│   └── utils/
│       └── helpers.ts              # Funções utilitárias
│
├── tests/
│   ├── unit/
│   │   └── [domain].service.test.ts         # Jest, testa services
│   ├── integration/
│   │   └── [domain].integration.test.ts     # Supertest, testa HTTP
│   └── contract/
│       └── [domain].pact.test.ts            # Pact, valida vs OpenAPI
│
├── spec/
│   └── [domain]-openapi.yaml                # Contrato REST formal
│
├── package.json                             # Deps: express, typescript, jest, etc.
├── tsconfig.json                           # TypeScript config
├── jest.config.js                          # Jest config
├── .eslintrc.json                          # ESLint rules
├── .prettierrc.json                        # Prettier config
├── docker-compose.yml                      # BD local (PostgreSQL)
└── README.md                                # Instruções de uso

```

---

## Arquivos Principais Explicados

### `src/index.ts` (Entry Point)

```typescript
// Express app setup
// Middleware registration (auth, openapi-validator, cors, error-handler)
// Routes registration
// Server listen
```

**Responsabilidade**: Orchestrar application startup, middleware order é crítico.

---

### `src/routes/[domain].routes.ts`

```typescript
// Express Router
// Define paths para [domain] (ex: /orders, /users)
// Mapeamentos:
//   POST /[domain] → controller.create()
//   GET /[domain]/{id} → controller.get()
//   GET /[domain] → controller.list()
//   PATCH /[domain]/{id} → controller.update()
//   DELETE /[domain]/{id} → controller.delete()
```

**Responsabilidade**: Define rotas REST + middleware específico de contexto.

---

### `src/controllers/[domain].controller.ts`

```typescript
// Métodos: create(), get(), list(), update(), delete()
// Responsabilidade:
//   - Parse request (já feito por middleware OpenAPI validator)
//   - Call service
//   - Format response (JSON, status code)
//   - Error handling (catch + next)
```

**Não faz**: Lógica de negócio, validações complexas, queries.

---

### `src/services/[domain].service.ts`

```typescript
// Métodos: create(), get(), list(), update(), delete()
// Responsabilidade:
//   - Lógica de negócio
//   - Validações de domínio
//   - Transações
//   - Chama repository para BD
//   - Lança erros padrão (ex: NotFoundException, ValidationError)
```

**Importante**: Services são testados com Jest (unit tests).

---

### `src/repositories/[domain].repository.ts`

```typescript
// Métodos: create(), get(), list(), update(), delete()
// Responsabilidade:
//   - SQL queries
//   - Abstrai detalhes de BD (PostgreSQL, MySQL, etc.)
//   - Não tem lógica de negócio
```

---

### `src/middleware/openapi-validator.mw.ts`

```typescript
// Usa biblioteca: openapi-request-validator
// Valida AUTOMATICAMENTE:
//   - Estrutura de request (body, path params, query params)
//   - Tipos de dados
//   - Required fields
//   - Response (antes de enviar ao cliente)
// Se falhar: Retorna 400 com mensagem de validação
```

**Benefício**: Garante que implementação SEMPRE respeita spec.

---

### `tests/unit/[domain].service.test.ts`

```typescript
// Jest
// Testa serviços isoladamente
// Mock repository
//
// Exemplo:
// describe('OrdersService', () => {
//   describe('createOrder', () => {
//     it('deve criar ordem se dados válidos', () => { ... });
//     it('deve rejeitar se items vazio', () => { ... });
//   });
// });
```

**Cobertura esperada**: 80%+ do service layer.

---

### `tests/integration/[domain].integration.test.ts`

```typescript
// Supertest + Jest
// Testa fluxos HTTP completos
// Usa BD real (ou in-memory) + servidor Express real
//
// Exemplo:
// describe('Orders API', () => {
//   describe('POST /orders', () => {
//     it('deve retornar 201 com pedido criado', async () => {
//       const response = await request(app)
//         .post('/orders')
//         .set('Authorization', `Bearer ${token}`)
//         .send({ ... });
//       expect(response.status).toBe(201);
//     });
//   });
// });
```

**Cobertura esperada**: Happy path + edge cases (401, 403, 404, etc.).

---

### `tests/contract/[domain].pact.test.ts`

```typescript
// Pact (ou Schemathesis)
// Valida que resposta IMPLEMENTADA respeita SPEC (OpenAPI)
//
// Benefício: Previne API drift (implementação diverge de spec)
```

---

### `src/models/error.model.ts`

```typescript
// Tipos padronizados de erro
// Exemplo:
// class ValidationError extends Error { code = 'VALIDATION_ERROR'; ... }
// class NotFoundException extends Error { code = 'NOT_FOUND'; ... }
// class UnauthorizedException extends Error { code = 'UNAUTHORIZED'; ... }
```

---

## Stack Tecnológico (Recomendado)

| Aspecto | Tech | Razão |
|--------|------|-------|
| **Linguagem** | TypeScript | Tipos estáticos, melhor DX, erros em compile time |
| **Framework** | Express.js | Minimalista, middleware padrão, ecossistema maduro |
| **Validação** | openapi-request-validator | Integra direto com OpenAPI spec |
| **Testes Unit** | Jest | Padrão Node.js, rápido, snapshots |
| **Testes Integração** | Supertest | Testa HTTP requests realistas |
| **Testes Contrato** | Pact ou Schemathesis | Valida vs spec |
| **Linting** | ESLint | Erros de estilo, boas práticas |
| **Formatting** | Prettier | Estilo consistente automático |
| **Logging** | Pino ou Winston | Estruturado para production |
| **Database** | PostgreSQL + Knex/TypeORM | Relacional, migrations versionadas |
| **Auth** | JWT + jsonwebtoken | Stateless, escalável |

---

## Como Usar Este Template

1. **Copie este diretório** como base para novo serviço
2. **Substitua `[domain]`** com seu domínio (ex: `orders`, `users`, `payments`)
3. **Crie spec OpenAPI** em `spec/[domain]-openapi.yaml`
4. **Use IA (Claude, Copilot, Cursor) para gerar código**:
   ```
   Prompt:
   Gere a implementação completa de um serviço REST seguindo [spec],
   com estrutura em src/ (routes, controllers, services, repositories, middleware, models).
   Inclua testes unitários e integração.
   Não invente features fora do MVP definido em [spec].
   ```
5. **Rode testes**: `npm test`, `npm run test:integration`, `npm run test:contract`
6. **Validar SAST**: `npm run lint:sast`

---

## Decisões de Arquitetura

| Decisão | Escolha | Justificativa |
|---------|---------|----------------|
| **Pattern de camadas** | MVC (Controllers/Services/Repos) | Separa concerns, facilita testes |
| **Validação de entradas** | Middleware + Service | Middleware valida schema, Service valida lógica |
| **Tratamento de erros** | Try/catch + global middleware | Padroniza respostas |
| **Logging** | Estruturado (JSON) | Pronto para production / ELK stack |
| **Segurança** | JWT + auth middleware | Stateless, escalável, padrão |
| **Testes** | Unit (services) + Integration (fluxos) + Contract (vs spec) | Cobertura completa |

---

## Próximos Passos

1. **Copie este template**
2. **Personalize com seu domínio** (orders, users, etc.)
3. **Escreva OpenAPI spec** em `spec/`
4. **Use IA para gerar código** (`src/`, `tests/`)
5. **Rode testes** e valide
6. **Deploy** com confiança (spec guiou implementação)

---

**Versão**: 1.0  
**Última Atualização**: 2026-02-25  
**Owner**: SDD Documentation Team
