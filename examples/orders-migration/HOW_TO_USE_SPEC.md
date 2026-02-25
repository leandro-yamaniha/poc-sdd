# Como Usar Este Exemplo de Spec (Guia para IA & Devs)

## Objetivo

Este documento guia **como este exemplo demonstra Spec-By-Design** e como usá-lo para gerar código com IA (ou implementar manualmente).

---

## 1. O que Você Tem Aqui

```
orders-migration/
├── SPEC.md                      ← 🔑 GROUND TRUTH (tudo começa aqui)
├── spec/
│   └── orders-openapi.yaml      ← Contrato formal (máquina-legível)
├── docker-compose.yml           ← Setup local (PostgreSQL + Node.js)
├── HOW_TO_USE_SPEC.md          ← Este arquivo
├── README.md                    ← Quick start
└── [Vazio] src/, tests/, etc   ← Será gerado/escrito
```

**A ideia**: Você tem SPEC COMPLETA (2 arquivos), mas **zero código implementado**. Isso é propositalmente minimizado para:
1. ✅ Não prescrever implementações (deixar flexível)
2. ✅ Demonstrar que spec é suficiente para todo o resto
3. ✅ Reduzir alucinações da IA (spec = ground truth)

---

## 2. Fluxo SDD (5 Passos)

### Passo 1: **Ler SPEC.md** (Ground Truth)

**Tempo**: 45-60 min (primeira vez)

**O quê fazer**:
1. Abrir `SPEC.md`
2. Ler seções em ordem:
   - Seção 1: Visão geral (problema, solução)
   - Seção 2: Stack (por que TypeScript, Express, PostgreSQL, etc.)
   - Seção 3: Arquitetura (MVC layers, pasta structure)
   - Seção 4: MVP scope (3 operações, checklist)
   - Seção 5: Segurança (auth, autorização, PII)
   - Seção 6: Testes (unit, integration, contract)
   - Seção 7: Como SDD funciona aqui

**Por que first**: 
- ✅ Entender "por quê" antes de "como"
- ✅ Decisions já foram tomadas (TypeScript, MVC, JWT, etc) → não é pra questionar
- ✅ MVP bem delimitado → saber o que NÃO fazer (no roadmap)

**Resultado esperado**: "Entendo o que vou construir e por quê"

---

### Passo 2: **Explorar OpenAPI Spec**

**Tempo**: 15-20 min

**O quê fazer**:
1. Abrir `spec/orders-openapi.yaml`
2. Focar em:
   - `/paths` → 3 operações (POST /orders, GET /orders, GET /orders/{id})
   - `/components/schemas` → tipos (Order, OrderItem, ErrorResponse)
   - `/securitySchemes` → JWT + escopos
3. Comparar com Seção 4 de SPEC.md → tudo match?

**Tools úteis** (visualizar OpenAPI):
- [Swagger UI Online](https://editor.swagger.io/) — copiar/colar YAML
- [ReDoc Online](https://redoc.ly/docs/redoc/) — visualização mais bonita
- VS Code extension: "OpenAPI (Swagger) Editor" (redhat.openapi.vscode)

**Resultado esperado**: "Entendo o contrato HTTP formal"

---

### Passo 3: **Setup Local (Docker)**

**Tempo**: 5-10 min (primeiro run, depois instantâneo)

**Comandos**:
```bash
# Na raiz do projeto
docker-compose up -d

# Verificar que está rodando
docker-compose ps
#NAME                  STATUS
#orders-postgres       Up 12 seconds (healthy)
#orders-app            Up 8 seconds

# Ver logs (útil para debugging)
docker-compose logs -f app
docker-compose logs -f postgres
```

**O que esperar**:
- ✅ PostgreSQL rodando em localhost:5432
- ✅ Node.js app rodando em localhost:3000
- ✅ Mas app vai falhar (código não existe ainda) — isso é OK

**Se quiser parar**:
```bash
docker-compose down      # Para containers
docker-compose down -v   # Para + delete volumes (BD limpo)
```

**Resultado esperado**: "Tenho DB + infraestrutura rodando localmente"

---

### Passo 4: **Gerar/Implementar Código**

#### Opção A: Usar IA (Recomendado para aprender)

**Com GitHub Copilot, Claude, ou similar**:

```
Prompt (copiar/adaptar):

---

Você é especialista em Node.js/TypeScript + Spec-By-Design.

Contexto:
- Tenho SPEC completa em:
  - SPEC.md (objetivo, arquitetura, segurança, testes)
  - spec/orders-openapi.yaml (contrato OpenAPI)
  
Stack decidido:
- Node.js 20 LTS
- TypeScript
- Express.js
- PostgreSQL 15
- Jest + Supertest (testes)
- Pact (contract testing)

TODO:
- Gerar scaffolding TypeScript em src/
  - src/index.ts (app entry point, middleware)
  - src/routes/v1/orders.routes.ts (Express Router)
  - src/controllers/orders.controller.ts (HTTP layer)
  - src/services/orders.service.ts (business logic)
  - src/repositories/orders.repository.ts (DB queries)
  - src/models/order.model.ts (types)
  - src/middleware/ (auth, validation, error handler)
  - src/config/ (database, env, logger)

- Gerar testes skeleton em tests/
  - tests/unit/orders.service.test.ts
  - tests/integration/orders.integration.test.ts
  - tests/contract/orders.pact.test.ts

- Gerar package.json com deps
- Gerar Dockerfile
- Gerar .env.example

Requisitos importantes:
1. SPEC é ground truth → nada além do MVP
2. Nenhum código assumido não na SPEC (ex: payment, webhooks)
3. Testes devem ser runnable (não placeholder)
4. Security: JWT, rate limiting, PII masking em logs
5. Arquitetura: MVC layers conforme SPEC.md Seção 3

Comece com:
1. package.json + npm install instructions
2. src/index.ts + middleware setup
3. src/routes + controllers skeleton
4. models/types

---
```

**Onde colar**:
- GitHub Copilot Chat: `Ctrl+Shift+I` → paste acima
- Claude/ChatGPT: Criar conversa nova → paste acima
- Windsurf/Cursor: Similar (IDE-specific)

**Como proceder**:
1. Cole prompt acima (customizar se needed)
2. Wait IA gera → copiar/paste em arquivos
3. Rodar `npm install` → testes vão falhar (será preenchida)
4. Iterar: "Implementa POST /orders controller" → "Implementa validation middleware" → etc.

#### Opção B: Implementar Manually (Learning + Controle)

**Tempo estimado**: 20-30 horas (completo)

**Guias úteis**:
- [ks/services/node/README.md](/ks/services/node/README.md) — Template + arquitetura Node.js
- [Express.js Docs](https://expressjs.com/) — Framework REST
- [TypeScript Handbook](https://www.typescriptlang.org/docs/) — Tipos
- [Jest Docs](https://jestjs.io/) — Testes
- [Pact JS Docs](https://docs.pact.foundation/implementation_guides/javascript) — Contract testing

**Ordem recomendada**:
1. `src/models/order.model.ts` — types (simples)
2. `src/config/database.ts` — conexão PostgreSQL (setup)
3. `src/repositories/orders.repository.ts` — SQL queries
4. `src/services/orders.service.ts` — business logic
5. `src/middleware/` — auth, validation, error handler
6. `src/controllers/orders.controller.ts` — HTTP layer
7. `src/routes/v1/orders.routes.ts` — routing
8. `src/index.ts` — app startup, middleware pipeline
9. `tests/unit/` → `tests/integration/` → `tests/contract/`
10. `Dockerfile` + `package.json`

---

### Passo 5: **Validar Contra SPEC**

#### 5.1 Rodar Testes

```bash
# Instalar deps
npm install

# Testes unitários
npm test -- --testPathPattern=unit

# Testes de integração (precisa DB rodando)
npm test -- --testPathPattern=integration

# Contract tests (valida vs OpenAPI schema)
npm test -- --testPathPattern=contract

# Todos testes
npm test

# Coverage
npm test -- --coverage
```

**O que validar**:
- ✅ Todos testes passando
- ✅ Coverage 80%+ (goal)
- ✅ Contract tests: response respeitam OpenAPI schema

#### 5.2 Testar Manualmente

```bash
# Subir servidor
npm run dev    # Com hot reload

# Em outro terminal: fazer requests
curl -X POST http://localhost:3000/v1/orders \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{
    "customerId": "550e8400-e29b-41d4-a716-446655440000",
    "items": [{"productId": "p1", "quantity": 2, "pricePerUnit": 99.99}]
  }'
```

**Usar Postman/Insomnia** (mais fácil):
1. Abrir app
2. Import `spec/orders-openapi.yaml` → auto-gera requests
3. Configurar `Authorization` header com JWT token
4. Test cada operação

#### 5.3 Validar com OpenAPI Validator

```bash
# Npm package: openapi-validator-cli
npm install -g openapi-validator-cli

# Validar spec
openapi-validator spec/orders-openapi.yaml

# Resultado esperado: "valid" ✅
```

#### 5.4 SAST (Security scanning)

```bash
# Instalar Semgrep (open source code scanner)
brew install semgrep  # macOS
# ou npm install -g semgrep

# Escanear código
semgrep --config "p/nodejs" src/

# Flags esperadas: ⚠️ (warnings) — nenhuma crítica
```

---

## 3. Checklist de Completude (Quando Terminar)

**MVP Completeness** (todos items devem estar ✅):

- [ ] `SPEC.md` entendido → pode explicar cada seção
- [ ] `spec/orders-openapi.yaml` válido → `openapi-validator` passa
- [ ] `src/` scaffolding completo → pasta structure match SPEC.md 3.2
- [ ] Modelos TypeScript definidos → `Order`, `CreateOrderRequest`, `ErrorResponse`
- [ ] Controllers + Services + Repositories → MVC separação clara
- [ ] Middleware: Auth (JWT) + Validation (OpenAPI) + Error handler
- [ ] 3 operações implementadas → POST, GET /{id}, GET (list)
- [ ] Testes unitários → 80%+ coverage em services
- [ ] Testes integração → todos paths cobertos (happy + error)
- [ ] Testes contrato → response valida vs OpenAPI (Pact)
- [ ] `npm test` → todos passando
- [ ] `npm run dev` → servidor roda, sem erros
- [ ] `docker-compose up` → BD + app live
- [ ] Security: JWT + scopes + rate limiting + PII masking
- [ ] Documentação: `README.md` com quick start
- [ ] Dockerfile + .env.example

---

## 4. Erros Comuns & Como Evitar

### ❌ Erro 1: Tentar Adicionar Features Não Na SPEC

**Problema**:
- Quer adicionar "login endpoint" → não está em SPEC (Seção 4)
- Quer adicionar "refunds" → for roadmap (v2.0)

**Solução**:
- ✅ Quando tentação bater, voltar para SPEC.md Seção 4 (MVP Scope)
- ✅ "Isso não está aqui → será v2.0"
- ✅ Manter focus → completar MVP bem antes de adicionar

### ❌ Erro 2: Divergir da SPEC na Implementação

**Problema**:
- SPEC diz: `GET /orders` retorna array `data` com paginação
- Código gera: `results` ou `items` (diferente)

**Solução**:
- ✅ Sempre ter OpenAPI YAML aberto lado-a-lado
- ✅ Contract tests (Pact) vão pegar divergências
- ✅ Se achar problema: **atualizar SPEC PRIMEIRO**, depois código

### ❌ Erro 3: Esquecer Testes

**Problema**:
- "Vou escrever testes depois" → nunca faz
- Código fica sem evidência de qualidade

**Solução**:
- ✅ TDD mindset: spec → test → code
- ✅ Cada função tem teste antes/depois
- ✅ Contract tests obrigatórios (valida spec)

### ❌ Erro 4: Security "Later"

**Problema**:
- "Primeiro faço funcionar, depois adiciono JWT"
- Resultado: app inseguro em produção

**Solução**:
- ✅ JWT desde o start (está na SPEC Seção 5)
- ✅ Auth middleware primeiro
- ✅ Testar com/sem token nos testes de integração

---

## 5. Próximas Iterações (v2.0+)

Quando MVP está completo + deployado, roadmap é:

### V2.0 Features:
- [ ] Refund management (`POST /orders/{id}/refunds`)
- [ ] Webhooks (`/webhooks` subscribe/publish)
- [ ] Payment integration (Stripe)
- [ ] Email notifications (SendGrid)

**Processo SDD**:
1. **Update SPEC.md** com nova seção (ex: "Seção 9: Refunds")
2. **Update OpenAPI** com novos paths/schemas
3. **Gerar código** via IA/manual
4. **Testar** como passou (unit → integration → contract)
5. **Review** contra SPEC

---

## 6. Referências Úteis

### Dentro Deste Repo:

### SDD Concepts:

### Debugging:


## 7. Support & Questions

**Se travar**:

1. Reler seção relevante de SPEC.md (respostas estão lá)
2. Consultar [/ks/services/node/README.md](/ks/services/node/README.md) template
3. Testar com `npm test` → erro vai dizer o quê está errado
4. Usar IA (Copilot, Claude) com contexto de erro

**Comunidade**:


**Last Updated**: 2026-02-25  
**Example Version**: 1.0.0  
**SDD Status**: ✅ Approved & Ready to Implement
 [OpenAPI 3.1 Specification](https://spec.openapis.org/oas/v3.1.0)

