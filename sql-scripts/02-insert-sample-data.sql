-- Sample Data Insertion Script
-- Database: inventory_system
-- Author: George Olwal
-- Date: September 2025
-- Description: Insert sample data for testing and development

-- Clear existing data (for testing)
DELETE FROM transactions;
DELETE FROM stock_levels;
DELETE FROM products;
DELETE FROM suppliers;
DELETE FROM categories;

-- Reset sequences
ALTER SEQUENCE categories_category_id_seq RESTART WITH 1;
ALTER SEQUENCE suppliers_supplier_id_seq RESTART WITH 1;
ALTER SEQUENCE products_product_id_seq RESTART WITH 1;
ALTER SEQUENCE stock_levels_stock_id_seq RESTART WITH 1;
ALTER SEQUENCE transactions_transaction_id_seq RESTART WITH 1;

-- Insert Categories
INSERT INTO categories (category_name, description) VALUES
('Electronics', 'Electronic devices and components'),
('Office Supplies', 'Office equipment and supplies'),
('Tools', 'Hardware tools and equipment'),
('Safety Equipment', 'Safety gear and protective equipment'),
('Cleaning Supplies', 'Cleaning and maintenance supplies'),
('Computer Hardware', 'Computer components and peripherals'),
('Networking', 'Network equipment and cables'),
('Software', 'Software licenses and applications');

-- Insert Suppliers
INSERT INTO suppliers (company_name, contact_person, email, phone, address, city, state, zip_code, country) VALUES
('Tech Solutions Inc', 'John Smith', 'john.smith@techsolutions.com', '555-0101', '123 Tech Drive', 'San Jose', 'CA', '95101', 'USA'),
('Office Pro Supply', 'Sarah Johnson', 'sarah.j@officepro.com', '555-0102', '456 Business Blvd', 'Austin', 'TX', '73301', 'USA'),
('Industrial Tools Corp', 'Mike Wilson', 'mike.wilson@industrialtools.com', '555-0103', '789 Industrial Way', 'Detroit', 'MI', '48201', 'USA'),
('Safety First Ltd', 'Lisa Brown', 'lisa.brown@safetyfirst.com', '555-0104', '321 Safety Street', 'Phoenix', 'AZ', '85001', 'USA'),
('Clean Master Supply', 'David Lee', 'david.lee@cleanmaster.com', '555-0105', '654 Clean Avenue', 'Portland', 'OR', '97201', 'USA'),
('Computer World', 'Jennifer Davis', 'j.davis@computerworld.com', '555-0106', '987 Computer Lane', 'Seattle', 'WA', '98101', 'USA'),
('Network Solutions', 'Robert Taylor', 'r.taylor@netsolutions.com', '555-0107', '147 Network Drive', 'Denver', 'CO', '80201', 'USA'),
('Software Distributors', 'Amanda White', 'a.white@softdist.com', '555-0108', '258 Software Plaza', 'Boston', 'MA', '02101', 'USA');

-- Insert Products
INSERT INTO products (sku, product_name, description, unit_price, cost_price, category_id, supplier_id, reorder_level) VALUES
-- Electronics
('ELEC-001', 'Wireless Mouse', 'Ergonomic wireless optical mouse', 29.99, 15.50, 1, 1, 25),
('ELEC-002', 'USB-C Hub', '7-in-1 USB-C hub with HDMI', 79.99, 45.00, 1, 1, 15),
('ELEC-003', 'Bluetooth Headphones', 'Noise-canceling wireless headphones', 149.99, 85.00, 1, 1, 10),
('ELEC-004', 'Portable Charger', '20000mAh power bank with fast charging', 39.99, 22.00, 1, 6, 20),

-- Office Supplies
('OFF-001', 'Printer Paper', 'A4 white copy paper, 500 sheets', 12.99, 8.50, 2, 2, 50),
('OFF-002', 'Ballpoint Pens', 'Blue ink ballpoint pens, pack of 12', 8.99, 4.25, 2, 2, 100),
('OFF-003', 'Sticky Notes', 'Yellow sticky notes, 3x3 inches', 5.99, 3.00, 2, 2, 75),
('OFF-004', 'File Folders', 'Manila file folders, letter size, pack of 25', 15.99, 9.50, 2, 2, 40),

-- Tools
('TOOL-001', 'Screwdriver Set', 'Precision screwdriver set, 15 pieces', 24.99, 14.00, 3, 3, 20),
('TOOL-002', 'Digital Multimeter', 'Digital multimeter with LCD display', 45.99, 28.00, 3, 3, 10),
('TOOL-003', 'Wire Strippers', 'Professional wire stripping tool', 19.99, 12.50, 3, 3, 15),
('TOOL-004', 'Soldering Iron', '60W soldering iron with stand', 34.99, 21.00, 3, 3, 8),

-- Safety Equipment
('SAFE-001', 'Safety Glasses', 'Clear safety glasses with side shields', 12.99, 7.50, 4, 4, 30),
('SAFE-002', 'Hard Hat', 'White construction hard hat', 18.99, 11.00, 4, 4, 25),
('SAFE-003', 'Work Gloves', 'Cut-resistant work gloves, size L', 16.99, 9.50, 4, 4, 35),
('SAFE-004', 'First Aid Kit', 'Complete first aid kit, 50 pieces', 29.99, 18.00, 4, 4, 15),

-- Computer Hardware
('COMP-001', 'SSD Drive', '1TB SATA SSD, 2.5 inch', 129.99, 75.00, 6, 6, 12),
('COMP-002', 'RAM Module', '16GB DDR4 3200MHz memory', 89.99, 55.00, 6, 6, 18),
('COMP-003', 'Graphics Card', 'Mid-range graphics card, 8GB', 399.99, 280.00, 6, 6, 5),
('COMP-004', 'Motherboard', 'ATX motherboard with WiFi', 179.99, 120.00, 6, 6, 8),

-- Networking
('NET-001', 'Ethernet Cable', 'Cat6 Ethernet cable, 25ft', 15.99, 8.50, 7, 7, 40),
('NET-002', 'WiFi Router', 'Dual-band wireless router, AC1200', 79.99, 50.00, 7, 7, 12),
('NET-003', 'Network Switch', '8-port gigabit network switch', 45.99, 28.00, 7, 7, 15),
('NET-004', 'Access Point', 'Wireless access point, enterprise grade', 149.99, 95.00, 7, 7, 8);

-- Insert Stock Levels
INSERT INTO stock_levels (product_id, quantity_on_hand, quantity_reserved) VALUES
(1, 45, 5),   -- Wireless Mouse
(2, 28, 3),   -- USB-C Hub
(3, 15, 2),   -- Bluetooth Headphones
(4, 32, 4),   -- Portable Charger
(5, 120, 10), -- Printer Paper
(6, 200, 15), -- Ballpoint Pens
(7, 85, 8),   -- Sticky Notes
(8, 60, 5),   -- File Folders
(9, 35, 3),   -- Screwdriver Set
(10, 18, 2),  -- Digital Multimeter
(11, 25, 1),  -- Wire Strippers
(12, 12, 0),  -- Soldering Iron
(13, 45, 5),  -- Safety Glasses
(14, 30, 2),  -- Hard Hat
(15, 50, 4),  -- Work Gloves
(16, 22, 1),  -- First Aid Kit
(17, 20, 2),  -- SSD Drive
(18, 25, 3),  -- RAM Module
(19, 8, 1),   -- Graphics Card
(20, 12, 0),  -- Motherboard
(21, 65, 5),  -- Ethernet Cable
(22, 18, 2),  -- WiFi Router
(23, 22, 1),  -- Network Switch
(24, 10, 0);  -- Access Point

-- Insert Sample Transactions (Recent Activity)
INSERT INTO transactions (product_id, transaction_type, quantity, unit_price, reference_number, notes, transaction_date, created_by) VALUES
-- Recent stock receipts
(1, 'IN', 50, 15.50, 'PO-2024-001', 'Initial stock receipt', '2024-09-01 10:00:00', 'admin'),
(2, 'IN', 30, 45.00, 'PO-2024-001', 'Initial stock receipt', '2024-09-01 10:05:00', 'admin'),
(3, 'IN', 20, 85.00, 'PO-2024-002', 'Monthly restock', '2024-09-02 14:30:00', 'admin'),
(5, 'IN', 150, 8.50, 'PO-2024-003', 'Bulk paper order', '2024-09-03 09:15:00', 'admin'),

-- Recent sales/outbound transactions
(1, 'OUT', 5, 29.99, 'SO-2024-001', 'Customer order fulfillment', '2024-09-10 11:20:00', 'sales_team'),
(2, 'OUT', 2, 79.99, 'SO-2024-002', 'Customer order fulfillment', '2024-09-10 11:25:00', 'sales_team'),
(5, 'OUT', 30, 12.99, 'SO-2024-003', 'Office supply order', '2024-09-11 15:45:00', 'sales_team'),
(6, 'OUT', 24, 8.99, 'SO-2024-003', 'Office supply order', '2024-09-11 15:45:00', 'sales_team'),

-- Inventory adjustments
(3, 'ADJUST', 17, 85.00, 'ADJ-2024-001', 'Physical count adjustment', '2024-09-12 16:00:00', 'warehouse'),
(9, 'ADJUST', 38, 14.00, 'ADJ-2024-001', 'Physical count adjustment', '2024-09-12 16:05:00', 'warehouse'),

-- Additional recent transactions
(17, 'IN', 25, 75.00, 'PO-2024-004', 'Computer hardware restock', '2024-09-13 10:30:00', 'admin'),
(18, 'IN', 30, 55.00, 'PO-2024-004', 'Computer hardware restock', '2024-09-13 10:35:00', 'admin'),
(19, 'IN', 10, 280.00, 'PO-2024-005', 'Graphics card shipment', '2024-09-14 13:20:00', 'admin'),
(21, 'OUT', 15, 15.99, 'SO-2024-004', 'Network setup project', '2024-09-15 14:10:00', 'projects'),
(22, 'OUT', 3, 79.99, 'SO-2024-004', 'Network setup project', '2024-09-15 14:15:00', 'projects');

-- Display summary of inserted data
SELECT 'Categories' as table_name, COUNT(*) as record_count FROM categories
UNION ALL
SELECT 'Suppliers', COUNT(*) FROM suppliers
UNION ALL
SELECT 'Products', COUNT(*) FROM products
UNION ALL
SELECT 'Stock Levels', COUNT(*) FROM stock_levels
UNION ALL
SELECT 'Transactions', COUNT(*) FROM transactions
ORDER BY table_name;
