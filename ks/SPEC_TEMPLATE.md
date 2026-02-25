# Template Mestre: Estruturando Especificações em SDD (Spec-Driven Development)

## Visão Geral

Este documento descreve a **estrutura lógica** de uma especificação de design-first, **independente do formato** (OpenAPI, AsyncAPI, GraphQL, gRPC, ou qualquer outro). 

Usar este template garante que sua spec:
- É **agnóstica de tecnologia** e formato
- Segue padrões de **Spec-Driven Development (SDD)**
- Pode ser usada como **"fonte única de verdade" (SSOT)** para múltiplas implementações
- Minimiza **alucinações de IA** ao usar como contexto

---

## 1. Seções Obrigatórias de Toda Spec

### 1.1 Metadados

Toda spec deve começar com metadados claros:

- **Título**: Nome do domínio/serviço (ex: "Orders API", "User Events Stream", "Payment GraphQL Schema")
- **Versão**: Seguir versionamento semântico (ex: `1.0.0`, `2.1.0`)
- **Data de Criação**: Quando foi criada
- **Última Atualização**: Quando foi última mudança
- **Descrição**: Uma frase + 2-3 parágrafos contextuais
- **Contato/Owner**: Time responsável, email de suporte
- **Status**: DRAFT, REVIEW, APPROVED, DEPRECATED

**Exemplo**:
```
Title: Orders Service API
Version: 1.0.0
Owner: Team Orders (orders@company.com)
Status: APPROVED
Last Update: 2026-02-25

Description:
API responsável por operações CRUD de pedidos. Mantém compatibilidade com 
v0.9 legado via adapters (Strangler Fig pattern). Fonte única de verdade para 
contrato entre clientes (mobile, web, parceiros) e backend Orders.
```

### 1.2 Operações (Endpoints, Eventos, Queries, RPCs)

Toda spec define **operações** que podem ser:
- **REST**: `GET /users/{id}`, `POST /orders`
- **Async/Eventos**: `messages.user.created`, `messages.order.shipped`
- **GraphQL**: `query GetUser(id)`, `mutation CreateOrder(...)`
- **gRPC**: `service Orders { rpc GetOrder() }`

**Cada operação deve incluir:**

| Campo | Descrição | Exemplo |
|-------|-----------|---------|
| **Identificador Único** | Path, topic, query name, RPC name | `/users/{id}`, `messages.order.created` |
| **Método/Verbo** | GET, POST, message publish, query, mutation, rpc | POST |
| **Descrição** | 1-2 frases claras do propósito | "Cria novo pedido no sistema" |
| **Parâmetros de Entrada** | Path, query, body, headers | customer_id, items[] |
| **Respostas Esperadas** | Múltiplos status/schemas | 201 com Order, 400 com Error |
| **Erros Possíveis** | Com HTTP status ou códigos de erro | 401 (unauthorized), 403 (forbidden) |
| **Exemplos Concretos** | Request/response ou payload | `{ "id": "uuid", "status": "pending" }` |
| **Requisitos de Segurança** | Auth, autherization, rate limits | "Requer JWT + escopo 'orders:write'" |
| **Pré-condições** | O que precisa ser verdade antes | "Pedido deve estar em status 'pending'" |

---

### 1.3 Esquemas de Dados (Tipos/Objetos)

Define estrutura de dados transmitidos:

- **Tipos primitivos**: string, integer, boolean, number, date-time, uuid, etc.
- **Objetos complexos**: Order, User, Event, GraphQL type, protobuf message
- **Enumerações**: status: `'pending' | 'confirmed' | 'shipped'`, etc.
- **Validações**: min/max, padrões regex, required fields, constraints
- **Exemplos de valores**: Para cada tipo, forneça exemplos realistas

**Importante**: Marque quais campos são **SENSITIVE** (dados pessoais, secrets, tokens):

```
user:
  properties:
    id: 
      type: string (identifier, NÃO sensível - ok logar)
    email: 
      type: string (SENSITIVE: PII sob LGPD - mascarar em logs)
    ssn: 
      type: string (SENSITIVE: PII crítico - hash only, nunca transmitir em texto)
    api_key: 
      type: string (SENSITIVE: secret - nunca logar, rotacionar)
```

---

### 1.4 Segurança (Security-By-Spec)

**Security-By-Spec** significa requisitos de segurança são **modelados NA SPEC**, não deduzidos do código:

- **Mecanismos de autenticação**: API Key, JWT, mTLS, OAuth2 flows
- **Autorização (RBAC/ABAC)**: Escopos, roles, permissões por operação
  - Ex: `GET /admin/users` → requer escopo `admin:read`
  - Ex: `DELETE /orders/{id}` → requer escopo `orders:write` OU ser admin
- **Rate limiting**: Requisições por minuto/hora/dia
  - Ex: "10 reqs/min por user, 100 reqs/min por IP"
- **Requisitos de compliance**: LGPD, GDPR, PCI-DSS, HIPAA, etc.
- **Tratamento de dados sensíveis**: 
  - Quais campos são PII?
  - Como transmiti-los (HTTPS, encryption)?
  - Como logar (mascarar)?
  - Retenção (quanto tempo guardar)?
- **Versionamento de segurança**: 
  - Se mudança de security (novo escopo, novo rate limit), versionar API (v1 → v2)
  - Não fazer silent patches de segurança

---

### 1.5 Versionamento

- **Estratégia de versão**: URL-based (`/v1/`, `/v2/`), header-based, query-based, semantic
- **Quando incrementar**:
  - MAJOR (v1 → v2): Breaking changes (campo removido, operação descontinuada)
  - MINOR (v1.0 → v1.1): Novo recurso sem quebrar clientes antigos
  - PATCH (v1.0.0 → v1.0.1): Bug fixes não observáveis
- **Política de deprecação**: Quanto tempo versão antiga fica viva? (ex: 12 meses)
- **Changelog**: O que mudou entre versões
- **Breaking changes explícitos**: Listar o que quebrou, como migrar

---

### 1.6 Exemplos de Uso (Fluxos)

- **Fluxos típicos**: Happy path (tudo vai bem) + edge cases (erro, timeout, etc.)
- **Rate limiting**: Quantas requisições permitidas em qual período?
- **Prazos de timeout**: Quanto tempo aguardar resposta? (ex: 30s)
- **Retry policies**: Quando repetir? Backoff exponencial?
- **Exemplo end-to-end**: "Para criar pedido e pagá-lo, faça: POST /orders → POST /payments → GET /orders/{id}"

---

## 2. Escolhendo o Formato Certo

| Caso de Uso | Formato Recomendado | Razão |
|-------------|-------------------|-------|
| **REST API** (HTTP, CRUD) | ✅ OpenAPI 3.1+ | Padrão emergente, tooling maduro, SDKs gerados |
| **Event-driven** (pub/sub, Kafka, RabbitMQ) | ✅ AsyncAPI 2.6+ | Descreve canais, payloads, protocols, delivery guarantees |
| **Query/Mutation graphs** | ✅ GraphQL Schema | Descreve graph, fields, types, resolvers |
| **RPC services** (baixa latência, typed) | ✅ gRPC/Protobuf 3 | Binary, strongly typed, high performance, streaming |
| **Múltiplos protocolos** | ✅ OpenAPI + AsyncAPI + GraphQL | Descrever cada protocolo separadamente |

**Nota importante**: Uma aplicação pode ter **MÚLTIPLAS SPECS em paralelo**:
- `orders-rest-openapi.yaml` (REST API)
- `orders-events-asyncapi.yaml` (eventos que emite)
- `orders-schema.graphql` (se também expõe GraphQL)

Cada uma é spec independente, seguindo este template.

---

## 3. Boas Práticas Universais (Todos os Formatos)

### 3.1 Naming Conventions (Escolha uma, siga sempre)

- **Operações**: verbo + substantivo
  - REST: `createOrder`, `deleteUser`, `listOrders`
  - Async: `order.created`, `payment.processed`
  - GraphQL: `createOrder`, `deleteUser`, `listOrders`
  - gRPC: `CreateOrder`, `DeleteUser`, `ListOrders`

- **Campos/Properties**: 
  - Escolha snake_case (`customer_id`) OU camelCase (`customerId`)
  - **Siga SEMPRE** a mesma convenção em toda spec

- **Status/Enums**: UPPERCASE ou PascalCase
  - `PENDING`, `CONFIRMED`, `SHIPPED` OU `OrderStatus.PENDING`
  - Siga SEMPRE a mesma convenção

- **Tipos**: PascalCase
  - `Order`, `User`, `ErrorResponse`

---

### 3.2 Versionamento Semântico

- **MAJOR**: Mudanças que quebram compatibilidade (v1.0.0 → v2.0.0)
  - Ex: Campo obrigatório foi removido
  - Ex: Status enum teve valor removido
  - Ex: Operação foi descontinuada

- **MINOR**: Novas features sem quebrar (v1.0.0 → v1.1.0)
  - Ex: Nova operação adicionada
  - Ex: Novo campo opcional em schema

- **PATCH**: Bug fixes (v1.0.0 → v1.0.1)
  - Ex: Descrição corrigida
  - Ex: Exemplo corrigido

---

### 3.3 Tratamento de Erros (Consistente)

Toda spec deve definir erros de forma **padronizada**:

- **Códigos de erro**: `INVALID_REQUEST`, `UNAUTHORIZED`, `RATE_LIMITED`, `NOT_FOUND`
- **HTTP Status** (REST): 4xx (erro do cliente), 5xx (erro do servidor)
- **Detalhes**: Inclua mensagem legível + timestamp para debug
- **Exemplo estrutura**:
  ```
  Error:
    code: "INVALID_ORDER_STATUS"  # Machine-readable
    message: "Order status must be 'pending' to confirm"  # Human-readable
    timestamp: "2026-02-25T10:30:00Z"  # Para logs
    details: [...]  # Detalhes adicionais se útil
  ```

---

### 3.4 Segurança (Todos os Formatos)

Checklist mínimo:

- [ ] **Autenticação definida**: API Key, JWT, mTLS, OAuth2?
- [ ] **Campos sensíveis marcados**: PII, secrets, tokens explicitamente anotados?
- [ ] **Rate limits especificados**: Por operação? Global?
- [ ] **Autorização documentada**: Escopos/roles por operação?
- [ ] **Compliance mencionado**: LGPD, GDPR, PCI-DSS se aplicável?
- [ ] **HTTPS/TLS assumed**: Transmission criptografada?

---

### 3.5 Documentação da Spec

- [ ] **Descrição clara** de cada operação (2-3 frases)
- [ ] **Exemplos concretos** (request/response, payload)
- [ ] **Pré-requisitos**: "Requer auth", "Requer escopo admin"
- [ ] **Edge cases documentados**: "Retorna 404 se pedido foi deletado"
- [ ] **Prazos mencionados**: "Timeout de 30s", "Rate limit: 10 reqs/min"

---

## 4. Fluxo de Criação de Spec em SDD

### Passo 1: Elicitar Requisitos

Converse com stakeholders:
- **O que precisa ser feito?** (operações)
- **Quem pode fazer?** (segurança, escopos)
- **Quais dados trocam?** (esquemas)
- **Qual performance é esperada?** (timeout, rate limit, latência)
- **Compliance necessária?** (LGPD, GDPR, etc.)

### Passo 2: Escolher Formato

Baseado na tabela da Seção 2 acima.

### Passo 3: Escrever Spec

Use este template como referência. Siga **seções 1.1-1.6**.

### Passo 4: Validação Automática

- **Linters**: Spectral (OpenAPI), Spectral (AsyncAPI), etc.
- **Schema validation**: Schemas estão well-formed?
- **Checklist de segurança**: Todos campos sensíveis marcados?

### Passo 5: Review Humano

- **Stakeholders** verificam: operações, segurança, dados
- **Aprovação** como Pull Request

### Passo 6: Geração de Artefatos

Uma vez spec aprovada, gere automaticamente:
- **SDKs de cliente** (tipados)
- **Mocks servers** para desenvolvimento paralelo
- **Documentação interativa** (ex: Swagger UI, GraphQL explorer)
- **Testes de contrato** (Pact, Dredd, Schemathesis)

### Passo 7: Implementação Paralela

Agora que spec é contrato:
- **Time de Backend**: Implementa lógica respeitando spec
- **Time de Frontend/Clientes**: Integra com mock server
- **Time de QA**: Escreve testes baseados em spec

---

## 5. Referências e Leitura Adicional

Por Formato:

- **OpenAPI 3.1**: https://spec.openapis.org/oas/v3.1.0
- **AsyncAPI 2.6**: https://www.asyncapi.com/docs/specifications/v2.6.0
- **GraphQL Spec**: https://spec.graphql.org/
- **gRPC Protocol Buffers**: https://developers.google.com/protocol-buffers

Por Conceito:

- **SDD Concepts**: [docs/fundamentals/concepts.md](/docs/fundamentals/concepts.md)
- **SDD Workflow**: [docs/fundamentals/workflow.md](/docs/fundamentals/workflow.md)
- **Security-By-Spec**: [docs/security/sdd-security.md](/docs/security/sdd-security.md)
- **Vibe Coding (O que EVITAR)**: [docs/coding-practices/15-vibe-coding-rules.md](/docs/coding-practices/15-vibe-coding-rules.md)

---

## Próximos Passos

1. **Familiarize-se com este template** — use como checklist ao criar novas specs
2. **Escolha seu formato** (OpenAPI, AsyncAPI, GraphQL, gRPC)
3. **Comece a escrever sua primeira spec** — veja exemplos em `/ks/specs/`
4. **Valide com linters** — antes de submeter PR
5. **Revise com stakeholders** — segurança, operações, dados

---

**Versão**: 1.0  
**Última Atualização**: 2026-02-25  
**Owner**: SDD Documentation Team
