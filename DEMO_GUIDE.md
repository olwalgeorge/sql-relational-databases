# Interactive SQL Database Demonstration

## 🎯 **Setup Your Database**

We have one working setup script that does everything:

```powershell
# Run the complete setup script
.\setup-fixed.ps1
```

This script will:
- Load your password from the `.env` file
- Create the database and user
- Set up all tables with proper permissions
- Load sample data
- Verify everything works

## 🎯 **Live Demo Commands**

### **Option 1: Interactive Demo (Recommended)**

### **1. Connect to Database**
```powershell
# Load password from environment
Get-Content .env | ForEach-Object {
    if ($_ -match '^([^=]+)=(.*)$') {
        [Environment]::SetEnvironmentVariable($matches[1], $matches[2], 'Process')
    }
}
$env:PGPASSWORD = $env:DB_PASSWORD
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -h localhost -U inventory_user -d inventory_system
```

### **Option 2: Run Complete Demo Script**
```powershell
# Run the structured presentation script
$env:PGPASSWORD = $env:DB_PASSWORD
& "C:\Program Files\PostgreSQL\17\bin\psql.exe" -h localhost -U inventory_user -d inventory_system -f sql-scripts/demo-presentation.sql
```

## 🎯 **Interactive Demo Queries**

### **2. Show Database Structure**

Then in the psql prompt, run:

```sql
-- Show all tables
\dt

-- Show table structure
\d products

-- Show relationships
SELECT 
    tc.table_name, 
    kcu.column_name, 
    ccu.table_name AS foreign_table_name
FROM information_schema.table_constraints AS tc 
JOIN information_schema.key_column_usage AS kcu 
    ON tc.constraint_name = kcu.constraint_name
WHERE constraint_type = 'FOREIGN KEY';
```

### **3. Demonstrate Sample Data**
```sql
-- Show categories
SELECT * FROM categories;

-- Show products with category names
SELECT p.sku, p.product_name, c.category_name, p.unit_price
FROM products p
JOIN categories c ON p.category_id = c.category_id;
```

### **4. Show Current Inventory**
```sql
-- Current stock levels
SELECT 
    p.sku,
    p.product_name,
    sl.quantity_on_hand,
    sl.quantity_reserved,
    (sl.quantity_on_hand - sl.quantity_reserved) as available
FROM products p
JOIN stock_levels sl ON p.product_id = sl.product_id;
```

### **5. Demonstrate Complex Queries**
```sql
-- Products needing reorder
SELECT 
    p.sku,
    p.product_name,
    sl.quantity_on_hand,
    p.reorder_level,
    CASE 
        WHEN sl.quantity_on_hand <= p.reorder_level 
        THEN 'REORDER NOW' 
        ELSE 'OK' 
    END as status
FROM products p
JOIN stock_levels sl ON p.product_id = sl.product_id;

-- Transaction history
SELECT 
    p.sku,
    t.transaction_type,
    t.quantity,
    t.unit_price,
    t.transaction_date
FROM transactions t
JOIN products p ON t.product_id = p.product_id
ORDER BY t.transaction_date DESC;

-- Inventory valuation by category
SELECT 
    c.category_name,
    COUNT(p.product_id) as products,
    SUM(sl.quantity_on_hand * p.cost_price) as inventory_cost_value,
    SUM(sl.quantity_on_hand * p.unit_price) as inventory_retail_value
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
LEFT JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE p.is_active = TRUE
GROUP BY c.category_name
ORDER BY inventory_retail_value DESC;
```

## 🎥 **What to Say During Demo**

### **Opening:**
"I've created a comprehensive inventory management database system with 5 normalized tables following 3NF principles."

### **Show ERD:**
"The database tracks Categories, Suppliers, Products, Stock Levels, and Transactions with proper foreign key relationships."

### **Demonstrate Queries:**
"Let me show you some real-world scenarios..."

1. **"What products do we have?"** → Run products query
2. **"What needs reordering?"** → Run reorder query  
3. **"What's our transaction history?"** → Run transaction query
4. **"How much inventory value do we have?"** → Run value calculation

### **Highlight Technical Skills:**
- "Notice the foreign key relationships maintaining data integrity"
- "These queries use JOINs to combine data from multiple tables"
- "The constraints prevent invalid data entry"
- "The indexes optimize query performance"

## 📊 **Key Points to Emphasize**

✅ **Database Design:** Normalized schema, proper relationships  
✅ **SQL Mastery:** Complex queries, JOINs, constraints  
✅ **Real-World Application:** Actual business problem solved  
✅ **Performance:** Indexed columns for optimization  
✅ **Data Integrity:** Constraints and validation rules  
✅ **Scalability:** Designed for growth and integration  

## 🚀 **Next Steps Mention**
"This database is ready for integration with my Kotlin/Quarkus backend, which will provide REST APIs for a complete full-stack application."
