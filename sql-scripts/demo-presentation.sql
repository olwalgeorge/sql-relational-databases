-- Live Demonstration Script
-- Run these queries step by step to showcase the inventory system

-- ============================================================================
-- DEMONSTRATION 1: Basic Database Structure
-- ============================================================================

-- Show all tables in our database
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
ORDER BY table_name;

-- Show relationships between tables
SELECT 
    tc.table_name, 
    kcu.column_name, 
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name 
FROM information_schema.table_constraints AS tc 
JOIN information_schema.key_column_usage AS kcu 
    ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage AS ccu 
    ON ccu.constraint_name = tc.constraint_name
WHERE constraint_type = 'FOREIGN KEY';

-- ============================================================================
-- DEMONSTRATION 2: Current Inventory Status
-- ============================================================================

-- Show current inventory overview
SELECT 
    'Total Products' as metric,
    COUNT(*) as value
FROM products WHERE is_active = true
UNION ALL
SELECT 'Total Categories', COUNT(*) FROM categories
UNION ALL
SELECT 'Total Suppliers', COUNT(*) FROM suppliers
UNION ALL
SELECT 'Total Transactions', COUNT(*) FROM transactions
UNION ALL
SELECT 'Low Stock Items', COUNT(*)
FROM products p
JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE (sl.quantity_on_hand - sl.quantity_reserved) <= p.reorder_level;

-- Current inventory by category
SELECT 
    c.category_name,
    COUNT(p.product_id) as products,
    SUM(sl.quantity_on_hand) as total_inventory,
    SUM(sl.quantity_on_hand * p.cost_price) as inventory_value
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
LEFT JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE p.is_active = true
GROUP BY c.category_name
ORDER BY inventory_value DESC;

-- ============================================================================
-- DEMONSTRATION 3: Products Needing Attention
-- ============================================================================

-- Products that need reordering
SELECT 
    p.sku,
    p.product_name,
    sl.quantity_on_hand,
    sl.quantity_reserved,
    (sl.quantity_on_hand - sl.quantity_reserved) as available,
    p.reorder_level,
    s.company_name as supplier
FROM products p
JOIN suppliers s ON p.supplier_id = s.supplier_id
JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE (sl.quantity_on_hand - sl.quantity_reserved) <= p.reorder_level
  AND p.is_active = true
ORDER BY available;

-- Most valuable inventory items
SELECT 
    p.sku,
    p.product_name,
    sl.quantity_on_hand,
    p.cost_price,
    (sl.quantity_on_hand * p.cost_price) as inventory_value
FROM products p
JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE p.is_active = true
ORDER BY inventory_value DESC
LIMIT 10;

-- ============================================================================
-- DEMONSTRATION 4: Transaction Analysis
-- ============================================================================

-- Recent transaction activity
SELECT 
    p.sku,
    p.product_name,
    t.transaction_type,
    t.quantity,
    t.unit_price,
    t.transaction_date,
    t.reference_number
FROM transactions t
JOIN products p ON t.product_id = p.product_id
WHERE t.transaction_date >= CURRENT_DATE - INTERVAL '30 days'
ORDER BY t.transaction_date DESC
LIMIT 15;

-- Transaction summary by type
SELECT 
    transaction_type,
    COUNT(*) as transaction_count,
    SUM(quantity) as total_quantity,
    SUM(total_amount) as total_value
FROM transactions
WHERE transaction_date >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY transaction_type
ORDER BY transaction_type;

-- ============================================================================
-- DEMONSTRATION 5: Business Intelligence
-- ============================================================================

-- Top performing products (by sales volume)
SELECT 
    p.sku,
    p.product_name,
    SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.quantity ELSE 0 END) as units_sold,
    SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.total_amount ELSE 0 END) as revenue
FROM products p
LEFT JOIN transactions t ON p.product_id = t.product_id
WHERE t.transaction_date >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY p.product_id, p.sku, p.product_name
HAVING SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.quantity ELSE 0 END) > 0
ORDER BY units_sold DESC
LIMIT 10;

-- Supplier performance
SELECT 
    s.company_name,
    s.contact_person,
    COUNT(DISTINCT p.product_id) as products_supplied,
    SUM(CASE WHEN t.transaction_type = 'IN' THEN t.total_amount ELSE 0 END) as total_purchases
FROM suppliers s
LEFT JOIN products p ON s.supplier_id = p.supplier_id
LEFT JOIN transactions t ON p.product_id = t.product_id
GROUP BY s.supplier_id, s.company_name, s.contact_person
ORDER BY total_purchases DESC;

-- ============================================================================
-- DEMONSTRATION 6: Advanced Analytics
-- ============================================================================

-- Inventory turnover analysis
WITH product_sales AS (
    SELECT 
        p.product_id,
        p.sku,
        p.product_name,
        sl.quantity_on_hand,
        COALESCE(SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.quantity ELSE 0 END), 0) as total_sold
    FROM products p
    LEFT JOIN stock_levels sl ON p.product_id = sl.product_id
    LEFT JOIN transactions t ON p.product_id = t.product_id 
        AND t.transaction_date >= CURRENT_DATE - INTERVAL '90 days'
    WHERE p.is_active = true
    GROUP BY p.product_id, p.sku, p.product_name, sl.quantity_on_hand
)
SELECT 
    sku,
    product_name,
    quantity_on_hand,
    total_sold,
    CASE 
        WHEN quantity_on_hand > 0 THEN ROUND(total_sold::numeric / quantity_on_hand, 2)
        ELSE NULL 
    END as turnover_ratio,
    CASE 
        WHEN quantity_on_hand > 0 AND total_sold::numeric / quantity_on_hand > 2 THEN 'Fast Moving'
        WHEN quantity_on_hand > 0 AND total_sold::numeric / quantity_on_hand > 0.5 THEN 'Normal'
        WHEN total_sold = 0 THEN 'No Movement'
        ELSE 'Slow Moving'
    END as movement_category
FROM product_sales
ORDER BY turnover_ratio DESC NULLS LAST;

-- Profit margin analysis by category
SELECT 
    c.category_name,
    COUNT(p.product_id) as product_count,
    AVG(p.unit_price - p.cost_price) as avg_profit_per_unit,
    AVG(((p.unit_price - p.cost_price) / p.unit_price) * 100) as avg_profit_margin_percent
FROM categories c
JOIN products p ON c.category_id = p.category_id
WHERE p.is_active = true
GROUP BY c.category_name
ORDER BY avg_profit_margin_percent DESC;

-- ============================================================================
-- DEMONSTRATION 7: Data Integrity Checks
-- ============================================================================

-- Verify referential integrity
SELECT 
    'Products without stock levels' as check_name,
    COUNT(*) as issue_count
FROM products p
LEFT JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE p.is_active = true AND sl.product_id IS NULL

UNION ALL

SELECT 
    'Negative stock quantities',
    COUNT(*)
FROM stock_levels
WHERE quantity_on_hand < 0 OR quantity_reserved < 0

UNION ALL

SELECT 
    'Invalid price relationships',
    COUNT(*)
FROM products
WHERE cost_price > unit_price OR unit_price <= 0 OR cost_price <= 0;

-- Show constraint examples
SELECT 
    conname as constraint_name,
    contype as constraint_type,
    pg_get_constraintdef(oid) as constraint_definition
FROM pg_constraint
WHERE conrelid = 'products'::regclass
ORDER BY contype, conname;
