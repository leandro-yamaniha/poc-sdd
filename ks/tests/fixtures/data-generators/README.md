# Test Data Generators from OpenAPI Schemas

Ferramentas e exemplos para **gerar dados de teste automaticamente** a partir de specs OpenAPI.

## 🎯 Por Que Gerar de Schemas?

### Vantagens

✅ **Sempre válido**: Dados gerados respeitam constraints (min/max, required, patterns)  
✅ **Reduz manutenção**: Schemas mudam → dados atualizam automaticamente  
✅ **Cobertura completa**: Gera edge cases que você esqueceria  
✅ **Consistência**: Mesma spec para produção e testes

### Princípio SDD

```
❌ Hardcoded test data:
   const testOrder = { id: 1, name: "Test Order", ... }
   // Desatualiza quando spec muda

✅ Generated from schema:
   const testOrder = generateFromSchema(orderSchema)
   // Sempre sincronizado com spec
```

---

## 🛠️ Ferramentas

| Ferramenta | Linguagem | Características |
|------------|-----------|-----------------|
| **openapi-sampler** | Node.js | Gera examples a partir de schemas |
| **json-schema-faker** | Node.js | Gera dados aleatórios válidos |
| **openapi-schema-faker** | Node.js | Wrapper para OpenAPI específico |
| **jsf** | Python | JSON Schema Faker para Python |
| **hypothesis** | Python | Property-based testing |
| **@faker-js/faker** | Node.js | Dados fake realistas |

---

## 📦 Node.js / TypeScript

### Instalação

```bash
npm install --save-dev json-schema-faker@faker-js/faker ajv
npm install --save-dev openapi-sampler
```

### Exemplo Básico

```typescript
// tests/helpers/data-generator.ts
import jsf from 'json-schema-faker';
import { faker } from '@faker-js/faker';
import { readFileSync } from 'fs';
import { load } from 'js-yaml';

// Configure JSON Schema Faker
jsf.extend('faker', () => faker);

// Load OpenAPI spec
const openapiSpec: any = load(
  readFileSync('specs/orders-api.yaml', 'utf8')
);

/**
 * Generate test data from OpenAPI schema
 */
export function generateFromSchema<T = any>(schemaName: string): T {
  const schema = openapiSpec.components.schemas[schemaName];
  
  if (!schema) {
    throw new Error(`Schema '${schemaName}' not found in OpenAPI spec`);
  }
  
  return jsf.generate(schema) as T;
}

/**
 * Generate multiple instances
 */
export function generateBatch<T = any>(
  schemaName: string,
  count: number
): T[] {
  return Array.from({ length: count }, () => generateFromSchema<T>(schemaName));
}

/**
 * Generate with partial overrides
 */
export function generateWithOverrides<T = any>(
  schemaName: string,
  overrides: Partial<T>
): T {
  const generated = generateFromSchema<T>(schemaName);
  return { ...generated, ...overrides };
}
```

### Uso em Testes

```typescript
// tests/unit/order.service.test.ts
import { generateFromSchema, generateBatch, generateWithOverrides } from './helpers/data-generator';
import { Order, CreateOrderRequest } from '../src/models/order.model';

describe('OrderService', () => {
  it('should create order from generated data', async () => {
    // Generate valid request according to OpenAPI schema
    const request = generateFromSchema<CreateOrderRequest>('CreateOrderRequest');
    
    // Request is automatically valid per schema constraints
    const order = await orderService.createOrder(request);
    
    expect(order).toBeDefined();
    expect(order.customerId).toBe(request.customerId);
  });

  it('should handle multiple orders', async () => {
    // Generate 10 valid orders
    const orders = generateBatch<Order>('Order', 10);
    
    expect(orders).toHaveLength(10);
    orders.forEach(order => {
      expect(order.id).toBeDefined();
      expect(order.total).toBeGreaterThanOrEqual(0);
    });
  });

  it('should process order with specific customer', async () => {
    // Generate order with custom customerId
    const order = generateWithOverrides<Order>('Order', {
      customerId: 'cust-fixed-123',
      status: 'pending',
    });
    
    expect(order.customerId).toBe('cust-fixed-123');
    expect(order.status).toBe('pending');
    // Other fields generated automatically
  });
});
```

---

## 📦 Advanced: Custom Generators

```typescript
// tests/helpers/advanced-generator.ts
import jsf from 'json-schema-faker';
import { faker } from '@faker-js/faker';

// Custom formats
jsf.format('order-id', () => {
  return `ord-${faker.string.uuid()}`;
});

jsf.format('customer-id', () => {
  return `cust-${faker.number.int({ min: 1000, max: 9999 })}`;
});

jsf.format('product-sku', () => {
  return `SKU-${faker.string.alphanumeric(8).toUpperCase()}`;
});

// Custom schema extensions
jsf.extend('custom', () => ({
  orderNumber: () => `ORD-${Date.now()}-${faker.string.alphanumeric(4)}`,
  money: (min: number = 0, max: number = 1000) => 
    parseFloat(faker.commerce.price({ min, max })),
}));

// Generate with custom formats
export function generateOrder() {
  return jsf.generate({
    type: 'object',
    properties: {
      id: { type: 'string', format: 'order-id' },
      orderNumber: { $ref: '#/definitions/custom/orderNumber' },
      customerId: { type: 'string', format: 'customer-id' },
      total: { $ref: '#/definitions/custom/money' },
      items: {
        type: 'array',
        minItems: 1,
        maxItems: 5,
        items: {
          type: 'object',
          properties: {
            sku: { type: 'string', format: 'product-sku' },
            quantity: { type: 'integer', minimum: 1, maximum: 10 },
            price: { type: 'number', minimum: 0.01, maximum: 999.99 },
          },
          required: ['sku', 'quantity', 'price'],
        },
      },
      status: {
        type: 'string',
        enum: ['pending', 'confirmed', 'shipped', 'delivered'],
      },
      createdAt: { type: 'string', format: 'date-time' },
    },
    required: ['id', 'customerId', 'items', 'total', 'status', 'createdAt'],
  });
}
```

---

## 🐍 Python

### Instalação

```bash
pip install hypothesis jsf pydantic
```

### Exemplo Básico

```python
# tests/helpers/data_generator.py
import yaml
from typing import Any, Type, TypeVar
from jsf import JSF
from pydantic import BaseModel

T = TypeVar('T', bound=BaseModel)

class DataGenerator:
    """Generate test data from OpenAPI schemas"""
    
    def __init__(self, spec_path: str = 'specs/api.yaml'):
        with open(spec_path, 'r') as f:
            self.spec = yaml.safe_load(f)
        
        self.schemas = self.spec.get('components', {}).get('schemas', {})
    
    def generate(self, schema_name: str) -> dict[str, Any]:
        """Generate data from schema name"""
        schema = self.schemas.get(schema_name)
        
        if not schema:
            raise ValueError(f"Schema '{schema_name}' not found")
        
        faker = JSF(schema)
        return faker.generate()
    
    def generate_model(self, schema_name: str, model_class: Type[T]) -> T:
        """Generate and validate with Pydantic model"""
        data = self.generate(schema_name)
        return model_class(**data)
    
    def generate_batch(self, schema_name: str, count: int) -> list[dict]:
        """Generate multiple instances"""
        return [self.generate(schema_name) for _ in range(count)]

# Initialize generator
generator = DataGenerator('specs/orders-api.yaml')
```

### Uso em Testes

```python
# tests/unit/test_order_service.py
import pytest
from tests.helpers.data_generator import generator
from app.schemas import CreateOrderRequest, Order
from app.services.order_service import OrderService

class TestOrderService:
    def test_create_order_with_generated_data(self, order_service: OrderService):
        # Generate valid request from OpenAPI schema
        request_data = generator.generate('CreateOrderRequest')
        request = CreateOrderRequest(**request_data)
        
        # Create order
        order = order_service.create_order(request)
        
        assert order.id is not None
        assert order.customer_id == request.customer_id
        assert len(order.items) == len(request.items)
    
    def test_create_multiple_orders(self, order_service: OrderService):
        # Generate 10 valid orders
        orders_data = generator.generate_batch('CreateOrderRequest', 10)
        
        for order_data in orders_data:
            request = CreateOrderRequest(**order_data)
            order = order_service.create_order(request)
            assert order.id is not None
    
    def test_order_with_overrides(self, order_service: OrderService):
        # Generate and customize
        order_data = generator.generate('CreateOrderRequest')
        order_data['customer_id'] = 'cust-fixed-123'
        
        request = CreateOrderRequest(**order_data)
        order = order_service.create_order(request)
        
        assert order.customer_id == 'cust-fixed-123'
```

---

## 🎨 Property-Based Testing (Hypothesis)

```python
# tests/property/test_order_properties.py
import hypothesis.strategies as st
from hypothesis import given, settings
from app.services.order_service import OrderService
from app.schemas import OrderItem

# Define strategies based on OpenAPI constraints
order_item_strategy = st.builds(
    OrderItem,
    product_id=st.text(min_size=1, max_size=50),
    quantity=st.integers(min_value=1, max_value=100),
    price=st.floats(min_value=0.01, max_value=9999.99),
)

@given(items=st.lists(order_item_strategy, min_size=1, max_size=10))
@settings(max_examples=100)
def test_calculate_total_is_always_positive(items):
    """Property: Total is always sum of (price * quantity)"""
    service = OrderService()
    
    total = service.calculate_total(items)
    expected = sum(item.price * item.quantity for item in items)
    
    assert abs(total - expected) < 0.01  # Floating point tolerance

@given(items=st.lists(order_item_strategy, min_size=1, max_size=10))
def test_total_is_monotonic(items):
    """Property: Adding items never decreases total"""
    service = OrderService()
    
    total_before = service.calculate_total(items[:-1]) if len(items) > 1 else 0
    total_after = service.calculate_total(items)
    
    assert total_after >= total_before
```

---

## 🔧 Mock Server with Generated Data

```typescript
// tests/helpers/mock-server.ts
import { setupServer } from 'msw/node';
import { rest } from 'msw';
import { generateFromSchema } from './data-generator';

// Create mock server
export const mockServer = setupServer(
  // GET /orders - Return generated orders
  rest.get('http://localhost:3000/orders', (req, res, ctx) => {
    const orders = Array.from({ length: 5 }, () => 
      generateFromSchema('Order')
    );
    
    return res(
      ctx.status(200),
      ctx.json({ items: orders, total: orders.length })
    );
  }),
  
  // POST /orders - Return generated order
  rest.post('http://localhost:3000/orders', async (req, res, ctx) => {
    const requestBody = await req.json();
    const order = generateFromSchema('Order');
    
    return res(
      ctx.status(201),
      ctx.json({
        ...order,
        customerId: requestBody.customerId,
        items: requestBody.items,
      })
    );
  })
);

// Setup/teardown
beforeAll(() => mockServer.listen());
afterEach(() => mockServer.resetHandlers());
afterAll(() => mockServer.close());
```

---

## 📊 Exemplo Completo: Integration Test with Generated Data

```typescript
// tests/integration/order.api.test.ts
import request from 'supertest';
import { app } from '../../src/app';
import { generateFromSchema, generateBatch } from '../helpers/data-generator';
import { CreateOrderRequest } from '../../src/models/order.model';

describe('Orders API Integration Tests', () => {
  describe('POST /orders', () => {
    it('should accept any valid request per OpenAPI schema', async () => {
      // Generate 20 different valid requests
      const requests = generateBatch<CreateOrderRequest>('CreateOrderRequest', 20);
      
      for (const requestBody of requests) {
        const response = await request(app)
          .post('/orders')
          .send(requestBody)
          .expect(201);
        
        expect(response.body).toMatchObject({
          customerId: requestBody.customerId,
          items: expect.arrayContaining(
            requestBody.items.map(item =>
              expect.objectContaining({
                productId: item.productId,
                quantity: item.quantity,
              })
            )
          ),
        });
      }
    });
  });
});
```

---

## 🎯 Best Practices

### ✅ DO

- ✅ Generate from OpenAPI schemas, not handcrafted
- ✅ Use factories for complex object graphs
- ✅ Combine generation with manual overrides for specific test cases
- ✅ Version control your spec, not test data
- ✅ Use property-based testing for business logic invariants

### ❌ DON'T

- ❌ Hardcode test data that duplicates schema constraints
- ❌ Ignore schema changes (keep generator in sync)
- ❌ Generate in production code (only tests!)
- ❌ Over-customize - let schema drive data shape

---

## 📚 Recursos

- [JSON Schema Faker](https://github.com/json-schema-faker/json-schema-faker)
- [OpenAPI Sampler](https://github.com/Redocly/openapi-sampler)
- [Hypothesis (Python)](https://hypothesis.readthedocs.io/)
- [Faker.js](https://fakerjs.dev/)
- [MSW (Mock Service Worker)](https://mswjs.io/)
