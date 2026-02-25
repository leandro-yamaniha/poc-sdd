# Orders Service API — Quick Start

**Status**: 🚀 Ready to implement (SPEC complete, code scaffolding pending)

## What is This?

Example of **Spec-By-Design (SDD)** in action:
- ✅ Complete specification (SPEC.md + OpenAPI YAML)
- ✨ Zero code implemented (intentionally minimized)
- 📚 Full documentation of architecture, security, testing
- 🎯 MVP scope clearly defined
- 🔒 Security-first design

**Goal**: Demonstrate that a well-defined spec is sufficient to guide implementation, reducing AI hallucinations and ensuring quality.

---

## Quick Navigation

### For Specification
👉 **Start here**: [SPEC.md](./SPEC.md) — Complete specification (30-45 min read)

**Covers**:
- Why TypeScript, Express, PostgreSQL
- Architecture & folder structure
- MVP scope (3 endpoints)
- Security (JWT, authorization, PII)
- Testing strategy

### For Implementation Guide
👉 **Then read**: [HOW_TO_USE_SPEC.md](./HOW_TO_USE_SPEC.md) — Step-by-step guide for devs & AI

**Covers**:
- 5-step implementation flow
- How to use with AI (Copilot, Claude)
- Validation checklist
- Common pitfalls

### For API Contract
👉 **Reference**: [spec/orders-openapi.yaml](./spec/orders-openapi.yaml) — OpenAPI 3.1 formal contract

**Covers**:
- 3 REST endpoints (POST, GET, GET-list)
- Request/response schemas
- Security schemes (JWT + scopes)
- Error responses

---

## 5-Minute Quickstart

### 1. Setup Local Environment

```bash
# Prerequisites
- Docker & Docker Compose
- Node.js 20+ (for local development, optional if using Docker)

# Clone this directory (if not already done)
cd examples/orders-migration

# Start services (PostgreSQL + App)
docker-compose up -d

# Verify
docker-compose ps
# Should see: postgres (healthy) + app (running)
```

### 2. Understand the Spec

```bash
# Open in your editor/browser
# - SPEC.md (read for 30 min)
# - spec/orders-openapi.yaml (browse schemas)
```

### 3. Implement (Using AI or Manual)

**Option A: With GitHub Copilot**
```bash
# 1. Read prompts in HOW_TO_USE_SPEC.md (Section 4)
# 2. Use Copilot Chat (Ctrl+Shift+I) with provided prompts
# 3. Copy generated code to src/
```

**Option B: Manual Implementation**
```bash
# Follow step-by-step guide in HOW_TO_USE_SPEC.md (Section 2)
# Reference: /ks/services/node/README.md for architecture patterns
```

### 4. Validate

```bash
# Install dependencies
npm install

# Run tests
npm test

# Test manually
npm run dev    # Start server
curl http://localhost:3000/v1/orders  # (needs JWT header)
```

### 5. Check Progress

```bash
# Checklist: HOW_TO_USE_SPEC.md (Section 3)
# - All items should be ✅
```

---

## Directory Structure

```
orders-migration/
│
├── SPEC.md                    ← Ground truth (6 sections, 200+ lines)
├── HOW_TO_USE_SPEC.md        ← Implementation guide (step-by-step)
├── README.md                 ← This file
│
├── spec/
│   └── orders-openapi.yaml   ← OpenAPI 3.1 contract (machine-readable)
│
├── docker-compose.yml        ← PostgreSQL + Node.js services
├── Dockerfile                ← (Will be generated)
│
├── src/                      ← (Will be generated/implemented)
│   ├── index.ts             ← App entry point
│   ├── routes/              ← Express routers
│   ├── controllers/          ← HTTP layer
│   ├── services/            ← Business logic
│   ├── repositories/        ← Database queries
│   ├── models/              ← TypeScript types
│   ├── middleware/          ← Auth, validation, errors
│   └── config/              ← Environment, database
│
├── tests/                    ← (Will be implemented)
│   ├── unit/                ← Service tests (Jest)
│   ├── integration/         ← HTTP flow tests (Supertest)
│   └── contract/            ← OpenAPI validation (Pact)
│
├── package.json             ← Dependencies
├── tsconfig.json            ← TypeScript config
├── jest.config.js           ← Test config
└── .env.example             ← Environment template
```

---

## Implementation Phases

### Phase 1: Setup & Models ✨ START HERE
**Time**: 2-4 hours

```bash
# Create
src/models/order.model.ts      # TypeScript types
src/config/database.ts          # PostgreSQL connection
src/config/env.ts              # Environment variables
package.json                    # npm dependencies
```

**Validation**: TypeScript compiles without errors

---

### Phase 2: Data Layer
**Time**: 4-6 hours

```bash
# Create
src/repositories/orders.repository.ts  # SQL queries (INSERT, SELECT, UPDATE)
src/services/orders.service.ts         # Business logic

# Tests
tests/unit/orders.service.test.ts      # Unit test (mocked DB)
```

**Validation**: `npm test -- --testPathPattern=unit` passes

---

### Phase 3: HTTP Layer
**Time**: 6-8 hours

```bash
# Create
src/middleware/auth.middleware.ts              # JWT validation
src/middleware/openapi-validator.middleware.ts # Schema validation
src/middleware/error-handler.middleware.ts     # Global error handling
src/controllers/orders.controller.ts           # HTTP handlers
src/routes/v1/orders.routes.ts                 # Express routing
src/index.ts                                   # App setup

# Tests
tests/integration/orders.integration.test.ts   # HTTP flow tests
tests/contract/orders.pact.test.ts            # OpenAPI validation
```

**Validation**: 
- `npm test` passes (all tests)
- `npm run dev` server starts without errors
- `curl` requests work with valid JWT

---

### Phase 4: Polish & CI
**Time**: 2-4 hours

```bash
# Create
.github/workflows/ci.yml        # GitHub Actions: test + lint
.env.example                    # Template for env vars
Dockerfile                      # Container image
.eslintrc.json                  # Linting rules (optional)
README.md                       # Documentation
```

**Validation**:
- `docker-compose up` → both services healthy
- CI pipeline runs green
- Coverage 80%+

---

## API Endpoints (MVP)

All require `Authorization: Bearer <JWT_token>` header.

### 1. Create Order
```http
POST /v1/orders
Content-Type: application/json
Authorization: Bearer eyJhb...

{
  "customerId": "550e8400-e29b-41d4-a716-446655440000",
  "items": [
    { "productId": "p123", "quantity": 2, "pricePerUnit": 99.99 }
  ]
}

→ 201 Created
→ 400 Bad Request (validation error)
→ 401 Unauthorized (no token)
→ 403 Forbidden (missing "orders:write" scope)
→ 429 Too Many Requests (rate limited)
```

### 2. Get Order
```http
GET /v1/orders/550e8400-e29b-41d4-a716-446655440000
Authorization: Bearer eyJhb...

→ 200 OK
→ 401 Unauthorized
→ 403 Forbidden (trying to access another user's order)
→ 404 Not Found
```

### 3. List Orders
```http
GET /v1/orders?limit=20&offset=0&status=pending
Authorization: Bearer eyJhb...

→ 200 OK (paginated list)
→ 400 Bad Request (invalid params)
→ 401 Unauthorized
```

**Full API spec**: [spec/orders-openapi.yaml](./spec/orders-openapi.yaml)

---

## Key Design Decisions

| Decision | Choice | Why |
|----------|--------|-----|
| Language | TypeScript | Type safety + DX |
| Framework | Express.js v4 | Minimalist, middleware pattern |
| Database | PostgreSQL 15 | Relational, ACID, proven |
| Testing | Jest + Supertest + Pact | Unit + Integration + Contract |
| Auth | JWT (stateless) | Scalable, no session storage |
| Validation | OpenAPI middleware | Fail fast, validate schema |
| Errors | Structured responses | Consistent, machine-readable |
| Rate Limiting | express-rate-limit | Basic abuse prevention |
| Logging | JSON structured | Production-ready (ELK, DataDog) |

**See SPEC.md Section 2-3 for detailed justifications.**

---

## Security Highlights

- ✅ **JWT Authentication**: Required for all endpoints
- ✅ **RBAC Authorization**: Scopes = fine-grained permissions
- ✅ **PII Masking**: Sensitive data masked in logs
- ✅ **Rate Limiting**: 10 req/min per user
- ✅ **OpenAPI Validation**: Request/response schema validation
- ✅ **Error Handling**: No sensitive data in error messages
- ✅ **HTTPS Ready**: (Docker setup supports TLS)

**See SPEC.md Section 5 for details.**

---

## Common Commands

```bash
# Installation
npm install

# Development (with hot reload)
npm run dev

# Run all tests
npm test

# Run specific test file
npm test -- tests/unit/orders.service.test.ts

# Test with coverage
npm test -- --coverage

# Linting (optional)
npm run lint

# SAST security scan (optional)
npm run sast

# Docker operations
docker-compose up -d      # Start services
docker-compose down       # Stop services
docker-compose logs -f    # View logs
docker-compose ps         # Check status

# Build Docker image
docker build -t orders-api:latest .
docker run -e DB_HOST=postgres orders-api:latest
```

---

## Testing Strategy

### Unit Tests (src → tests/unit/)
- **What**: Service logic in isolation (no DB)
- **Tool**: Jest
- **Example**: `orders.service.test.ts`
- **Coverage Goal**: 80%+

### Integration Tests (E2E flows)
- **What**: HTTP endpoints with real DB
- **Tool**: Supertest + Jest
- **Example**: `orders.integration.test.ts`
- **Coverage Goal**: All paths (happy + error cases)

### Contract Tests (Spec compliance)
- **What**: Response validation against OpenAPI schema
- **Tool**: Pact + jest
- **Example**: `orders.pact.test.ts`
- **Coverage Goal**: All response codes + schemas

---

## Troubleshooting

### Container won't start
```bash
# Check logs
docker-compose logs app

# Common: PostgreSQL not healthy
# Solution: Wait 30s, retry docker-compose up
docker-compose down -v
docker-compose up -d
```

### npm install fails
```bash
# Clear cache
npm cache clean --force
rm -rf node_modules package-lock.json
npm install
```

### Tests fail with DB connection error
```bash
# Ensure Docker services healthy
docker-compose ps

# If postgres shows "unhealthy":
docker-compose down -v
docker-compose up -d
sleep 10
npm test
```

### JWT token invalid
```bash
# Generate test token (in code later)
const token = jwt.sign(
  { customerId: 'user-123', scopes: ['orders:read', 'orders:write'] },
  process.env.JWT_SECRET,
  { expiresIn: '24h' }
);
```

---

## Learning Path

1. **Understand Spec-By-Design** (15 min)
   → Read [/docs/fundamentals/concepts.md](/docs/fundamentals/concepts.md)

2. **Read Example Spec** (45 min)
   → Read [SPEC.md](./SPEC.md) completely

3. **Understand OpenAPI** (20 min)
   → Explore [spec/orders-openapi.yaml](./spec/orders-openapi.yaml)

4. **Learn Architecture Patterns** (30 min)
   → Read [/ks/services/node/README.md](/ks/services/node/README.md)

5. **Implement** (20-30 hours)
   → Follow [HOW_TO_USE_SPEC.md](./HOW_TO_USE_SPEC.md)

6. **Validate** (2 hours)
   → Run tests, manual testing, checklist

---

## Next Steps (Future Features - v2.0)

- 📅 Refund management
- 💳 Payment integration (Stripe)
- 📧 Email notifications
- 🔔 Webhooks (order.created events)
- 📱 Mobile-friendly responses
- 🔍 Advanced search/filtering
- 📊 Analytics API

**When ready**: Update SPEC.md Section 4.3, regenerate OpenAPI, implement.

---

## References

### Within This Repository
- [SPEC.md](./SPEC.md) — Detailed specification
- [HOW_TO_USE_SPEC.md](./HOW_TO_USE_SPEC.md) — Implementation guide
- [spec/orders-openapi.yaml](./spec/orders-openapi.yaml) — API contract
- [/ks/SPEC_TEMPLATE.md](/ks/SPEC_TEMPLATE.md) — General template
- [/ks/services/node/README.md](/ks/services/node/README.md) — Node.js architecture
- [/docs/fundamentals/workflow.md](/docs/fundamentals/workflow.md) — SDD workflow
- [/docs/security/sdd-security.md](/docs/security/sdd-security.md) — Security patterns

### External Links
- [OpenAPI 3.1 Spec](https://spec.openapis.org/oas/v3.1.0)
- [Express.js Documentation](https://expressjs.com/)
- [TypeScript Handbook](https://www.typescriptlang.org/docs/)
- [Jest Testing Framework](https://jestjs.io/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Docker Documentation](https://docs.docker.com/)

---

## Questions?

1. **"Where do I start?"** → SPEC.md Section 1-3
2. **"How do I implement?"** → HOW_TO_USE_SPEC.md Section 2-4
3. **"What are the API endpoints?"** → spec/orders-openapi.yaml
4. **"How do I test?"** → SPEC.md Section 6 or HOW_TO_USE_SPEC.md Section 5
5. **"Example Node.js setup?"** → /ks/services/node/README.md
6. **"Why these decisions?"** → SPEC.md Section 2-3

---

**Version**: 1.0.0  
**Last Updated**: 2026-02-25  
**Status**: ✅ Ready to implement

**Made with 💚 following Spec-By-Design principles** — Spec first, code second.

