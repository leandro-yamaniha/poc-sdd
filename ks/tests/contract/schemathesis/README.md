# Schemathesis Contract Testing Examples

Schemathesis é uma ferramenta de **contract testing baseada em propriedades** que valida APIs contra specs OpenAPI/AsyncAPI usando **property-based testing** (Hypothesis).

## 📖 Conceito

```mermaid
graph LR
    A[OpenAPI Spec] --> B[Schemathesis]
    B --> C[Generate 100s of<br/>test cases]
    C --> D[Execute against API]
    D --> E{All comply<br/>with spec?}
    E -->|Yes| F[✅ Tests Pass]
    E -->|No| G[❌ Show failing case]
```

**Diferença do Dredd**: Schemathesis gera **automaticamente** centenas de casos de teste baseados nas constraints do schema (min/max, required, patterns, etc.)

---

## 🚀 Quick Start

### Instalação

```bash
pip install schemathesis
```

### Uso Básico

```bash
# CLI: Testar API local
schemathesis run http://localhost:8000/openapi.json --base-url http://localhost:8000

# CLI: Testar contra arquivo spec
schemathesis run specs/api.yaml --base-url http://localhost:8000 --checks all

# Python: Testes programáticos
pytest tests/test_contract.py
```

---

## 📋 Exemplo Básico (pytest)

```python
# tests/test_contract.py
import schemathesis

# Load schema from URL
schema = schemathesis.from_uri("http://localhost:8000/openapi.json")

# Or from file
# schema = schemathesis.from_path("specs/api.yaml")

@schema.parametrize()
def test_api_contract(case):
    """
    Schemathesis automatically generates test cases for all endpoints
    defined in the OpenAPI spec.
    """
    # Make the API call
    response = case.call()
    
    # Validate response against schema
    case.validate_response(response)
```

**O que este teste faz**:
1. Lê spec OpenAPI
2. Para cada endpoint, gera N casos de teste
3. Executa requests com dados aleatórios (mas válidos segundo schema)
4. Valida que responses aderem ao schema definido

---

## 🎯 Exemplo Avançado com Customizações

```python
# tests/test_orders_contract.py
import schemathesis
import pytest
from hypothesis import settings, HealthCheck

# Load schema
schema = schemathesis.from_path("specs/orders-api.yaml")

# Configure Hypothesis settings
@settings(
    max_examples=50,  # Generate 50 test cases per endpoint
    deadline=5000,    # 5s timeout per test
    suppress_health_check=[HealthCheck.too_slow],
)
@schema.parametrize()
def test_orders_api_contract(case):
    """Contract tests for Orders API"""
    
    # Add authentication header
    case.headers = case.headers or {}
    case.headers["Authorization"] = "Bearer test-token-123"
    
    # Make request
    response = case.call()
    
    # Multiple validation checks
    case.validate_response(
        response,
        checks=(
            schemathesis.checks.status_code_conformance,
            schemathesis.checks.content_type_conformance,
            schemathesis.checks.response_schema_conformance,
            schemathesis.checks.response_headers_conformance,
        )
    )
```

---

## 🔧 Hooks e Customizações

### 1. Before Hook (Modificar Request)

```python
# tests/test_contract_hooks.py
import schemathesis
from hypothesis import assume

schema = schemathesis.from_path("specs/api.yaml")

@schema.parametrize()
@schema.given(case=...)
def test_with_hooks(case):
    # Skip invalid test cases
    if case.path == "/orders" and case.method == "POST":
        # Ensure customerId is always set
        if case.body:
            case.body["customerId"] = "test-customer-123"
    
    response = case.call()
    case.validate_response(response)
```

### 2. Stateful Testing (Sequência de Operações)

```python
# tests/test_stateful_contract.py
import schemathesis
from schemathesis.stateful import Stateful

schema = schemathesis.from_path("specs/api.yaml")

class APIWorkflow(Stateful):
    """Test API with stateful operations"""
    
    def __init__(self):
        super().__init__()
        self.created_order_id = None
    
    @schema.operation("createOrder")
    def create_order(self, case):
        response = case.call()
        case.validate_response(response)
        
        if response.status_code == 201:
            self.created_order_id = response.json()["id"]
        
        return response
    
    @schema.operation("getOrder")
    def get_order(self, case):
        # Use previously created order ID
        if self.created_order_id:
            case.path_parameters["id"] = self.created_order_id
        
        response = case.call()
        case.validate_response(response)
        return response

# Run stateful tests
APIWorkflow.run(schema)
```

### 3. Custom Checks

```python
# tests/test_custom_checks.py
import schemathesis

schema = schemathesis.from_path("specs/api.yaml")

def check_response_time(response, case):
    """Custom check: Response time should be < 1s"""
    assert response.elapsed.total_seconds() < 1.0, \
        f"Response too slow: {response.elapsed.total_seconds()}s"

def check_required_headers(response, case):
    """Custom check: Ensure required headers are present"""
    assert "X-Request-ID" in response.headers, \
        "Missing X-Request-ID header"

@schema.parametrize()
def test_with_custom_checks(case):
    response = case.call()
    
    # Built-in checks
    case.validate_response(response)
    
    # Custom checks
    check_response_time(response, case)
    check_required_headers(response, case)
```

---

## 🎨 Filtros e Seletores

### Testar Apenas Endpoints Específicos

```python
# tests/test_filtered.py
import schemathesis

schema = schemathesis.from_path("specs/api.yaml")

# Test only GET endpoints
@schema.parametrize(method="GET")
def test_get_endpoints(case):
    response = case.call()
    case.validate_response(response)

# Test only /orders path
@schema.parametrize(endpoint="/orders")
def test_orders_endpoint(case):
    response = case.call()
    case.validate_response(response)

# Test with tag filter
@schema.parametrize(tag="Orders")
def test_orders_tag(case):
    response = case.call()
    case.validate_response(response)
```

---

## 🔐 Autenticação

### Bearer Token

```python
# tests/test_auth.py
import schemathesis

schema = schemathesis.from_path("specs/api.yaml")

def get_auth_token():
    """Generate authentication token"""
    return "Bearer test-token-xyz-123"

@schema.parametrize()
def test_with_auth(case):
    # Add auth header to every request
    case.headers = case.headers or {}
    case.headers["Authorization"] = get_auth_token()
    
    response = case.call()
    case.validate_response(response)
```

### OAuth2

```python
# tests/test_oauth.py
import schemathesis
import requests

schema = schemathesis.from_path("specs/api.yaml")

def get_oauth_token():
    """Get OAuth2 token from auth server"""
    response = requests.post(
        "http://auth.example.com/oauth/token",
        data={
            "grant_type": "client_credentials",
            "client_id": "test-client",
            "client_secret": "test-secret",
        }
    )
    return response.json()["access_token"]

@schema.parametrize()
def test_with_oauth(case):
    token = get_oauth_token()
    case.headers = {"Authorization": f"Bearer {token}"}
    
    response = case.call()
    case.validate_response(response)
```

---

## 🗄️ Database Setup/Teardown

```python
# tests/conftest.py
import pytest
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from app.database import Base, get_db
from app.main import app

@pytest.fixture(scope="function")
def db_session():
    """Create isolated database session for each test"""
    engine = create_engine("sqlite:///:memory:")
    Base.metadata.create_all(engine)
    SessionLocal = sessionmaker(bind=engine)
    session = SessionLocal()
    
    yield session
    
    session.close()
    Base.metadata.drop_all(engine)

@pytest.fixture(scope="function")
def client(db_session):
    """FastAPI test client with database session"""
    def override_get_db():
        yield db_session
    
    app.dependency_overrides[get_db] = override_get_db
    
    from fastapi.testclient import TestClient
    yield TestClient(app)
    
    app.dependency_overrides.clear()
```

```python
# tests/test_contract_with_db.py
import schemathesis

schema = schemathesis.from_path("specs/api.yaml")

@schema.parametrize()
def test_api_with_database(case, client, db_session):
    """Contract tests with real database"""
    
    # Seed database if needed
    if case.path == "/orders" and case.method == "POST":
        from app.models import Customer
        customer = Customer(id="test-customer-123", name="John Doe")
        db_session.add(customer)
        db_session.commit()
    
    # Use test client instead of case.call()
    if case.method == "GET":
        response = client.get(case.path, headers=case.headers, params=case.query)
    elif case.method == "POST":
        response = client.post(case.path, headers=case.headers, json=case.body)
    # ... other methods
    
    case.validate_response(response)
```

---

## 📊 Reporting

### pytest HTML Report

```bash
pip install pytest-html

pytest tests/test_contract.py --html=contract-report.html
```

### Schemathesis CLI YAML Report

```bash
schemathesis run specs/api.yaml \
  --base-url http://localhost:8000 \
  --report schemathesis-report.yaml
```

### JUnit XML (CI Integration)

```bash
pytest tests/test_contract.py --junitxml=contract-junit.xml
```

---

## 🚀 CI/CD Integration

```yaml
# .github/workflows/contract-tests.yml
name: Contract Tests

on: [push, pull_request]

jobs:
  contract-tests:
    runs-on: ubuntu-latest
    
    services:
      postgres:
        image: postgres:15
        env:
          POSTGRES_PASSWORD: postgres
        options: >-
          --health-cmd pg_isready
          --health-interval 10s
          --health-timeout 5s
          --health-retries 5
    
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.11'
      
      - name: Install dependencies
        run: |
          pip install schemathesis pytest pytest-html
          pip install -r requirements.txt
      
      - name: Start FastAPI
        run: |
          uvicorn app.main:app --host 0.0.0.0 --port 8000 &
          sleep 5
        env:
          DATABASE_URL: postgresql://postgres:postgres@localhost:5432/testdb
      
      - name: Run Schemathesis tests
        run: |
          schemathesis run http://localhost:8000/openapi.json \
            --base-url http://localhost:8000 \
            --checks all \
            --workers 4 \
            --report schemathesis-report.yaml
      
      - name: Upload report
        if: always()
        uses: actions/upload-artifact@v3
        with:
          name: contract-test-report
          path: schemathesis-report.yaml
```

---

## 🐛 Troubleshooting

### ❌ "Hypothesis found a counterexample"

**Causa**: Implementação não adere ao schema para algum caso edge

**Solução**: Revise o erro e corrija implementação ou spec:

```python
@schema.parametrize()
def test_debug(case):
    print(f"Testing: {case.method} {case.path}")
    print(f"Body: {case.body}")
    print(f"Query: {case.query}")
    
    response = case.call()
    print(f"Response: {response.status_code} - {response.text}")
    
    case.validate_response(response)
```

### ❌ "Tests too slow"

**Solução**: Reduza número de exemplos:

```python
from hypothesis import settings

@settings(max_examples=10)  # Reduce from default 100
@schema.parametrize()
def test_faster(case):
    ...
```

### ❌ "Flaky tests"

**Solução**: Use database isolation e reset estado:

```python
@pytest.fixture(autouse=True)
def reset_db(db_session):
    """Reset database before each test"""
    db_session.query(Order).delete()
    db_session.commit()
```

---

## 📚 Recursos

- [Schemathesis Documentation](https://schemathesis.readthedocs.io/)
- [Hypothesis Documentation](https://hypothesis.readthedocs.io/)
- [FastAPI Testing Guide](https://fastapi.tiangolo.com/tutorial/testing/)
