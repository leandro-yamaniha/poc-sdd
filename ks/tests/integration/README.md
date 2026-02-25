# Integration Testing Examples

Exemplos de **integration tests** que validam fluxos completos com dependências reais (database, mensageria, APIs externas).

## 🎯 Princípio

Integration tests validam que **componentes trabalham juntos corretamente**:

```
Controller → Service → Repository → Database
                ↓
         External API
                ↓
         Message Queue
```

**Diferenças de Unit Tests**:
- ❌ **Unit**: Mocks para tudo (rápido, isolado)
- ✅ **Integration**: Dependências reais (mais lento, mais confiável)

---

## 🚀 Quick Start

### Node.js (Express + PostgreSQL)

```typescript
// tests/integration/setup.ts
import { Pool } from 'pg';
import { migrate } from '../helpers/migrate';

let pool: Pool;

// Setup before all tests
beforeAll(async () => {
  pool = new Pool({
    host: 'localhost',
    port: 5432,
    database: 'test_db',
    user: 'test_user',
    password: 'test_pass',
  });
  
  // Run migrations
  await migrate(pool);
});

// Cleanup after all tests
afterAll(async () => {
  await pool.end();
});

// Reset database before each test
beforeEach(async () => {
  await pool.query('TRUNCATE TABLE orders, order_items CASCADE');
});

export { pool };
```

```typescript
// tests/integration/order.api.test.ts
import request from 'supertest';
import { app } from '../../src/app';
import { pool } from './setup';

describe('Orders API Integration', () => {
  it('should create order and persist to database', async () => {
    // Make API request
    const response = await request(app)
      .post('/orders')
      .send({
        customerId: 'cust-123',
        items: [
          { productId: 'prod-1', quantity: 2, price: 10.0 },
        ],
      })
      .expect(201);
    
    // Verify order in database
    const result = await pool.query(
      'SELECT * FROM orders WHERE id = $1',
      [response.body.id]
    );
    
    expect(result.rows).toHaveLength(1);
    expect(result.rows[0].customer_id).toBe('cust-123');
    expect(result.rows[0].total).toBe(20.0);
    
    // Verify items in database
    const itemsResult = await pool.query(
      'SELECT * FROM order_items WHERE order_id = $1',
      [response.body.id]
    );
    
    expect(itemsResult.rows).toHaveLength(1);
    expect(itemsResult.rows[0].product_id).toBe('prod-1');
    expect(itemsResult.rows[0].quantity).toBe(2);
  });

  it('should retrieve order from database', async () => {
    // Seed database
    const insertResult = await pool.query(`
      INSERT INTO orders (id, customer_id, total, status, created_at)
      VALUES ('ord-123', 'cust-456', 50.0, 'pending', NOW())
      RETURNING id
    `);
    
    const orderId = insertResult.rows[0].id;
    
    // Make API request
    const response = await request(app)
      .get(`/orders/${orderId}`)
      .expect(200);
    
    expect(response.body).toMatchObject({
      id: orderId,
      customerId: 'cust-456',
      total: 50.0,
      status: 'pending',
    });
  });
});
```

---

### Python (FastAPI + PostgreSQL)

```python
# tests/integration/conftest.py
import pytest
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from testcontainers.postgres import PostgresContainer

from app.database import Base, get_db
from app.main import app

@pytest.fixture(scope="session")
def postgres_container():
    """Start Postgres container for integration tests"""
    with PostgresContainer("postgres:15") as postgres:
        yield postgres

@pytest.fixture(scope="session")
def engine(postgres_container):
    """Create database engine"""
    engine = create_engine(postgres_container.get_connection_url())
    Base.metadata.create_all(engine)
    yield engine
    Base.metadata.drop_all(engine)

@pytest.fixture(scope="function")
def db_session(engine):
    """Create isolated database session for each test"""
    connection = engine.connect()
    transaction = connection.begin()
    Session = sessionmaker(bind=connection)
    session = Session()
    
    yield session
    
    session.close()
    transaction.rollback()
    connection.close()

@pytest.fixture(scope="function")
def client(db_session):
    """FastAPI test client with database"""
    def override_get_db():
        yield db_session
    
    app.dependency_overrides[get_db] = override_get_db
    
    from fastapi.testclient import TestClient
    yield TestClient(app)
    
    app.dependency_overrides.clear()
```

```python
# tests/integration/test_order_api.py
import pytest
from fastapi.testclient import TestClient
from app.models import Order

def test_create_order_integration(client: TestClient, db_session):
    """Test order creation with database persistence"""
    # Make API request
    response = client.post('/orders', json={
        'customer_id': 'cust-123',
        'items': [
            {'product_id': 'prod-1', 'quantity': 2, 'price': 10.0}
        ]
    })
    
    assert response.status_code == 201
    data = response.json()
    
    # Verify in database
    order = db_session.query(Order).filter_by(id=data['id']).first()
    assert order is not None
    assert order.customer_id == 'cust-123'
    assert order.total == 20.0
    assert len(order.items) == 1

def test_list_orders_integration(client: TestClient, db_session):
    """Test listing orders from database"""
    # Seed database
    order1 = Order(customer_id='cust-1', total=100.0, status='pending')
    order2 = Order(customer_id='cust-2', total=200.0, status='confirmed')
    db_session.add_all([order1, order2])
    db_session.commit()
    
    # Make API request
    response = client.get('/orders')
    
    assert response.status_code == 200
    data = response.json()
    assert data['total'] == 2
    assert len(data['items']) == 2
```

---

## 🐳 Testcontainers (Recommended)

Use **Testcontainers** para databases isolados:

### Node.js

```bash
npm install --save-dev testcontainers
```

```typescript
// tests/integration/setup-testcontainers.ts
import { GenericContainer, StartedTestContainer } from 'testcontainers';
import { Pool } from 'pg';

let container: StartedTestContainer;
let pool: Pool;

beforeAll(async () => {
  // Start Postgres container
  container = await new GenericContainer('postgres:15')
    .withEnvironment({
      POSTGRES_USER: 'test',
      POSTGRES_PASSWORD: 'test',
      POSTGRES_DB: 'testdb',
    })
    .withExposedPorts(5432)
    .start();
  
  // Connect to container
  pool = new Pool({
    host: container.getHost(),
    port: container.getMappedPort(5432),
    database: 'testdb',
    user: 'test',
    password: 'test',
  });
  
  // Run migrations
  await runMigrations(pool);
}, 60000); // 60s timeout for container start

afterAll(async () => {
  await pool.end();
  await container.stop();
});
```

### Python

```bash
pip install testcontainers[postgres]
```

```python
# See conftest.py example above - already uses testcontainers!
```

---

## 📊 Testing External APIs

### Mock External Services

```typescript
// tests/integration/external-api.test.ts
import nock from 'nock';
import request from 'supertest';
import { app } from '../../src/app';

describe('External API Integration', () => {
  afterEach(() => {
    nock.cleanAll();
  });

  it('should fetch product data from external API', async () => {
    // Mock external API
    nock('https://api.products.example.com')
      .get('/products/prod-123')
      .reply(200, {
        id: 'prod-123',
        name: 'Widget',
        price: 29.99,
      });
    
    // Make request to our API (which calls external API)
    const response = await request(app)
      .get('/products/prod-123')
      .expect(200);
    
    expect(response.body).toMatchObject({
      id: 'prod-123',
      name: 'Widget',
      price: 29.99,
    });
  });

  it('should handle external API failure', async () => {
    // Mock API failure
    nock('https://api.products.example.com')
      .get('/products/prod-456')
      .reply(500, { error: 'Internal Server Error' });
    
    const response = await request(app)
      .get('/products/prod-456')
      .expect(502); // Bad Gateway
    
    expect(response.body).toHaveProperty('error');
  });
});
```

---

## 🔄 Testing Message Queues

### RabbitMQ Example

```typescript
// tests/integration/queue.test.ts
import { connect } from 'amqplib';
import { processOrder } from '../../src/workers/order-processor';

describe('Order Queue Integration', () => {
  let connection;
  let channel;
  
  beforeAll(async () => {
    connection = await connect('amqp://localhost');
    channel = await connection.createChannel();
    await channel.assertQueue('orders');
  });
  
  afterAll(async () => {
    await channel.close();
    await connection.close();
  });
  
  it('should process order from queue', async () => {
    const orderMessage = {
      id: 'ord-789',
      customerId: 'cust-123',
      items: [{ productId: 'prod-1', quantity: 1, price: 10.0 }],
    };
    
    // Send message to queue
    await channel.sendToQueue(
      'orders',
      Buffer.from(JSON.stringify(orderMessage))
    );
    
    // Process message
    await new Promise((resolve) => {
      channel.consume('orders', async (msg) => {
        if (msg) {
          await processOrder(JSON.parse(msg.content.toString()));
          channel.ack(msg);
          resolve(true);
        }
      });
    });
    
    // Verify processing result
    const order = await orderRepository.findById('ord-789');
    expect(order.status).toBe('processed');
  });
});
```

---

## 📚 Recursos

- [Testcontainers](https://testcontainers.com/)
- [Supertest](https://github.com/visionmedia/supertest)
- [FastAPI Testing](https://fastapi.tiangolo.com/tutorial/testing/)
- [Nock](https://github.com/nock/nock)
