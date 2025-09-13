# Database Design Documentation

## Inventory System ERD

### Business Requirements
The inventory system needs to track:
- Products with their details (name, description, price, SKU)
- Product categories for organization
- Suppliers and their contact information
- Stock levels and inventory transactions
- Purchase orders and sales records

### Entities and Relationships

#### 1. Categories
- **Purpose:** Organize products into logical groups
- **Attributes:**
  - category_id (PK)
  - category_name
  - description
  - created_at
  - updated_at

#### 2. Suppliers
- **Purpose:** Track vendor information
- **Attributes:**
  - supplier_id (PK)
  - company_name
  - contact_person
  - email
  - phone
  - address
  - city
  - state
  - zip_code
  - country
  - created_at
  - updated_at

#### 3. Products
- **Purpose:** Store product information
- **Attributes:**
  - product_id (PK)
  - sku (UNIQUE)
  - product_name
  - description
  - unit_price
  - cost_price
  - category_id (FK → Categories)
  - supplier_id (FK → Suppliers)
  - reorder_level
  - is_active
  - created_at
  - updated_at

#### 4. Stock_Levels
- **Purpose:** Track current inventory quantities
- **Attributes:**
  - stock_id (PK)
  - product_id (FK → Products)
  - quantity_on_hand
  - quantity_reserved
  - quantity_available (calculated)
  - last_updated

#### 5. Transactions
- **Purpose:** Record all inventory movements
- **Attributes:**
  - transaction_id (PK)
  - product_id (FK → Products)
  - transaction_type (IN, OUT, ADJUST)
  - quantity
  - unit_price
  - total_amount
  - reference_number
  - notes
  - transaction_date
  - created_by

### Relationships
1. Categories → Products (One-to-Many)
2. Suppliers → Products (One-to-Many)
3. Products → Stock_Levels (One-to-One)
4. Products → Transactions (One-to-Many)

### Normalization Notes
- Database follows 3NF (Third Normal Form)
- No redundant data storage
- All foreign key relationships properly defined
- Appropriate indexes on frequently queried columns

## TODO
- [ ] Create visual ERD diagram
- [ ] Define indexes strategy
- [ ] Add audit trails
- [ ] Consider partitioning for large transaction tables
