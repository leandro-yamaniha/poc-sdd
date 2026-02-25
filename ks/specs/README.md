# Example Specs by Format

**Purpose**: Reference implementations showing how to write specs in different API formats.

Each example demonstrates:
- ✅ How to apply SPEC_TEMPLATE.md to specific format
- ✅ Real-world scenario (same domain: Orders Service)
- ✅ Mandatory fields per format
- ✅ When to choose this format (trade-offs)

---

## Available Examples

### 1. REST (Synchronous HTTP) — `01-rest-orders-api.yaml`

**Format**: OpenAPI 3.1  
**Use when**: Traditional client-server, request-response, CRUD operations

**Characteristics**:
- Stateless, request-response
- Resource-oriented (HTTP verbs: GET, POST, PUT, DELETE)
- Standard for web/mobile APIs
- ~95% of APIs today

**Example includes**:
- Orders CRUD endpoints
- JSON request/response
- Error handling (400, 401, 404, 500)
- JWT authentication

---

### 2. Async (Event-Driven) — `02-async-order-events.yaml`

**Format**: AsyncAPI 2.6  
**Use when**: Asynchronous messaging, event processing, pub/sub, message queues

**Characteristics**:
- Decoupled producers/consumers
- Event-driven architecture
- Kafka, RabbitMQ, NATS, etc.
- Eventual consistency

**Example includes**:
- Order lifecycle events (created, confirmed, shipped, delivered)
- Kafka topic channels
- Event payload schemas
- Consumer expectations (who listens?)

---

### 3. GraphQL (Query Language) — `03-graphql-product-catalog.graphql`

**Format**: GraphQL SDL (Schema Definition Language)  
**Use when**: Complex queries, flexible data fetching, single endpoint, mobile-optimized

**Characteristics**:
- Client-defined queries (ask for what you need)
- Strongly typed schema
- Single endpoint (POST /graphql)
- Reduces over/under-fetching

**Example includes**:
- Product catalog queries
- Nested relationships (Product → Reviews → Author)
- Mutations (create order)
- Subscriptions (real-time updates)

---

### 4. gRPC (RPC Framework) — `04-grpc-payment-service.proto`

**Format**: Protocol Buffers 3 (protobuf)  
**Use when**: Microservices communication, high performance, internal APIs, mobile optimization

**Characteristics**:
- Binary protocol (fast, compact)
- HTTP/2 multiplexing
- Language-agnostic code generation
- gRPC-web for browser clients

**Example includes**:
- Payment processing RPC
- Proto message definitions
- Service methods (ProcessPayment, CheckStatus)
- Streaming (if needed)

---

## How to Use These Examples

### 1. Learning (30 min each)
- Read SPEC_TEMPLATE.md Sections 1-3 (applies all formats)
- Read ONE format example below
- Note: "How does this map to SPEC_TEMPLATE mandatory sections?"

### 2. Creating Your Own Spec
1. Decide format (REST/Async/GraphQL/gRPC)
2. Copy relevant example
3. Replace: domain (orders → YOUR_DOMAIN), fields
4. Validate: format-specific validator

### 3. Understanding Trade-offs
| Aspect | REST | Async | GraphQL | gRPC |
|--------|------|-------|---------|------|
| **Latency** | ~100ms | Variable | ~50-100ms | ~10-20ms |
| **Learning Curve** | Easy | Medium | Medium | Hard |
| **Debugging** | Easy (curl) | Hard | Medium (Apollo DevTools) | Hard (protobuf) |
| **Caching** | HTTP cache | N/A | Manual | gRPC cache policies |
| **Browser Support** | ✅ Native | ❌ Need bridge | ✅ graphql-ws | ⚠️ gRPC-web |
| **Bandwidth** | Medium | Low (events only) | Low (exact fields) | Lowest (binary) |
| **Use Case** | Web/Mobile | Events/Async Jobs | Complex queries | Microservices |

---

## Format Comparison Quick Reference

### When to Choose REST
```
IF    synchronous request-response
AND   HTTP status codes matter
AND   caching (ETags, Cache-Control) useful
THEN  ✅ REST is best choice

Example: Web APIs, public APIs, CRUD services
```

### When to Choose Async
```
IF    decoupled producer/consumer
AND   eventual consistency acceptable
AND   scale requires event distribution
THEN  ✅ AsyncAPI is best choice

Example: Order processing, notifications, data pipelines
```

### When to Choose GraphQL
```
IF    clients need flexible queries
AND   mobile bandwidth critical
AND   want single endpoint
AND   team comfortable with new mental model
THEN  ✅ GraphQL is best choice

Example: Mobile APIs, complex queries, rapid feature changes
```

### When to Choose gRPC
```
IF    microservices internal communication
AND   performance critical
AND   modern infrastructure (HTTP/2-ready)
AND   can standardize on gRPC tooling
THEN  ✅ gRPC is best choice

Example: Service-to-service, high-throughput systems
```

---

## Next Steps

1. **Read the examples**: Start with format closest to your use case
2. **Apply to your domain**: Copy template, customize fields
3. **Validate**: Run format validator (OpenAPI CLI, GraphQL schema linter, protoc)
4. **Document**: Create SPEC.md following SPEC_TEMPLATE.md
5. **Implement**: Use IDE + generator tools

---

**Version**: 1.0.0  
**Last Updated**: 2026-02-25  
**Related**: [ks/SPEC_TEMPLATE.md](../SPEC_TEMPLATE.md)
