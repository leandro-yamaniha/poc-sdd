# Java Spring Boot REST Service Template

Este é um **template scaffold** de como estruturar um serviço REST em Java com **Spring Boot** seguindo **SDD (Spec-Driven Development)**.

## ⚠️ Nota Importante

Este diretório **NÃO contém código implementado**. É um **template de arquitetura**, estrutura de pastas e padrões recomendados.

Para **gerar código completo**, use IA (Claude, Copilot, Cursor) com este template como referência contextual.

---

## Princípios

1. **Design-First**: Spec OpenAPI é a fonte única de verdade (SSOT)
2. **Arquitetura por Camadas**: Controllers → Services → Repositories
3. **Spring Boot 3.x**: Framework enterprise maduro
4. **OpenAPI Generator**: Gera stubs/interfaces a partir da spec
5. **JUnit 5 + Mockito**: Testes robustos
6. **Spring Security**: Autenticação/autorização integrada

---

## Estrutura de Pastas

```
spring-boot-rest-template/
├── src/main/java/com/company/[domain]/
│   ├── [DomainApplication.java         # Spring Boot main application
│   ├── config/
│   │   ├── SecurityConfig.java         # Spring Security (JWT, auth)
│   │   ├── OpenApiConfig.java          # OpenAPI configuration
│   │   └── WebConfig.java              # CORS, interceptors
│   ├── controller/
│   │   └── [Domain]Controller.java     # HTTP endpoints (@RestController)
│   ├── service/
│   │   └── [Domain]Service.java        # Business logic (@Service)
│   ├── repository/
│   │   └── [Domain]Repository.java     # JPA (@Repository)
│   ├── model/
│   │   ├── [Domain].java               # Entity (@Entity)
│   │   ├── [Domain]Dto.java            # DTO for API
│   │   └── ErrorResponse.java          # Standardized error
│   ├── mapper/
│   │   └── [Domain]Mapper.java         # Entity ↔ DTO mapping
│   ├── exception/
│   │   ├── [Domain]Exception.java      # Custom exceptions
│   │   └── GlobalExceptionHandler.java # @ControllerAdvice
│   └── util/
│       └── Logger.java                 # Structured logging
│
├── src/test/java/com/company/[domain]/
│   ├── controller/
│   │   └── [Domain]ControllerTest.java # Spring Boot Test (@WebMvcTest)
│   ├── service/
│   │   └── [Domain]ServiceTest.java    # Unit tests (@ExtendWith Mockito)
│   └── integration/
│       └── [Domain]IntegrationTest.java # @SpringBootTest
│
├── src/main/resources/
│   ├── application.yml                 # Configuration
│   ├── application-test.yml            # Test configuration
│   ├── db/migration/                   # Flyway migrations
│   │   └── V1__initial_schema.sql      # Initial schema
│   └── openapi-spec.yaml               # OpenAPI specification
│
├── pom.xml                             # Maven dependencies
├── docker-compose.yml                  # PostgreSQL + app
└── README.md                            # Instruções de uso

```

---

## Dependências Principais (pom.xml)

```xml
<!-- Spring Boot Framework -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
</dependency>

<!-- Spring Security + JWT -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
<dependency>
    <groupId>io.jsonwebtoken</groupId>
    <artifactId>jjwt-api</artifactId>
    <version>0.12.3</version>
</dependency>

<!-- Spring Data JPA -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
</dependency>

<!-- PostgreSQL Driver -->
<dependency>
    <groupId>org.postgresql</groupId>
    <artifactId>postgresql</artifactId>
    <scope>runtime</scope>
</dependency>

<!-- Flyway (database migrations) -->
<dependency>
    <groupId>org.flywaydb</groupId>
    <artifactId>flyway-core</artifactId>
</dependency>

<!-- OpenAPI/Springdoc -->
<dependency>
    <groupId>org.springdoc</groupId>
    <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
    <version>2.0.4</version>
</dependency>

<!-- MapStruct (Entity ↔ DTO mapping) -->
<dependency>
    <groupId>org.mapstruct</groupId>
    <artifactId>mapstruct</artifactId>
    <version>1.5.5.Final</version>
</dependency>

<!-- Testing -->
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-test</artifactId>
    <scope>test</scope>
</dependency>
<dependency>
    <groupId>org.mockito</groupId>
    <artifactId>mockito-core</artifactId>
    <scope>test</scope>
</dependency>
```

---

## Arquivos Principais Explicados

### `src/main/java/com/company/[Domain]Application.java`

```java
@SpringBootApplication
public class OrdersApplication {
    public static void main(String[] args) {
        SpringApplication.run(OrdersApplication.class, args);
    }
}
```

---

### `config/SecurityConfig.java`

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {
    // Spring Security configuration
    // JWT token validation
    // CORS setup
    // Authentication manager setup
}
```

---

### `controller/[Domain]Controller.java`

```java
@RestController
@RequestMapping("/[domains]")
public class OrdersController {
    
    @PostMapping
    public ResponseEntity<OrderDto> create(@Valid @RequestBody CreateOrderRequest request) {
        // Call service
        // Return 201 with created order
    }
    
    @GetMapping("/{id}")
    public ResponseEntity<OrderDto> get(@PathVariable UUID id) {
        // Call service
        // Return 200 with order
    }
    
    // Lista, update, delete...
}
```

---

### `service/[Domain]Service.java`

```java
@Service
public class OrdersService {
    
    @Autowired
    private OrdersRepository repository;
    
    public OrderDto create(CreateOrderRequest request) {
        // Validations
        // Business logic
        // Call repository
        // Return DTO
    }
    
    // get, list, update, delete...
}
```

---

### `repository/[Domain]Repository.java`

```java
@Repository
public interface OrdersRepository extends JpaRepository<Order, UUID> {
    // JPA automatically implements CRUD
    
    // Custom queries if needed
    @Query("SELECT o FROM Order o WHERE o.customerId = :customerId")
    List<Order> findByCustomerId(@Param("customerId") UUID customerId);
}
```

---

### `exception/GlobalExceptionHandler.java`

```java
@ControllerAdvice
public class GlobalExceptionHandler {
    
    @ExceptionHandler(ValidationException.class)
    public ResponseEntity<ErrorResponse> handleValidation(ValidationException ex) {
        return ResponseEntity.badRequest()
            .body(new ErrorResponse("VALIDATION_ERROR", ex.getMessage()));
    }
    
    @ExceptionHandler(ResourceNotFoundException.class)
    public ResponseEntity<ErrorResponse> handleNotFound(ResourceNotFoundException ex) {
        return ResponseEntity.notFound().build();
    }
}
```

---

### `src/test/java/service/[Domain]ServiceTest.java`

```java
@ExtendWith(MockitoExtension.class)
class OrdersServiceTest {
    
    @Mock
    private OrdersRepository repository;
    
    @InjectMocks
    private OrdersService service;
    
    @Test
    void testCreate_ShouldCreateOrder_WhenValidInput() {
        // Arrange
        // Act
        // Assert
    }
}
```

---

### `src/test/java/controller/[Domain]ControllerTest.java`

```java
@WebMvcTest(OrdersController.class)
class OrdersControllerTest {
    
    @Autowired
    private MockMvc mockMvc;
    
    @MockBean
    private OrdersService service;
    
    @Test
    void testCreate_ShouldReturnStatus201() throws Exception {
        mockMvc.perform(post("/orders")
            .contentType(MediaType.APPLICATION_JSON)
            .content("""{"customerId":"...", "items":[...]}"""))
            .andExpect(status().isCreated());
    }
}
```

---

## Stack Tecnológico (Recomendado)

| Aspecto | Tech | Razão |
|--------|------|-------|
| **Framework** | Spring Boot 3.x | Enterprise, maduro, production-ready |
| **Language** | Java 21 (LTS) | Type-safe, long-term support |
| **Persistence** | JPA + Hibernate | ORM padrão, relationship management |
| **Security** | Spring Security + JWT | Built-in, integrável com OAuth2 |
| **Testing** | JUnit 5 + Mockito | Padrão Java, fixtures robustas |
| **Mapping** | MapStruct | Entity ↔ DTO mapping sem reflection |
| **Migrations** | Flyway | Versionadas, reversíveis |
| **OpenAPI** | Springdoc | Auto-geração de docs a partir annotations |
| **Logging** | SLF4J + Logback | Structured logging |
| **Database** | PostgreSQL | Relacional, enterprise |

---

## Como Usar Este Template

1. **Gere projeto com Spring Boot CLI**:
   ```bash
   spring boot new --name my-orders-service --project-name orders
   cd orders
   ```

2. **Copie estrutura de pastas** de `ks/services/java/spring-boot-rest-template/`

3. **Crie spec OpenAPI** em `src/main/resources/openapi-spec.yaml`

4. **Use IA (Claude, Copilot, Cursor) para gerar código**:
   ```
   Prompt:
   Gere implementação completa de serviço Spring Boot seguindo [spec],
   com estrutura: controller, service, repository, model, mapper, exceptions.
   Inclua testes JUnit 5 + Mockito.
   Use Spring Security + JWT para autenticação.
   Não invente features fora do MVP em [spec].
   ```

5. **Rode testes**: `mvn test`

6. **Rode app localmente**: `docker-compose up` + `mvn spring-boot:run`

---

## Decisões de Arquitetura

| Decisão | Escolha | Justificativa |
|---------|---------|----------------|
| **Pattern de camadas** | Controller/Service/Repository | Separation of concerns, testability |
| **Dependency injection** | Spring @Autowired | Loose coupling, easy mocking |
| **Validation** | Spring @Valid | Declarativo, automático |
| **Error handling** | @ControllerAdvice | Centralizado, consistente |
| **Security** | Spring Security | Enterprise standard, OAuth2 ready |
| **ORM** | JPA/Hibernate | Industry standard, lazy loading, caching |

---

## Próximos Passos

1. **Gere novo projeto Spring Boot**
2. **Personalize com seu domínio** (orders, users, etc.)
3. **Escreva OpenAPI spec**
4. **Use IA para gerar código**
5. **Rode testes** + valide
6. **Deploy** com confiança

---

**Versão**: 1.0  
**Última Atualização**: 2026-02-25  
**Owner**: SDD Documentation Team
