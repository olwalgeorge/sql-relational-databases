-- Advanced SQL Queries and Analytics
-- Database: inventory_system
-- Author: George Olwal
-- Date: September 2025
-- Description: Complex queries demonstrating advanced SQL concepts including joins, subqueries, CTEs, and window functions

-- ============================================================================
-- COMMON TABLE EXPRESSIONS (CTEs)
-- ============================================================================

-- 1. Recursive CTE for category hierarchy (if we had parent categories)
WITH RECURSIVE category_hierarchy AS (
    -- Base case: top-level categories
    SELECT category_id, category_name, description, 0 as level
    FROM categories
    
    -- Note: This is a simple example. In a real hierarchy, we'd have parent_category_id
    -- UNION ALL
    -- SELECT c.category_id, c.category_name, c.description, ch.level + 1
    -- FROM categories c
    -- JOIN category_hierarchy ch ON c.parent_category_id = ch.category_id
)
SELECT * FROM category_hierarchy;

-- 2. Monthly sales analysis using CTE
WITH monthly_sales AS (
    SELECT 
        DATE_TRUNC('month', t.transaction_date) as month,
        p.product_id,
        p.sku,
        p.product_name,
        SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.quantity ELSE 0 END) as units_sold,
        SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.total_amount ELSE 0 END) as revenue
    FROM transactions t
    JOIN products p ON t.product_id = p.product_id
    WHERE t.transaction_date >= CURRENT_DATE - INTERVAL '6 months'
    GROUP BY DATE_TRUNC('month', t.transaction_date), p.product_id, p.sku, p.product_name
),
ranked_products AS (
    SELECT 
        month,
        sku,
        product_name,
        units_sold,
        revenue,
        ROW_NUMBER() OVER (PARTITION BY month ORDER BY revenue DESC) as revenue_rank
    FROM monthly_sales
    WHERE units_sold > 0
)
SELECT 
    TO_CHAR(month, 'YYYY-MM') as month,
    sku,
    product_name,
    units_sold,
    revenue,
    revenue_rank
FROM ranked_products
WHERE revenue_rank <= 5  -- Top 5 products by revenue each month
ORDER BY month DESC, revenue_rank;

-- ============================================================================
-- WINDOW FUNCTIONS
-- ============================================================================

-- 3. Running total of inventory value
SELECT 
    p.sku,
    p.product_name,
    sl.quantity_on_hand,
    p.cost_price,
    (sl.quantity_on_hand * p.cost_price) as inventory_value,
    SUM(sl.quantity_on_hand * p.cost_price) OVER (ORDER BY p.sku) as running_total_value,
    AVG(sl.quantity_on_hand * p.cost_price) OVER () as avg_inventory_value,
    RANK() OVER (ORDER BY (sl.quantity_on_hand * p.cost_price) DESC) as value_rank
FROM products p
JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE p.is_active = TRUE
ORDER BY p.sku;

-- 4. Transaction trends with moving averages
SELECT 
    DATE(t.transaction_date) as transaction_date,
    COUNT(*) as daily_transactions,
    SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.total_amount ELSE 0 END) as daily_sales,
    AVG(COUNT(*)) OVER (
        ORDER BY DATE(t.transaction_date) 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) as seven_day_avg_transactions,
    AVG(SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.total_amount ELSE 0 END)) OVER (
        ORDER BY DATE(t.transaction_date) 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) as seven_day_avg_sales
FROM transactions t
WHERE t.transaction_date >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY DATE(t.transaction_date)
ORDER BY transaction_date;

-- ============================================================================
-- ADVANCED JOINS AND SUBQUERIES
-- ============================================================================

-- 5. Products with above-average profit margins
SELECT 
    p.sku,
    p.product_name,
    p.unit_price,
    p.cost_price,
    (p.unit_price - p.cost_price) as profit_per_unit,
    ((p.unit_price - p.cost_price) / p.unit_price * 100) as profit_margin_percent,
    c.category_name
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE (p.unit_price - p.cost_price) / p.unit_price > (
    SELECT AVG((unit_price - cost_price) / unit_price)
    FROM products
    WHERE is_active = TRUE
)
ORDER BY profit_margin_percent DESC;

-- 6. Suppliers with their most and least profitable products
SELECT 
    s.company_name,
    s.email,
    max_profit.product_name as most_profitable_product,
    max_profit.profit_margin as max_profit_margin,
    min_profit.product_name as least_profitable_product,
    min_profit.profit_margin as min_profit_margin
FROM suppliers s
JOIN (
    SELECT 
        supplier_id,
        product_name,
        ((unit_price - cost_price) / unit_price * 100) as profit_margin,
        ROW_NUMBER() OVER (PARTITION BY supplier_id ORDER BY ((unit_price - cost_price) / unit_price) DESC) as rn
    FROM products
    WHERE is_active = TRUE
) max_profit ON s.supplier_id = max_profit.supplier_id AND max_profit.rn = 1
JOIN (
    SELECT 
        supplier_id,
        product_name,
        ((unit_price - cost_price) / unit_price * 100) as profit_margin,
        ROW_NUMBER() OVER (PARTITION BY supplier_id ORDER BY ((unit_price - cost_price) / unit_price) ASC) as rn
    FROM products
    WHERE is_active = TRUE
) min_profit ON s.supplier_id = min_profit.supplier_id AND min_profit.rn = 1
ORDER BY s.company_name;

-- ============================================================================
-- ANALYTICAL FUNCTIONS AND AGGREGATIONS
-- ============================================================================

-- 7. Inventory ABC Analysis (classify products by value)
WITH inventory_analysis AS (
    SELECT 
        p.sku,
        p.product_name,
        sl.quantity_on_hand,
        p.cost_price,
        (sl.quantity_on_hand * p.cost_price) as inventory_value,
        SUM(sl.quantity_on_hand * p.cost_price) OVER () as total_inventory_value
    FROM products p
    JOIN stock_levels sl ON p.product_id = sl.product_id
    WHERE p.is_active = TRUE
),
ranked_inventory AS (
    SELECT 
        *,
        (inventory_value / total_inventory_value * 100) as value_percentage,
        SUM(inventory_value / total_inventory_value * 100) OVER (ORDER BY inventory_value DESC) as cumulative_percentage
    FROM inventory_analysis
)
SELECT 
    sku,
    product_name,
    quantity_on_hand,
    inventory_value,
    value_percentage,
    cumulative_percentage,
    CASE 
        WHEN cumulative_percentage <= 70 THEN 'A'
        WHEN cumulative_percentage <= 90 THEN 'B'
        ELSE 'C'
    END as abc_classification
FROM ranked_inventory
ORDER BY inventory_value DESC;

-- 8. Seasonal analysis (if we had more historical data)
SELECT 
    EXTRACT(QUARTER FROM t.transaction_date) as quarter,
    EXTRACT(MONTH FROM t.transaction_date) as month,
    c.category_name,
    COUNT(t.transaction_id) as transaction_count,
    SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.quantity ELSE 0 END) as units_sold,
    SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.total_amount ELSE 0 END) as revenue,
    AVG(CASE WHEN t.transaction_type = 'OUT' THEN t.unit_price ELSE NULL END) as avg_selling_price
FROM transactions t
JOIN products p ON t.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
WHERE t.transaction_date >= CURRENT_DATE - INTERVAL '1 year'
GROUP BY EXTRACT(QUARTER FROM t.transaction_date), EXTRACT(MONTH FROM t.transaction_date), c.category_name
ORDER BY quarter, month, revenue DESC;

-- ============================================================================
-- COMPLEX BUSINESS LOGIC QUERIES
-- ============================================================================

-- 9. Dead stock analysis (products with no movement in last 90 days)
SELECT 
    p.sku,
    p.product_name,
    c.category_name,
    sl.quantity_on_hand,
    (sl.quantity_on_hand * p.cost_price) as tied_up_capital,
    p.created_at,
    last_transaction.last_activity_date,
    CURRENT_DATE - last_transaction.last_activity_date as days_since_last_activity
FROM products p
JOIN categories c ON p.category_id = c.category_id
JOIN stock_levels sl ON p.product_id = sl.product_id
LEFT JOIN (
    SELECT 
        product_id,
        MAX(transaction_date) as last_activity_date
    FROM transactions
    GROUP BY product_id
) last_transaction ON p.product_id = last_transaction.product_id
WHERE p.is_active = TRUE
  AND sl.quantity_on_hand > 0
  AND (last_transaction.last_activity_date IS NULL OR 
       last_transaction.last_activity_date < CURRENT_DATE - INTERVAL '90 days')
ORDER BY tied_up_capital DESC;

-- 10. Supplier performance scorecard
SELECT 
    s.company_name,
    s.contact_person,
    s.email,
    COUNT(DISTINCT p.product_id) as products_supplied,
    COUNT(CASE WHEN t.transaction_type = 'IN' THEN 1 END) as delivery_count,
    SUM(CASE WHEN t.transaction_type = 'IN' THEN t.total_amount ELSE 0 END) as total_purchase_value,
    AVG(CASE WHEN t.transaction_type = 'IN' THEN t.unit_price ELSE NULL END) as avg_purchase_price,
    AVG(p.unit_price - p.cost_price) as avg_profit_margin,
    -- Quality metrics (based on returns/adjustments)
    COUNT(CASE WHEN t.transaction_type = 'ADJUST' AND t.quantity < 0 THEN 1 END) as negative_adjustments,
    -- Calculate a simple performance score
    (
        -- Delivery reliability (normalized)
        CASE WHEN COUNT(CASE WHEN t.transaction_type = 'IN' THEN 1 END) > 0 THEN 1 ELSE 0 END * 30 +
        -- Profit margin contribution (normalized to 0-40 scale)
        LEAST(AVG(p.unit_price - p.cost_price) / NULLIF(AVG(p.cost_price), 0) * 40, 40) +
        -- Quality score (penalties for adjustments)
        GREATEST(30 - COUNT(CASE WHEN t.transaction_type = 'ADJUST' AND t.quantity < 0 THEN 1 END) * 5, 0)
    ) as performance_score
FROM suppliers s
LEFT JOIN products p ON s.supplier_id = p.supplier_id
LEFT JOIN transactions t ON p.product_id = t.product_id
WHERE s.supplier_id IN (SELECT DISTINCT supplier_id FROM products WHERE is_active = TRUE)
GROUP BY s.supplier_id, s.company_name, s.contact_person, s.email
ORDER BY performance_score DESC;

-- ============================================================================
-- DATA QUALITY AND VALIDATION QUERIES
-- ============================================================================

-- 11. Data consistency checks
SELECT 
    'Products without stock levels' as check_type,
    COUNT(*) as count
FROM products p
LEFT JOIN stock_levels sl ON p.product_id = sl.product_id
WHERE p.is_active = TRUE AND sl.product_id IS NULL

UNION ALL

SELECT 
    'Stock levels with negative quantities' as check_type,
    COUNT(*) as count
FROM stock_levels
WHERE quantity_on_hand < 0 OR quantity_reserved < 0

UNION ALL

SELECT 
    'Products with invalid prices' as check_type,
    COUNT(*) as count
FROM products
WHERE unit_price <= 0 OR cost_price <= 0 OR cost_price > unit_price

UNION ALL

SELECT 
    'Transactions without valid products' as check_type,
    COUNT(*) as count
FROM transactions t
LEFT JOIN products p ON t.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT 
    'Reserved quantity exceeds on-hand' as check_type,
    COUNT(*) as count
FROM stock_levels
WHERE quantity_reserved > quantity_on_hand;

-- 12. Generate reorder suggestions
WITH reorder_analysis AS (
    SELECT 
        p.sku,
        p.product_name,
        sl.quantity_on_hand,
        sl.quantity_reserved,
        (sl.quantity_on_hand - sl.quantity_reserved) as available_quantity,
        p.reorder_level,
        -- Calculate average monthly consumption
        COALESCE(
            (SELECT AVG(monthly_out) 
             FROM (
                 SELECT SUM(CASE WHEN transaction_type = 'OUT' THEN quantity ELSE 0 END) as monthly_out
                 FROM transactions 
                 WHERE product_id = p.product_id 
                   AND transaction_date >= CURRENT_DATE - INTERVAL '6 months'
                 GROUP BY DATE_TRUNC('month', transaction_date)
             ) monthly_consumption
            ), 0
        ) as avg_monthly_consumption,
        s.company_name as supplier,
        s.email as supplier_email
    FROM products p
    JOIN suppliers s ON p.supplier_id = s.supplier_id
    LEFT JOIN stock_levels sl ON p.product_id = sl.product_id
    WHERE p.is_active = TRUE
)
SELECT 
    sku,
    product_name,
    available_quantity,
    reorder_level,
    avg_monthly_consumption,
    supplier,
    supplier_email,
    -- Suggest order quantity (3 months supply or minimum reorder level * 2)
    GREATEST(
        CEILING(avg_monthly_consumption * 3), 
        reorder_level * 2,
        10  -- Minimum order quantity
    ) as suggested_order_quantity,
    -- Estimated days until stockout
    CASE 
        WHEN avg_monthly_consumption > 0 THEN 
            CEILING((available_quantity / avg_monthly_consumption) * 30)
        ELSE NULL 
    END as estimated_days_until_stockout
FROM reorder_analysis
WHERE available_quantity <= reorder_level
ORDER BY estimated_days_until_stockout NULLS LAST, available_quantity;

-- ============================================================================
-- FINANCIAL REPORTING QUERIES
-- ============================================================================

-- 13. Monthly P&L by product category
SELECT 
    TO_CHAR(DATE_TRUNC('month', t.transaction_date), 'YYYY-MM') as month,
    c.category_name,
    SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.total_amount ELSE 0 END) as revenue,
    SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.quantity * p.cost_price ELSE 0 END) as cost_of_goods_sold,
    SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.total_amount ELSE 0 END) - 
    SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.quantity * p.cost_price ELSE 0 END) as gross_profit,
    CASE 
        WHEN SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.total_amount ELSE 0 END) > 0 THEN
            ((SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.total_amount ELSE 0 END) - 
              SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.quantity * p.cost_price ELSE 0 END)) /
             SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.total_amount ELSE 0 END) * 100)
        ELSE 0
    END as gross_margin_percentage
FROM transactions t
JOIN products p ON t.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
WHERE t.transaction_date >= CURRENT_DATE - INTERVAL '12 months'
GROUP BY DATE_TRUNC('month', t.transaction_date), c.category_name
HAVING SUM(CASE WHEN t.transaction_type = 'OUT' THEN t.total_amount ELSE 0 END) > 0
ORDER BY month DESC, gross_profit DESC;
