# Technical Specifications - Inventory Database System

## Database Configuration

### PostgreSQL Setup
```sql
-- Database creation
CREATE DATABASE inventory_system;
CREATE USER inventory_user WITH ENCRYPTED PASSWORD 'secure_password';
GRANT ALL PRIVILEGES ON DATABASE inventory_system TO inventory_user;
```

### Connection Parameters
- **Database:** inventory_system
- **Host:** localhost
- **Port:** 5432
- **Username:** inventory_user
- **SSL Mode:** prefer

## Schema Design Specifications

### Data Types and Constraints

#### Categories Table
```sql
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    CONSTRAINT chk_category_name_length CHECK (LENGTH(category_name) >= 2)
);
```

#### Suppliers Table
```sql
CREATE TABLE suppliers (
    supplier_id SERIAL PRIMARY KEY,
    company_name VARCHAR(200) NOT NULL,
    contact_person VARCHAR(100),
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(20),
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(50),
    zip_code VARCHAR(20),
    country VARCHAR(100) DEFAULT 'USA',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    CONSTRAINT chk_email_format CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT chk_company_name_length CHECK (LENGTH(company_name) >= 2)
);
```

#### Products Table
```sql
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    sku VARCHAR(50) NOT NULL UNIQUE,
    product_name VARCHAR(200) NOT NULL,
    description TEXT,
    unit_price DECIMAL(10,2) NOT NULL,
    cost_price DECIMAL(10,2) NOT NULL,
    category_id INTEGER NOT NULL,
    supplier_id INTEGER NOT NULL,
    reorder_level INTEGER DEFAULT 10,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Keys
    CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(category_id),
    CONSTRAINT fk_products_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
    
    -- Constraints
    CONSTRAINT chk_unit_price_positive CHECK (unit_price >= 0),
    CONSTRAINT chk_cost_price_positive CHECK (cost_price >= 0),
    CONSTRAINT chk_reorder_level_positive CHECK (reorder_level >= 0),
    CONSTRAINT chk_sku_format CHECK (sku ~* '^[A-Z0-9-]+$'),
    CONSTRAINT chk_product_name_length CHECK (LENGTH(product_name) >= 2)
);
```

#### Stock Levels Table
```sql
CREATE TABLE stock_levels (
    stock_id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL UNIQUE,
    quantity_on_hand INTEGER DEFAULT 0,
    quantity_reserved INTEGER DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Foreign Keys
    CONSTRAINT fk_stock_product FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE CASCADE,
    
    -- Constraints
    CONSTRAINT chk_quantity_on_hand_positive CHECK (quantity_on_hand >= 0),
    CONSTRAINT chk_quantity_reserved_positive CHECK (quantity_reserved >= 0),
    CONSTRAINT chk_reserved_not_exceed_on_hand CHECK (quantity_reserved <= quantity_on_hand)
);
```

#### Transactions Table
```sql
CREATE TABLE transactions (
    transaction_id SERIAL PRIMARY KEY,
    product_id INTEGER NOT NULL,
    transaction_type VARCHAR(10) NOT NULL,
    quantity INTEGER NOT NULL,
    unit_price DECIMAL(10,2),
    total_amount DECIMAL(12,2),
    reference_number VARCHAR(50),
    notes TEXT,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(100),
    
    -- Foreign Keys
    CONSTRAINT fk_transactions_product FOREIGN KEY (product_id) REFERENCES products(product_id),
    
    -- Constraints
    CONSTRAINT chk_transaction_type CHECK (transaction_type IN ('IN', 'OUT', 'ADJUST')),
    CONSTRAINT chk_quantity_not_zero CHECK (quantity != 0),
    CONSTRAINT chk_unit_price_positive CHECK (unit_price IS NULL OR unit_price >= 0),
    CONSTRAINT chk_total_amount_calculation CHECK (
        total_amount IS NULL OR 
        total_amount = (quantity * COALESCE(unit_price, 0))
    )
);
```

## Indexing Strategy

### Primary Indexes (Automatic with PRIMARY KEY)
- categories.category_id
- suppliers.supplier_id
- products.product_id
- stock_levels.stock_id
- transactions.transaction_id

### Secondary Indexes for Performance
```sql
-- Product lookups by SKU (frequent operation)
CREATE UNIQUE INDEX idx_products_sku ON products(sku);

-- Product searches by name
CREATE INDEX idx_products_name ON products(product_name);

-- Product filtering by category
CREATE INDEX idx_products_category ON products(category_id);

-- Product filtering by supplier
CREATE INDEX idx_products_supplier ON products(supplier_id);

-- Transaction lookups by product
CREATE INDEX idx_transactions_product ON transactions(product_id);

-- Transaction filtering by date
CREATE INDEX idx_transactions_date ON transactions(transaction_date);

-- Transaction filtering by type
CREATE INDEX idx_transactions_type ON transactions(transaction_type);

-- Supplier email lookups
CREATE UNIQUE INDEX idx_suppliers_email ON suppliers(email) WHERE email IS NOT NULL;

-- Composite index for transaction queries
CREATE INDEX idx_transactions_product_date ON transactions(product_id, transaction_date);
```

## Triggers and Functions

### Auto-update timestamps
```sql
-- Function to update timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply to relevant tables
CREATE TRIGGER update_categories_updated_at BEFORE UPDATE ON categories
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_suppliers_updated_at BEFORE UPDATE ON suppliers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_products_updated_at BEFORE UPDATE ON products
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
```

### Stock Level Management
```sql
-- Function to update stock levels after transactions
CREATE OR REPLACE FUNCTION update_stock_after_transaction()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.transaction_type = 'IN' THEN
        UPDATE stock_levels 
        SET quantity_on_hand = quantity_on_hand + NEW.quantity,
            last_updated = CURRENT_TIMESTAMP
        WHERE product_id = NEW.product_id;
    ELSIF NEW.transaction_type = 'OUT' THEN
        UPDATE stock_levels 
        SET quantity_on_hand = quantity_on_hand - NEW.quantity,
            last_updated = CURRENT_TIMESTAMP
        WHERE product_id = NEW.product_id;
    ELSIF NEW.transaction_type = 'ADJUST' THEN
        UPDATE stock_levels 
        SET quantity_on_hand = NEW.quantity,
            last_updated = CURRENT_TIMESTAMP
        WHERE product_id = NEW.product_id;
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply trigger
CREATE TRIGGER update_stock_levels_trigger
    AFTER INSERT ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_stock_after_transaction();
```

## Views for Common Queries

### Product Inventory View
```sql
CREATE VIEW product_inventory AS
SELECT 
    p.product_id,
    p.sku,
    p.product_name,
    c.category_name,
    s.company_name as supplier_name,
    p.unit_price,
    p.cost_price,
    sl.quantity_on_hand,
    sl.quantity_reserved,
    (sl.quantity_on_hand - sl.quantity_reserved) as quantity_available,
    p.reorder_level,
    CASE 
        WHEN (sl.quantity_on_hand - sl.quantity_reserved) <= p.reorder_level 
        THEN 'REORDER' 
        ELSE 'OK' 
    END as stock_status,
    p.is_active
FROM products p
JOIN categories c ON p.category_id = c.category_id
JOIN suppliers s ON p.supplier_id = s.supplier_id
LEFT JOIN stock_levels sl ON p.product_id = sl.product_id;
```

### Transaction Summary View
```sql
CREATE VIEW transaction_summary AS
SELECT 
    p.sku,
    p.product_name,
    t.transaction_type,
    t.quantity,
    t.unit_price,
    t.total_amount,
    t.transaction_date,
    t.reference_number
FROM transactions t
JOIN products p ON t.product_id = p.product_id
ORDER BY t.transaction_date DESC;
```

## Security Considerations

### User Roles and Permissions
```sql
-- Create application role
CREATE ROLE inventory_app_role;

-- Grant appropriate permissions
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO inventory_app_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO inventory_app_role;

-- Create application user
CREATE USER app_user WITH PASSWORD 'app_secure_password';
GRANT inventory_app_role TO app_user;
```

### Row Level Security (Future Enhancement)
- Implement tenant-based access control
- Add user-based data filtering
- Audit trail for sensitive operations

## Performance Tuning Guidelines

### Query Optimization
1. Always use indexed columns in WHERE clauses
2. Limit result sets with appropriate LIMIT clauses
3. Use EXPLAIN ANALYZE to identify slow queries
4. Consider materialized views for complex aggregations

### Connection Management
- Use connection pooling (recommended: 10-20 connections)
- Set appropriate timeout values
- Monitor connection usage and performance

### Maintenance Tasks
- Regular VACUUM and ANALYZE operations
- Monitor table and index bloat
- Update statistics regularly
- Archive old transaction data periodically

## Integration Specifications

### Kotlin/JPA Entity Mapping
```kotlin
@Entity
@Table(name = "products")
data class Product(
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "product_id")
    val id: Long = 0,
    
    @Column(name = "sku", unique = true, nullable = false)
    val sku: String,
    
    @Column(name = "product_name", nullable = false)
    val name: String,
    
    // Additional fields...
)
```

### Connection Configuration
```properties
# Database configuration for Quarkus
quarkus.datasource.db-kind=postgresql
quarkus.datasource.username=inventory_user
quarkus.datasource.password=secure_password
quarkus.datasource.jdbc.url=jdbc:postgresql://localhost:5432/inventory_system
quarkus.hibernate-orm.database.generation=validate
```
