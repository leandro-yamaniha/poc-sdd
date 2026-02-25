# Dredd Contract Testing Examples

Dredd é uma ferramenta de **contract testing** que valida se sua API HTTP implementa corretamente a spec OpenAPI/AsyncAPI.

## 📖 Conceito

```mermaid
graph LR
    A[OpenAPI Spec] --> B[Dredd]
    C[Running API] --> B
    B --> D{Spec matches<br/>Implementation?}
    D -->|Yes| E[✅ Tests Pass]
    D -->|No| F[❌ Tests Fail]
```

**Dredd**:
1. Lê spec OpenAPI
2. Extrai requests/responses examples
3. Faz requests reais contra API
4. Compara responses com schema da spec

---

## 🚀 Quick Start

### Instalação

```bash
npm install -g dredd
# ou local
npm install --save-dev dredd
```

### Uso Básico

```bash
# Validar API local contra spec
dredd specs/api.yaml http://localhost:3000

# Com configuração personalizada
dredd dredd.yml
```

---

## 📋 Arquivo de Configuração: `dredd.yml`

```yaml
# dredd.yml
dry-run: false
hookfiles: ./dredd-hooks.ts
language: nodejs
sandbox: false
server: npm start
server-wait: 5
init: false
names: false
only: []
reporter: [markdown]
output: [./dredd-report.md]
header: []
sorted: false
user: null
inline-errors: true
details: true
method: []
loglevel:  warning
path: []
hooks-worker-timeout: 5000
hooks-worker-connect-timeout: 1500
hooks-worker-connect-retry: 500
hooks-worker-after-connect-wait: 100
hooks-worker-term-timeout: 5000
hooks-worker-term-retry: 500
hooks-worker-handler-host: 127.0.0.1
hooks-worker-handler-port: 61321
config: ./dredd.yml
blueprint: specs/orders-api.yaml
endpoint: http://localhost:3000
```

---

## 🎣 Hooks (dredd-hooks.ts)

Hooks permitem customizar requests, adicionar autenticação, setup/teardown, etc.

### Exemplo Completo

```typescript
// dredd-hooks.ts
import hooks from 'hooks';
import { v4 as uuidv4 } from 'uuid';

// In-memory database mock
let orders: any[] = [];
let authToken: string = '';

// ============================================================================
// BEFORE ALL
// ============================================================================
hooks.beforeAll((transactions, done) => {
  console.log('🔧 Setting up test environment...');
  
  // Reset state
  orders = [];
  
  // Generate auth token (simulated)
  authToken = 'Bearer test-token-' + uuidv4();
  
  done();
});

// ============================================================================
// BEFORE EACH
// ============================================================================
hooks.beforeEach((transaction, done) => {
  // Add authentication header to all requests
  transaction.request.headers['Authorization'] = authToken;
  
  // Log request
  console.log(`📤 ${transaction.request.method} ${transaction.request.uri}`);
  
  done();
});

// ============================================================================
// BEFORE SPECIFIC TRANSACTION
// ============================================================================
hooks.before('Orders > Create Order', (transaction, done) => {
  // Customize request body
  const requestBody = JSON.parse(transaction.request.body);
  requestBody.customerId = 'test-customer-123';
  transaction.request.body = JSON.stringify(requestBody);
  
  done();
});

// ============================================================================
// AFTER SPECIFIC TRANSACTION
// ============================================================================
hooks.after('Orders > Create Order', (transaction, done) => {
  // Store created order ID for later use
  if (transaction.real.statusCode === 201) {
    const responseBody = JSON.parse(transaction.real.body);
    orders.push(responseBody);
    console.log(`✅ Order created: ${responseBody.id}`);
  }
  
  done();
});

// ============================================================================
// BEFORE VALIDATION
// ============================================================================
hooks.beforeValidation('Orders > Get Order', (transaction, done) => {
  // Replace path parameter with actual order ID
  if (orders.length > 0) {
    const orderId = orders[0].id;
    transaction.request.uri = transaction.request.uri.replace('{id}', orderId);
    transaction.fullPath = transaction.fullPath.replace('{id}', orderId);
  }
  
  done();
});

// ============================================================================
// SKIP TRANSACTIONS
// ============================================================================
hooks.before('Orders > Delete Order', (transaction, done) => {
  // Skip delete test if dependency not met
  if (orders.length === 0) {
    console.log('⏭️  Skipping delete test: no orders created');
    transaction.skip = true;
  }
  
  done();
});

// ============================================================================
// MODIFY EXPECTED RESPONSE
// ============================================================================
hooks.beforeValidation('Orders > List Orders', (transaction, done) => {
  // Modify expected response to match actual data
  const realBody = JSON.parse(transaction.real.body);
  
  // If response is dynamic, update expected schema
  if (realBody.items && realBody.items.length > 0) {
    transaction.expected.body = JSON.stringify({
      items: realBody.items,
      total: realBody.total,
    });
  }
  
  done();
});

// ============================================================================
// AFTER ALL
// ============================================================================
hooks.afterAll((transactions, done) => {
  console.log('🧹 Cleaning up test environment...');
  
  // Cleanup
  orders = [];
  
  console.log('✅ Test run complete!');
  
  done();
});
```

---

## 📝 Exemplo de Spec OpenAPI para Dredd

```yaml
# specs/orders-api.yaml
openapi: 3.1.0
info:
  title: Orders API
  version: 1.0.0

servers:
  - url: http://localhost:3000
    description: Local development

paths:
  /orders:
    post:
      summary: Create Order
      operationId: createOrder
      tags:
        - Orders
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/CreateOrderRequest'
            example:
              customerId: "cust-123"
              items:
                - productId: "prod-456"
                  quantity: 2
                  price: 29.99
      responses:
        '201':
          description: Order created successfully
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Order'
              example:
                id: "ord-789"
                customerId: "cust-123"
                items:
                  - productId: "prod-456"
                    quantity: 2
                    price: 29.99
                total: 59.98
                status: "pending"
                createdAt: "2026-02-25T10:00:00Z"
    
    get:
      summary: List Orders
      operationId: listOrders
      tags:
        - Orders
      parameters:
        - name: status
          in: query
          schema:
            type: string
            enum: [pending, confirmed, shipped, delivered]
      responses:
        '200':
          description: List of orders
          content:
            application/json:
              schema:
                type: object
                properties:
                  items:
                    type: array
                    items:
                      $ref: '#/components/schemas/Order'
                  total:
                    type: integer
              example:
                items: []
                total: 0

  /orders/{id}:
    get:
      summary: Get Order
      operationId: getOrder
      tags:
        - Orders
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: string
      responses:
        '200':
          description: Order details
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Order'
        '404':
          description: Order not found

components:
  schemas:
    CreateOrderRequest:
      type: object
      required:
        - customerId
        - items
      properties:
        customerId:
          type: string
        items:
          type: array
          items:
            type: object
            required:
              - productId
              - quantity
              - price
            properties:
              productId:
                type: string
              quantity:
                type: integer
                minimum: 1
              price:
                type: number
                minimum: 0
    
    Order:
      type: object
      required:
        - id
        - customerId
        - items
        - total
        - status
        - createdAt
      properties:
        id:
          type: string
        customerId:
          type: string
        items:
          type: array
          items:
            type: object
            properties:
              productId:
                type: string
              quantity:
                type: integer
              price:
                type: number
        total:
          type: number
        status:
          type: string
          enum: [pending, confirmed, shipped, delivered]
        createdAt:
          type: string
          format: date-time
```

---

## 🎯 Cenários Avançados

### 1. Autenticação JWT

```typescript
// dredd-hooks.ts
import hooks from 'hooks';
import jwt from 'jsonwebtoken';

const SECRET = 'test-secret-key';

hooks.beforeAll((transactions, done) => {
  // Generate JWT token
  const token = jwt.sign(
    { userId: 'test-user-123', role: 'admin' },
    SECRET,
    { expiresIn: '1h' }
  );
  
  // Store for later use
  (global as any).authToken = `Bearer ${token}`;
  
  done();
});

hooks.beforeEach((transaction, done) => {
  transaction.request.headers['Authorization'] = (global as any).authToken;
  done();
});
```

### 2. Database Seeding

```typescript
// dredd-hooks.ts
import hooks from 'hooks';
import { seedDatabase, cleanDatabase } from './test-helpers/db';

hooks.beforeAll(async (transactions, done) => {
  await cleanDatabase();
  await seedDatabase({
    customers: [{ id: 'cust-123', name: 'John Doe' }],
    products: [{ id: 'prod-456', name: 'Widget', price: 29.99 }],
  });
  
  done();
});

hooks.afterAll(async (transactions, done) => {
  await cleanDatabase();
  done();
});
```

### 3. Dynamic Path Parameters

```typescript
// dredd-hooks.ts
import hooks from 'hooks';

let createdResourceId: string;

hooks.after('Resources > Create Resource', (transaction, done) => {
  const response = JSON.parse(transaction.real.body);
  createdResourceId = response.id;
  done();
});

hooks.before('Resources > Get Resource', (transaction, done) => {
  // Replace placeholder with actual ID
  transaction.request.uri = transaction.request.uri.replace(
    '{id}',
    createdResourceId
  );
  transaction.fullPath = transaction.fullPath.replace(
    '{id}',
    createdResourceId
  );
  done();
});
```

---

## 📊 Reporting

### Markdown Report

```yaml
# dredd.yml
reporter: [markdown]
output: [./dredd-report.md]
```

### HTML Report

```bash
npm install --save-dev dredd-html-reporter

# Add to dredd.yml
reporter: [html]
output: [./dredd-report.html]
```

### CI Integration

```yaml
# .github/workflows/contract-tests.yml
- name: Run Dredd Contract Tests
  run: |
    npm install -g dredd
    npm start &
    sleep 5
    dredd specs/api.yaml http://localhost:3000 --reporter markdown --output dredd-report.md
  
- name: Upload Report
  uses: actions/upload-artifact@v3
  with:
    name: dredd-report
    path: dredd-report.md
```

---

## 🐛 Troubleshooting

### ❌ "Connection refused"

**Solução**: Certifique-se que API está rodando antes do Dredd:

```yaml
# dredd.yml
server: npm start
server-wait: 10  # Aguarda 10 segundos
```

### ❌ "Body does not match schema"

**Solução**: Verifique que response retorna exatamente o schema definido:

```typescript
hooks.beforeValidation('...', (transaction, done) => {
  console.log('Expected:', transaction.expected.body);
  console.log('Actual:', transaction.real.body);
  done();
});
```

### ❌ "Authentication required"

**Solução**: Adicione headers em hooks:

```typescript
hooks.beforeEach((transaction, done) => {
  transaction.request.headers['Authorization'] = 'Bearer ...';
  done();
});
```

---

## 📚 Recursos

- [Dredd Documentation](https://dredd.org/en/latest/)
- [Hooks API Reference](https://dredd.org/en/latest/hooks/)
- [CI/CD Integration Guide](../../ci/README.md)
