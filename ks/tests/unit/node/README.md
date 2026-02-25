# Node.js/TypeScript Unit Testing Examples

Exemplos de **unit tests** para serviços Node.js/TypeScript seguindo princípios SDD.

## 🎯 Princípios

- ✅ Testa unidades isoladas (funções, classes)
- ✅ Usa mocks para dependências
- ✅ Valida contra schemas OpenAPI quando aplicável
- ✅ Rápido (< 100ms por teste)

---

## 🚀 Setup

### Instalação

```bash
npm install --save-dev jest @types/jest ts-jest
npm install --save-dev @faker-js/faker
npm install --save-dev ajv ajv-formats  # JSON Schema validation
```

### Configuração Jest

```typescript
// jest.config.ts
import type { Config } from 'jest';

const config: Config = {
  preset: 'ts-jest',
  testEnvironment: 'node',
  roots: ['<rootDir>/src', '<rootDir>/tests'],
  testMatch: ['**/__tests__/**/*.ts', '**/*.test.ts', '**/*.spec.ts'],
  collectCoverageFrom: [
    'src/**/*.ts',
    '!src/**/*.d.ts',
    '!src/**/__tests__/**',
  ],
  coverageThreshold: {
    global: {
      branches: 70,
      functions: 70,
      lines: 70,
      statements: 70,
    },
  },
};

export default config;
```

---

## 📝 Exemplo 1: Service Layer

```typescript
// src/services/order.service.ts
import { Order, OrderItem } from '../models/order.model';
import { OrderRepository } from '../repositories/order.repository';
import { ValidationError } from '../errors';

export class OrderService {
  constructor(private orderRepository: OrderRepository) {}

  async createOrder(customerId: string, items: OrderItem[]): Promise<Order> {
    // Validate items
    if (!items || items.length === 0) {
      throw new ValidationError('Order must have at least one item');
    }

    // Calculate total
    const total = this.calculateTotal(items);

    // Create order
    const order: Order = {
      id: this.generateOrderId(),
      customerId,
      items,
      total,
      status: 'pending',
      createdAt: new Date(),
    };

    // Save to repository
    return await this.orderRepository.save(order);
  }

  calculateTotal(items: OrderItem[]): number {
    return items.reduce((sum, item) => sum + item.price * item.quantity, 0);
  }

  private generateOrderId(): string {
    return `ord-${Date.now()}-${Math.random().toString(36).substr(2, 9)}`;
  }
}
```

```typescript
// tests/unit/services/order.service.test.ts
import { OrderService } from '../../../src/services/order.service';
import { OrderRepository } from '../../../src/repositories/order.repository';
import { ValidationError } from '../../../src/errors';
import { OrderItem } from '../../../src/models/order.model';

// Mock repository
const mockOrderRepository: jest.Mocked<OrderRepository> = {
  save: jest.fn(),
  findById: jest.fn(),
  findAll: jest.fn(),
  delete: jest.fn(),
};

describe('OrderService', () => {
  let orderService: OrderService;

  beforeEach(() => {
    orderService = new OrderService(mockOrderRepository);
    jest.clearAllMocks();
  });

  describe('createOrder', () => {
    const mockItems: OrderItem[] = [
      { productId: 'prod-1', quantity: 2, price: 10.0 },
      { productId: 'prod-2', quantity: 1, price: 15.0 },
    ];

    it('should create order with correct total', async () => {
      // Arrange
      const customerId = 'cust-123';
      mockOrderRepository.save.mockResolvedValue({
        id: 'ord-123',
        customerId,
        items: mockItems,
        total: 35.0,
        status: 'pending',
        createdAt: new Date(),
      });

      // Act
      const result = await orderService.createOrder(customerId, mockItems);

      // Assert
      expect(result.total).toBe(35.0); // 2*10 + 1*15
      expect(result.status).toBe('pending');
      expect(mockOrderRepository.save).toHaveBeenCalledTimes(1);
    });

    it('should throw ValidationError when items array is empty', async () => {
      // Arrange
      const customerId = 'cust-123';
      const emptyItems: OrderItem[] = [];

      // Act & Assert
      await expect(
        orderService.createOrder(customerId, emptyItems)
      ).rejects.toThrow(ValidationError);
      await expect(
        orderService.createOrder(customerId, emptyItems)
      ).rejects.toThrow('Order must have at least one item');
    });

    it('should call repository with correct order data', async () => {
      // Arrange
      const customerId = 'cust-456';

      // Act
      await orderService.createOrder(customerId, mockItems);

      // Assert
      expect(mockOrderRepository.save).toHaveBeenCalledWith(
        expect.objectContaining({
          customerId: 'cust-456',
          items: mockItems,
          total: 35.0,
          status: 'pending',
        })
      );
    });
  });

  describe('calculateTotal', () => {
    it('should calculate total correctly for multiple items', () => {
      const items: OrderItem[] = [
        { productId: 'prod-1', quantity: 3, price: 5.5 },
        { productId: 'prod-2', quantity: 2, price: 10.25 },
      ];

      const total = orderService.calculateTotal(items);

      expect(total).toBe(37.0); // 3*5.5 + 2*10.25
    });

    it('should return 0 for empty items array', () => {
      const total = orderService.calculateTotal([]);
      expect(total).toBe(0);
    });

    it('should handle decimal prices correctly', () => {
      const items: OrderItem[] = [
        { productId: 'prod-1', quantity: 1, price: 19.99 },
      ];

      const total = orderService.calculateTotal(items);

      expect(total).toBeCloseTo(19.99, 2);
    });
  });
});
```

---

## 📝 Exemplo 2: Schema Validation

```typescript
// tests/unit/validators/order.validator.test.ts
import Ajv from 'ajv';
import addFormats from 'ajv-formats';
import { readFileSync } from 'fs';
import { load } from 'js-yaml';

// Load OpenAPI schema
const openapiSpec = load(
  readFileSync('specs/orders-api.yaml', 'utf8')
) as any;

const orderSchema = openapiSpec.components.schemas.Order;
const createOrderSchema = openapiSpec.components.schemas.CreateOrderRequest;

const ajv = new Ajv({ allErrors: true });
addFormats(ajv);

describe('Order Schema Validation', () => {
  describe('CreateOrderRequest schema', () => {
    const validate = ajv.compile(createOrderSchema);

    it('should validate correct order request', () => {
      const validRequest = {
        customerId: 'cust-123',
        items: [
          {
            productId: 'prod-456',
            quantity: 2,
            price: 29.99,
          },
        ],
      };

      const isValid = validate(validRequest);

      expect(isValid).toBe(true);
      expect(validate.errors).toBeNull();
    });

    it('should reject request without customerId', () => {
      const invalidRequest = {
        items: [
          {
            productId: 'prod-456',
            quantity: 2,
            price: 29.99,
          },
        ],
      };

      const isValid = validate(invalidRequest);

      expect(isValid).toBe(false);
      expect(validate.errors).toContainEqual(
        expect.objectContaining({
          instancePath: '',
          message: "must have required property 'customerId'",
        })
      );
    });

    it('should reject request with negative quantity', () => {
      const invalidRequest = {
        customerId: 'cust-123',
        items: [
          {
            productId: 'prod-456',
            quantity: -1, // Invalid!
            price: 29.99,
          },
        ],
      };

      const isValid = validate(invalidRequest);

      expect(isValid).toBe(false);
    });
  });

  describe('Order schema', () => {
    const validate = ajv.compile(orderSchema);

    it('should validate complete order response', () => {
      const validOrder = {
        id: 'ord-789',
        customerId: 'cust-123',
        items: [
          {
            productId: 'prod-456',
            quantity: 2,
            price: 29.99,
          },
        ],
        total: 59.98,
        status: 'pending',
        createdAt: '2026-02-25T10:00:00Z',
      };

      const isValid = validate(validOrder);

      expect(isValid).toBe(true);
    });

    it('should reject order with invalid status', () => {
      const invalidOrder = {
        id: 'ord-789',
        customerId: 'cust-123',
        items: [],
        total: 0,
        status: 'invalid-status', // Not in enum!
        createdAt: '2026-02-25T10:00:00Z',
      };

      const isValid = validate(invalidOrder);

      expect(isValid).toBe(false);
    });
  });
});
```

---

## 📝 Exemplo 3: Controller Tests

```typescript
// tests/unit/controllers/order.controller.test.ts
import { Request, Response } from 'express';
import { OrderController } from '../../../src/controllers/order.controller';
import { OrderService } from '../../../src/services/order.service';
import { ValidationError } from '../../../src/errors';

const mockOrderService: jest.Mocked<OrderService> = {
  createOrder: jest.fn(),
  calculateTotal: jest.fn(),
} as any;

describe('OrderController', () => {
  let orderController: OrderController;
  let mockRequest: Partial<Request>;
  let mockResponse: Partial<Response>;
  let mockNext: jest.Mock;

  beforeEach(() => {
    orderController = new OrderController(mockOrderService);

    mockRequest = {
      body: {},
      params: {},
      query: {},
    };

    mockResponse = {
      status: jest.fn().mockReturnThis(),
      json: jest.fn().mockReturnThis(),
    };

    mockNext = jest.fn();

    jest.clearAllMocks();
  });

  describe('POST /orders', () => {
    it('should return 201 when order is created successfully', async () => {
      // Arrange
      mockRequest.body = {
        customerId: 'cust-123',
        items: [{ productId: 'prod-1', quantity: 2, price: 10.0 }],
      };

      const mockOrder = {
        id: 'ord-123',
        customerId: 'cust-123',
        items: mockRequest.body.items,
        total: 20.0,
        status: 'pending',
        createdAt: new Date(),
      };

      mockOrderService.createOrder.mockResolvedValue(mockOrder);

      // Act
      await orderController.createOrder(
        mockRequest as Request,
        mockResponse as Response,
        mockNext
      );

      // Assert
      expect(mockResponse.status).toHaveBeenCalledWith(201);
      expect(mockResponse.json).toHaveBeenCalledWith(mockOrder);
    });

    it('should return 400 when validation fails', async () => {
      // Arrange
      mockRequest.body = {
        customerId: 'cust-123',
        items: [], // Empty items!
      };

      mockOrderService.createOrder.mockRejectedValue(
        new ValidationError('Order must have at least one item')
      );

      // Act
      await orderController.createOrder(
        mockRequest as Request,
        mockResponse as Response,
        mockNext
      );

      // Assert
      expect(mockNext).toHaveBeenCalledWith(
        expect.any(ValidationError)
      );
    });
  });
});
```

---

## 📝 Exemplo 4: Test Factories

```typescript
// tests/helpers/factories/order.factory.ts
import { faker } from '@faker-js/faker';
import { Order, OrderItem } from '../../../src/models/order.model';

export class OrderFactory {
  static createOrderItem(overrides?: Partial<OrderItem>): OrderItem {
    return {
      productId: faker.string.uuid(),
      quantity: faker.number.int({ min: 1, max: 10 }),
      price: parseFloat(faker.commerce.price()),
      ...overrides,
    };
  }

  static createOrder(overrides?: Partial<Order>): Order {
    return {
      id: `ord-${faker.string.uuid()}`,
      customerId: `cust-${faker.string.uuid()}`,
      items: [this.createOrderItem()],
      total: parseFloat(faker.commerce.price()),
      status: faker.helpers.arrayElement(['pending', 'confirmed', 'shipped', 'delivered']),
      createdAt: faker.date.recent(),
      ...overrides,
    };
  }

  static createOrderBatch(count: number): Order[] {
    return Array.from({ length: count }, () => this.createOrder());
  }
}

// Usage in tests
import { OrderFactory } from '../../helpers/factories/order.factory';

it('should handle multiple orders', () => {
  const orders = OrderFactory.createOrderBatch(10);
  expect(orders).toHaveLength(10);
});
```

---

## 📚 Recursos

- [Jest Documentation](https://jestjs.io/)
- [Testing TypeScript](https://jestjs.io/docs/getting-started#via-ts-jest)
- [AJV JSON Schema Validator](https://ajv.js.org/)
- [Faker.js](https://fakerjs.dev/)
