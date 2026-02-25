# Python FastAPI REST Service Template

Este é um **template scaffold** de como estruturar um serviço REST em Python com **FastAPI** seguindo **SDD (Spec-Driven Development)**.

## ⚠️ Nota Importante

Este diretório **NÃO contém código implementado**. É um **template de arquitetura**, estrutura de pastas e padrões recomendados.

Para **gerar código completo**, use IA (Claude, Copilot, Cursor) com este template como referência contextual.

---

## Princípios

1. **Design-First**: Spec OpenAPI é a fonte única de verdade (SSOT)
2. **Arquitetura por Camadas**: Routes → Services → Repositories
3. **FastAPI**: Framework moderno, rápido, com OpenAPI auto-geração
4. **Pydantic**: Validação de dados declarativa
5. **SQLAlchemy**: ORM Python padrão
6. **Pytest**: Testes robustos

---

## Estrutura de Pastas

```
fastapi-template/
├── app/
│   ├── __init__.py
│   ├── main.py                 # FastAPI app initialization
│   ├── config.py               # Settings (database URL, JWT secret, etc.)
│   ├── dependencies.py         # FastAPI dependencies (auth, DB sessions)
│   │
│   ├── api/
│   │   ├── __init__.py
│   │   └── v1/
│   │       ├── __init__.py
│   │       ├── endpoints/
│   │       │   └── [domain].py # Path operations para /v1/[domains]
│   │       └── router.py       # APIRouter agrupando endpoints
│   │
│   ├── services/
│   │   ├── __init__.py
│   │   └── [domain].py         # Business logic
│   │
│   ├── repositories/
│   │   ├── __init__.py
│   │   └── [domain].py         # Database queries (SQLAlchemy)
│   │
│   ├── schemas/
│   │   ├── __init__.py
│   │   └── [domain].py         # Pydantic models (request/response validation)
│   │
│   ├── models/
│   │   ├── __init__.py
│   │   └── [domain].py         # SQLAlchemy ORM models
│   │
│   ├── security/
│   │   ├── __init__.py
│   │   └── auth.py             # JWT handling, password hashing
│   │
│   └── utils/
│       ├── __init__.py
│       ├── logger.py           # Structured logging
│       └── errors.py           # Custom exceptions
│
├── tests/
│   ├── __init__.py
│   ├── conftest.py             # Pytest fixtures
│   ├── unit/
│   │   └── test_[domain]_service.py      # Unit tests (services)
│   ├── integration/
│   │   └── test_[domain]_api.py          # Integration tests (FastAPI TestClient)
│   └── contract/
│       └── test_[domain]_contract.py    # Contract tests (Schemathesis)
│
├── spec/
│   └── [domain]-openapi.yaml             # OpenAPI specification (reference only)
│
├── requirements.txt                      # Python dependencies
├── requirements-dev.txt                  # Dev dependencies (pytest, etc.)
├── pyproject.toml                        # Project metadata
├── docker-compose.yml                    # PostgreSQL + app
├── .env.example                          # Environment variables template
└── README.md                              # Instruções de uso

```

---

## Dependências Principais (requirements.txt)

```txt
# FastAPI & Uvicorn (ASGI server)
fastapi==0.104.1
uvicorn[standard]==0.24.0

# Data validation
pydantic==2.5.0
pydantic-settings==2.1.0

# Database
sqlalchemy==2.0.23
alembic==1.12.1  # Database migrations
psycopg2-binary==2.9.9  # PostgreSQL driver

# Authentication & Security
python-jose[cryptography]==3.3.0  # JWT
passlib[bcrypt]==1.7.4  # Password hashing
python-multipart==0.0.6

# Logging
python-json-logger==2.0.7

# Testing (dev)
pytest==7.4.3
pytest-asyncio==0.21.1
httpx==0.25.2  # FastAPI TestClient dependency

# Contract testing (dev)
schemathesis==3.29.5
```

---

## Arquivos Principais Explicados

### `app/main.py`

```python
from fastapi import FastAPI
from app.api.v1.router import api_router
from app.config import Settings

app = FastAPI(
    title="Orders API",
    version="1.0.0",
    openapi_url="/openapi.json",
    docs_url="/docs",
    redoc_url="/redoc"
)

# Register routers
app.include_router(api_router, prefix="/v1")

# Middleware setup (CORS, logging, etc.)

@app.get("/health")
def health():
    return {"status": "ok"}
```

---

### `app/api/v1/endpoints/[domain].py`

```python
from fastapi import APIRouter, Depends, HTTPException, status
from app.schemas import [Domain]Create, [Domain]Response
from app.services import [Domain]Service

router = APIRouter(prefix="/[domains]", tags=["[Domains]"])

@router.post("", status_code=status.HTTP_201_CREATED)
async def create(
    payload: [Domain]Create,
    service: [Domain]Service = Depends()
) -> [Domain]Response:
    """Create new [domain]"""
    return await service.create(payload)

@router.get("/{domain_id}")
async def get(
    domain_id: UUID,
    service: [Domain]Service = Depends()
) -> [Domain]Response:
    """Get [domain] by ID"""
    result = await service.get(domain_id)
    if not result:
        raise HTTPException(status_code=404, detail="Not found")
    return result

# list, update, delete...
```

---

### `app/services/[domain].py`

```python
from sqlalchemy.ext.asyncio import AsyncSession
from app.repositories import [Domain]Repository
from app.schemas import [Domain]Create, [Domain]Response

class [Domain]Service:
    def __init__(self, session: AsyncSession):
        self.repository = [Domain]Repository(session)
    
    async def create(self, payload: [Domain]Create) -> [Domain]Response:
        """Business logic for creating [domain]"""
        # Validations
        # Call repository
        # Return response
        pass
    
    async def get(self, domain_id: UUID) -> [Domain]Response:
        """Get [domain] by ID"""
        pass
```

---

### `app/repositories/[domain].py`

```python
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from app.models import [Domain]

class [Domain]Repository:
    def __init__(self, session: AsyncSession):
        self.session = session
    
    async def create(self, data: dict) -> [Domain]:
        """Insert into database"""
        obj = Domain(**data)
        self.session.add(obj)
        await self.session.commit()
        return obj
    
    async def get_by_id(self, domain_id: UUID) -> [Domain] | None:
        """Query from database"""
        stmt = select([Domain]).where([Domain].id == domain_id)
        result = await self.session.execute(stmt)
        return result.scalar_one_or_none()
```

---

### `app/schemas/[domain].py`

```python
from pydantic import BaseModel, Field
from datetime import datetime
from uuid import UUID

class [Domain]Create(BaseModel):
    """Request payload for creating [domain]"""
    customer_id: UUID
    items: list[dict]
    
    class Config:
        json_schema_extra = {
            "example": {
                "customer_id": "550e8400-e29b-41d4-a716-446655440000",
                "items": [{"product_id": "...", "qty": 2}]
            }
        }

class [Domain]Response(BaseModel):
    """Response payload for [domain]"""
    id: UUID
    customer_id: UUID
    status: str
    created_at: datetime
    
    class Config:
        from_attributes = True  # For SQLAlchemy ORM to Pydantic conversion
```

---

### `app/models/[domain].py`

```python
from sqlalchemy import Column, String, Integer, DateTime, UUID
from sqlalchemy.orm import declarative_base
from datetime import datetime

Base = declarative_base()

class Domain(Base):
    __tablename__ = "[domains]"
    
    id = Column(UUID, primary_key=True)
    customer_id = Column(UUID, nullable=False)
    status = Column(String, default="pending")
    created_at = Column(DateTime, default=datetime.utcnow)
    
    def to_dict(self):
        return {c.name: getattr(self, c.name) for c in self.__table__.columns}
```

---

### `tests/integration/test_[domain]_api.py`

```python
import pytest
from httpx import AsyncClient
from app.main import app

@pytest.mark.asyncio
async def test_create_should_return_201():
    """Test POST /v1/[domains]"""
    async with AsyncClient(app=app, base_url="http://test") as client:
        response = await client.post(
            "/v1/[domains]",
            json={
                "customer_id": "550e8400-e29b-41d4-a716-446655440000",
                "items": [{"product_id": "...", "qty": 2}]
            }
        )
        assert response.status_code == 201
        assert response.json()["id"]

@pytest.mark.asyncio
async def test_get_should_return_200():
    """Test GET /v1/[domains]/{id}"""
    # ... similar structure
```

---

### `tests/unit/test_[domain]_service.py`

```python
import pytest
from unittest.mock import AsyncMock, MagicMock
from app.services import [Domain]Service
from app.schemas import [Domain]Create

@pytest.mark.asyncio
async def test_create_should_create_valid_domain():
    """Test service layer"""
    # Mock repository
    mock_repo = AsyncMock()
    mock_repo.create.return_value = {"id": "...", "status": "pending"}
    
    # Create service with mock
    service = [Domain]Service(session=MagicMock())
    service.repository = mock_repo
    
    # Call and assert
    result = await service.create([Domain]Create(...))
    assert result["status"] == "pending"
```

---

## Stack Tecnológico (Recomendado)

| Aspecto | Tech | Razão |
|--------|------|-------|
| **Framework** | FastAPI | Moderno, rápido (async/await), auto-OpenAPI |
| **Language** | Python 3.11+ | Type hints, expressivo, data science friendly |
| **Validation** | Pydantic v2 | Declarativo, automático JSON schema |
| **ORM** | SQLAlchemy 2.0+(async) | Async-first, relationship management |
| **Testing** | Pytest + pytest-asyncio | Declarativo, fixtures reutilizáveis |
| **Contract Testing** | Schemathesis | Valida vs OpenAPI spec |
| **Security** | python-jose + passlib | JWT, password hashing |
| **Migrations** | Alembic | Versionadas, reversíveis |
| **Logging** | python-json-logger | Structured logging |
| **Database** | PostgreSQL | Relacional, async driver |

---

## Como Usar Este Template

1. **Crie novo projeto Python**:
   ```bash
   mkdir my-orders-service
   cd my-orders-service
   python -m venv venv
   source venv/bin/activate  # or `venv\Scripts\activate` on Windows
   ```

2. **Copie estrutura de pastas** de `ks/services/python/fastapi-template/`

3. **Instale dependências**:
   ```bash
   pip install -r requirements.txt
   pip install -r requirements-dev.txt
   ```

4. **Crie spec OpenAPI** em `spec/[domain]-openapi.yaml`

5. **Use IA (Claude, Copilot, Cursor) para gerar código**:
   ```
   Prompt:
   Gere implementação completa de serviço FastAPI seguindo [spec],
   com estrutura: endpoints, services, repositories, schemas, models.
   Use Pydantic para validação, SQLAlchemy async para BD, pytest para testes.
   Inclua testes unit + integration + contract.
   Não invente features fora do MVP em [spec].
   ```

6. **Rode testes**:
   ```bash
   pytest tests/
   pytest --cov=app tests/  # com coverage
   ```

7. **Rode app localmente**:
   ```bash
   docker-compose up
   uvicorn app.main:app --reload
   ```

---

## Decisões de Arquitetura

| Decisão | Escolha | Justificativa |
|---------|---------|----------------|
| **Async/await** | Built-in (async def) | Performance, I/O bound operations |
| **Dependency injection** | FastAPI Depends() | Clean, testable, DI pattern |
| **Validation** | Pydantic models | Declarativo, automático JSON schema |
| **Error handling** | HTTPException | FastAPI standard, automatic responses |
| **ORM** | SQLAlchemy async | Type-safe, async-first, mature |
| **Testing** | Pytest fixtures | Composable, reusable fixtures |

---

## Próximos Passos

1. **Crie novo projeto Python**
2. **Personalize com seu domínio** (orders, users, etc.)
3. **Escreva OpenAPI spec**
4. **Use IA para gerar código**
5. **Rode testes** + valide
6. **Deploy** com confiança

---

**Versão**: 1.0  
**Última Atualização**: 2026-02-25  
**Owner**: SDD Documentation Team
