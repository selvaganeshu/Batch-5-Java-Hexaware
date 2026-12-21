USE retail_inventory_db;

-- Table details
SHOW TABLES;
DESCRIBE products;
DESCRIBE inventory;

-- Row count
SELECT 'categories' AS table_name, COUNT(*) AS total FROM categories
UNION ALL
SELECT 'suppliers', COUNT(*) FROM suppliers
UNION ALL
SELECT 'warehouses', COUNT(*) FROM warehouses
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'inventory', COUNT(*) FROM inventory;

-- 4 Failing Inserts (run one by one)
INSERT INTO products VALUES ('SKU-101', 'Laptop Copy', 1, 1, 10);
INSERT INTO products VALUES ('SKU-999', 'Ghost Item', 999, 1, 10);
INSERT INTO inventory VALUES ('SKU-101', 2, -5);
INSERT INTO suppliers (supplier_name, supplier_phone)
VALUES (NULL, '9999999999');

-- UPDATE supplier phone (Before / After)
SELECT * FROM suppliers WHERE supplier_id = 1;

UPDATE suppliers
SET supplier_phone = '9876599999'
WHERE supplier_id = 1;

SELECT * FROM suppliers WHERE supplier_id = 1;

-- DELETE discontinued SKU (child first, then parent)
SELECT * FROM products WHERE sku = 'SKU-110';

DELETE FROM inventory WHERE sku = 'SKU-110';
DELETE FROM products WHERE sku = 'SKU-110';

SELECT * FROM products WHERE sku = 'SKU-110';

-- System databases and table information
SHOW DATABASES;

SELECT table_name, engine, table_rows
FROM information_schema.tables
WHERE table_schema = 'retail_inventory_db';
