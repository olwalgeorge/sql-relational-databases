-- CRUD Operations Script
-- Database: inventory_system
-- Author: George Olwal
-- Date: September 2025
-- Description: Comprehensive CRUD (Create, Read, Update, Delete) operations for inventory system

-- ============================================================================
-- CREATE OPERATIONS
-- ============================================================================

-- 1. Add a new category
INSERT INTO categories (category_name, description) 
VALUES ('Furniture', 'Office and workspace furniture');

-- 2. Add a new supplier
INSERT INTO suppliers (company_name, contact_person, email, phone, address, city, state, zip_code, country) 
VALUES ('Furniture Plus', 'Mark Johnson', 'mark@furnitureplus.com', '555-0109', '369 Furniture Ave', 'Chicago', 'IL', '60601', 'USA');

-- 3. Add a new product with stock level
INSERT INTO products (sku, product_name, description, unit_price, cost_price, category_id, supplier_id, reorder_level) 
VALUES ('FURN-001', 'Office Chair', 'Ergonomic office chair with lumbar support', 199.99, 120.00, 
        (SELECT category_id FROM categories WHERE category_name = 'Furniture'),
        (SELECT supplier_id FROM suppliers WHERE company_name = 'Furniture Plus'), 
        5);

-- Add corresponding stock level
INSERT INTO stock_levels (product_id, quantity_on_hand, quantity_reserved) 
VALUES ((SELECT product_id FROM products WHERE sku = 'FURN-001'), 15, 0);

-- 4. Record a new transaction (stock receipt)
INSERT INTO transactions (product_id, transaction_type, quantity, unit_price, reference_number, notes, created_by)
VALUES ((SELECT product_id FROM products WHERE sku = 'FURN-001'), 'IN', 15, 120.00, 'PO-2024-006', 'Initial furniture stock', 'admin');

-- ============================================================================
-- READ OPERATIONS (SELECT QUERIES)
-- ============================================================================

-- 1. Basic product lookup by SKU
SELECT * FROM products WHERE sku = 'ELEC-001';

-- 2. Get all products in a specific category
SELECT p.sku, p.product_name, p.unit_price, c.category_name
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE c.category_name = 'Electronics'
ORDER BY p.product_name;

-- 3. Find products from a specific supplier
SELECT p.sku, p.product_name, p.unit_price, s.company_name
FROM products p
JOIN suppliers s ON p.supplier_id = s.supplier_id
WHERE s.company_name = 'Tech Solutions Inc'
ORDER BY p.unit_price DESC;

-- 4. Get current inventory status for all products
SELECT 
    p.sku,
    p.product_name,
    sl.quantity_on_hand,
    sl.quantity_reserved,
    (sl.quantity_on_hand - sl.quantity_reserved) as available_quantity,
    p.reorder_level,
    CASE 
        WHEN (sl.quantity_on_hand - sl.quantity_reserved) <= p.reorder_level THEN 'REORDER NEEDED'
        WHEN (sl.quantity_on_hand - sl.quantity_reserved) = 0 THEN 'OUT OF STOCK'
        ELSE 'IN STOCK'
    END as stock_status
FROM products p
LEFT JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE p.is_active = TRUE
ORDER BY stock_status, p.product_name;

-- 5. Find products that need reordering
SELECT 
    p.sku,
    p.product_name,
    sl.quantity_on_hand,
    sl.quantity_reserved,
    (sl.quantity_on_hand - sl.quantity_reserved) as available_quantity,
    p.reorder_level,
    s.company_name as supplier
FROM products p
JOIN suppliers s ON p.supplier_id = s.supplier_id
LEFT JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE p.is_active = TRUE 
  AND (sl.quantity_on_hand - COALESCE(sl.quantity_reserved, 0)) <= p.reorder_level
ORDER BY available_quantity;

-- 6. Get transaction history for a specific product
SELECT 
    t.transaction_date,
    t.transaction_type,
    t.quantity,
    t.unit_price,
    t.total_amount,
    t.reference_number,
    t.notes,
    t.created_by
FROM transactions t
JOIN products p ON t.product_id = p.product_id
WHERE p.sku = 'ELEC-001'
ORDER BY t.transaction_date DESC;

-- 7. Get daily transaction summary
SELECT 
    DATE(transaction_date) as transaction_day,
    transaction_type,
    COUNT(*) as transaction_count,
    SUM(quantity) as total_quantity,
    SUM(total_amount) as total_value
FROM transactions
WHERE transaction_date >= CURRENT_DATE - INTERVAL '7 days'
GROUP BY DATE(transaction_date), transaction_type
ORDER BY transaction_day DESC, transaction_type;

-- 8. Find top-selling products (by quantity)
SELECT 
    p.sku,
    p.product_name,
    SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.quantity ELSE 0 END) as total_sold,
    AVG(CASE WHEN t.transaction_type = 'OUT' THEN t.unit_price ELSE NULL END) as avg_selling_price
FROM products p
LEFT JOIN transactions t ON p.product_id = t.product_id
WHERE t.transaction_date >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY p.product_id, p.sku, p.product_name
HAVING SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.quantity ELSE 0 END) > 0
ORDER BY total_sold DESC
LIMIT 10;

-- 9. Get supplier performance (total purchases and average lead time)
SELECT 
    s.company_name,
    s.contact_person,
    s.email,
    COUNT(DISTINCT p.product_id) as products_supplied,
    COUNT(t.transaction_id) as total_transactions,
    SUM(CASE WHEN t.transaction_type = 'IN' THEN t.total_amount ELSE 0 END) as total_purchase_value
FROM suppliers s
LEFT JOIN products p ON s.supplier_id = p.supplier_id
LEFT JOIN transactions t ON p.product_id = t.product_id
GROUP BY s.supplier_id, s.company_name, s.contact_person, s.email
ORDER BY total_purchase_value DESC;

-- 10. Complex inventory value calculation
SELECT 
    c.category_name,
    COUNT(p.product_id) as product_count,
    SUM(sl.quantity_on_hand * p.cost_price) as inventory_cost_value,
    SUM(sl.quantity_on_hand * p.unit_price) as inventory_retail_value,
    AVG(p.unit_price - p.cost_price) as avg_profit_margin
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
LEFT JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE p.is_active = TRUE
GROUP BY c.category_id, c.category_name
ORDER BY inventory_retail_value DESC;

-- ============================================================================
-- UPDATE OPERATIONS
-- ============================================================================

-- 1. Update product price
UPDATE products 
SET unit_price = 32.99, updated_at = CURRENT_TIMESTAMP
WHERE sku = 'ELEC-001';

-- 2. Update supplier contact information
UPDATE suppliers 
SET email = 'john.smith.new@techsolutions.com', 
    phone = '555-0111',
    updated_at = CURRENT_TIMESTAMP
WHERE company_name = 'Tech Solutions Inc';

-- 3. Adjust stock levels (manual inventory adjustment)
UPDATE stock_levels 
SET quantity_on_hand = 50, 
    last_updated = CURRENT_TIMESTAMP
WHERE product_id = (SELECT product_id FROM products WHERE sku = 'ELEC-001');

-- Record the adjustment transaction
INSERT INTO transactions (product_id, transaction_type, quantity, unit_price, reference_number, notes, created_by)
VALUES (
    (SELECT product_id FROM products WHERE sku = 'ELEC-001'), 
    'ADJUST', 
    50, 
    32.99, 
    'ADJ-2024-002', 
    'Manual count adjustment after price update', 
    'warehouse'
);

-- 4. Update reorder levels for multiple products
UPDATE products 
SET reorder_level = 30, updated_at = CURRENT_TIMESTAMP
WHERE category_id = (SELECT category_id FROM categories WHERE category_name = 'Office Supplies');

-- 5. Reserve inventory for an order
UPDATE stock_levels 
SET quantity_reserved = quantity_reserved + 5, 
    last_updated = CURRENT_TIMESTAMP
WHERE product_id = (SELECT product_id FROM products WHERE sku = 'COMP-001');

-- 6. Batch update category descriptions
UPDATE categories 
SET description = CASE 
    WHEN category_name = 'Electronics' THEN 'Electronic devices, components, and accessories'
    WHEN category_name = 'Tools' THEN 'Professional tools and equipment for technical work'
    WHEN category_name = 'Safety Equipment' THEN 'Safety gear and protective equipment for workplace safety'
    ELSE description
END,
updated_at = CURRENT_TIMESTAMP
WHERE category_name IN ('Electronics', 'Tools', 'Safety Equipment');

-- ============================================================================
-- DELETE OPERATIONS
-- ============================================================================

-- Note: Be very careful with DELETE operations in production!

-- 1. Soft delete a product (mark as inactive instead of deleting)
UPDATE products 
SET is_active = FALSE, updated_at = CURRENT_TIMESTAMP
WHERE sku = 'OFF-004';  -- File Folders

-- 2. Delete old transaction records (older than 1 year)
-- First, let's see what would be deleted (commented out for safety)
/*
SELECT COUNT(*) as records_to_delete
FROM transactions 
WHERE transaction_date < CURRENT_DATE - INTERVAL '1 year';
*/

-- Actual delete (uncomment only when ready)
/*
DELETE FROM transactions 
WHERE transaction_date < CURRENT_DATE - INTERVAL '1 year';
*/

-- 3. Remove a supplier (only if no products reference it)
-- First check if supplier has products
SELECT s.company_name, COUNT(p.product_id) as product_count
FROM suppliers s
LEFT JOIN products p ON s.supplier_id = p.supplier_id
WHERE s.company_name = 'Clean Master Supply'
GROUP BY s.supplier_id, s.company_name;

-- If product_count is 0, safe to delete
/*
DELETE FROM suppliers 
WHERE company_name = 'Clean Master Supply' 
  AND supplier_id NOT IN (SELECT DISTINCT supplier_id FROM products);
*/

-- 4. Remove unreferenced categories
/*
DELETE FROM categories 
WHERE category_id NOT IN (SELECT DISTINCT category_id FROM products);
*/

-- 5. Clean up stock levels for inactive products
DELETE FROM stock_levels 
WHERE product_id IN (
    SELECT product_id FROM products WHERE is_active = FALSE
);

-- ============================================================================
-- ADVANCED QUERIES AND REPORTS
-- ============================================================================

-- 1. Inventory turnover analysis
SELECT 
    p.sku,
    p.product_name,
    sl.quantity_on_hand,
    COALESCE(SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.quantity ELSE 0 END), 0) as total_sold_30_days,
    CASE 
        WHEN sl.quantity_on_hand > 0 THEN 
            COALESCE(SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.quantity ELSE 0 END), 0) / sl.quantity_on_hand
        ELSE NULL 
    END as turnover_ratio
FROM products p
LEFT JOIN stock_levels sl ON p.product_id = sl.product_id
LEFT JOIN transactions t ON p.product_id = t.product_id 
    AND t.transaction_date >= CURRENT_DATE - INTERVAL '30 days'
WHERE p.is_active = TRUE
GROUP BY p.product_id, p.sku, p.product_name, sl.quantity_on_hand
ORDER BY turnover_ratio DESC NULLS LAST;

-- 2. Profit margin analysis
SELECT 
    c.category_name,
    AVG(p.unit_price - p.cost_price) as avg_profit_per_unit,
    AVG(((p.unit_price - p.cost_price) / p.unit_price) * 100) as avg_profit_margin_percent,
    COUNT(p.product_id) as product_count
FROM categories c
JOIN products p ON c.category_id = p.category_id
WHERE p.is_active = TRUE
GROUP BY c.category_id, c.category_name
ORDER BY avg_profit_margin_percent DESC;

-- 3. Stock alerts and recommendations
SELECT 
    'LOW_STOCK' as alert_type,
    p.sku,
    p.product_name,
    sl.quantity_on_hand,
    p.reorder_level,
    s.company_name as supplier,
    s.email as supplier_email
FROM products p
JOIN suppliers s ON p.supplier_id = s.supplier_id
LEFT JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE p.is_active = TRUE 
  AND (sl.quantity_on_hand - COALESCE(sl.quantity_reserved, 0)) <= p.reorder_level

UNION ALL

SELECT 
    'OVERSTOCKED' as alert_type,
    p.sku,
    p.product_name,
    sl.quantity_on_hand,
    p.reorder_level,
    s.company_name as supplier,
    s.email as supplier_email
FROM products p
JOIN suppliers s ON p.supplier_id = s.supplier_id
LEFT JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE p.is_active = TRUE 
  AND sl.quantity_on_hand > (p.reorder_level * 5)  -- More than 5x reorder level

ORDER BY alert_type, product_name;
