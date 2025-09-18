# Kotlin Integration - Inventory System

This directory contains the Kotlin/Quarkus integration code for connecting to the SQL database.

## Structure (Planned)

```
kotlin-integration/
├── src/
│   └── main/
│       ├── kotlin/
│       │   └── com/inventory/
│       │       ├── entity/          # JPA entities
│       │       ├── repository/      # Data access layer
│       │       ├── service/         # Business logic
│       │       └── resource/        # REST endpoints
│       └── resources/
│           ├── application.properties
│           └── import.sql
├── build.gradle.kts
└── README.md                        # This file
```

## Technology Stack

- **Framework:** Quarkus (Kubernetes-native Java framework)
- **Language:** Kotlin
- **ORM:** Hibernate with Panache for simplified data access
- **Database:** PostgreSQL with connection pooling
- **Testing:** JUnit 5 with Testcontainers for integration tests

## Database Connection

The application will connect to the PostgreSQL database created in the SQL scripts using:
- **JDBC URL:** `jdbc:postgresql://localhost:5432/inventory_system`
- **Connection Pool:** HikariCP (default with Quarkus)
- **Migration:** Liquibase or Flyway for database versioning

## Entity Mapping

JPA entities will map to the SQL tables:
- `Category` → `categories` table
- `Supplier` → `suppliers` table  
- `Product` → `products` table
- `StockLevel` → `stock_levels` table
- `Transaction` → `transactions` table

## API Endpoints (Planned)

### Products
- `GET /api/products` - List all products
- `GET /api/products/{id}` - Get product by ID
- `POST /api/products` - Create new product
- `PUT /api/products/{id}` - Update product
- `DELETE /api/products/{id}` - Soft delete product

### Inventory
- `GET /api/inventory` - Current inventory status
- `GET /api/inventory/low-stock` - Products needing reorder
- `POST /api/inventory/adjust` - Adjust stock levels
- `GET /api/inventory/transactions` - Transaction history

### Categories & Suppliers
- `GET /api/categories` - List categories
- `GET /api/suppliers` - List suppliers
- `POST /api/categories` - Create category
- `POST /api/suppliers` - Create supplier

## Getting Started

1. **Prerequisites:**
   - JDK 11 or higher
   - PostgreSQL database running
   - Gradle 7.0+

2. **Setup:**
   ```bash
   # Build the application
   ./gradlew build
   
   # Run in development mode
   ./gradlew quarkusDev
   ```

3. **Database Setup:**
   - Ensure PostgreSQL is running
   - Run the SQL scripts in order:
     1. `01-create-tables.sql`
     2. `02-insert-sample-data.sql`

4. **Testing:**
   ```bash
   # Run unit tests
   ./gradlew test
   
   # Run integration tests
   ./gradlew integrationTest
   ```

## Configuration

Application configuration in `application.properties`:

```properties
# Database configuration
quarkus.datasource.db-kind=postgresql
quarkus.datasource.username=inventory_user
quarkus.datasource.password=secure_password
quarkus.datasource.jdbc.url=jdbc:postgresql://localhost:5432/inventory_system

# Hibernate configuration
quarkus.hibernate-orm.database.generation=validate
quarkus.hibernate-orm.log.sql=true
quarkus.hibernate-orm.sql-load-script=import.sql

# Development configuration
quarkus.http.port=8080
quarkus.http.host=localhost
```

## Development Notes

- Use Kotlin data classes for entities where appropriate
- Implement repository pattern with Panache
- Add comprehensive error handling and validation
- Use DTOs for API request/response objects
- Implement proper logging and monitoring
- Add API documentation with OpenAPI/Swagger

## Week 2 Development Plan

1. **Day 1:** Set up Quarkus project structure and dependencies
2. **Day 2:** Create JPA entities mapping to database tables
3. **Day 3:** Implement repository layer with basic CRUD operations
4. **Day 4:** Develop REST API endpoints with proper validation
5. **Day 5:** Add integration tests and error handling
6. **Day 6:** Performance optimization and documentation

This integration will demonstrate modern database connectivity patterns and provide a solid foundation for full-stack application development.
