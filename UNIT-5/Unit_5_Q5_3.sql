-- Name: Shaumadeep Jana
-- Roll Number / ERP: ERP-RU-25-11341
-- Unit Number: 5
-- Question Number: 5.3
-- Practical Title: Database Backup, Recovery & Relational-to-NoSQL Mapping
--
-- Run this file while connected to the default "postgres" database.
-- CREATE DATABASE cannot run inside a transaction block.

SELECT 'If the database does not exist, create it with: CREATE DATABASE dbms_ecommerce_backup_demo;'
AS setup_instruction;

-- After creating the database, connect to dbms_ecommerce_backup_demo
-- and execute the remaining statements below.

CREATE TABLE IF NOT EXISTS Customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS Orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES Customer(customer_id),
    order_date DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS Order_Item (
    order_item_id INT PRIMARY KEY,
    order_id INT NOT NULL REFERENCES Orders(order_id),
    product_id INT NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);

INSERT INTO Customer VALUES
(1, 'Aarav Sharma', 'aarav@example.com'),
(2, 'Diya Sen', 'diya@example.com')
ON CONFLICT (customer_id) DO NOTHING;

INSERT INTO Orders VALUES
(1001, 1, '2026-12-01'),
(1002, 2, '2026-12-02')
ON CONFLICT (order_id) DO NOTHING;

INSERT INTO Order_Item VALUES
(1, 1001, 501, 'Keyboard', 1, 1200.00),
(2, 1001, 502, 'Mouse', 2, 600.00),
(3, 1002, 503, 'Monitor', 1, 9000.00)
ON CONFLICT (order_item_id) DO NOTHING;

-- Record counts to compare before backup and after restoration.
SELECT 'Customer' AS table_name, COUNT(*) AS record_count FROM Customer
UNION ALL
SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL
SELECT 'Order_Item', COUNT(*) FROM Order_Item;

SELECT o.order_id, o.order_date, c.customer_name,
       oi.product_name, oi.quantity, oi.unit_price,
       oi.quantity * oi.unit_price AS line_total
FROM Orders o
JOIN Customer c ON c.customer_id = o.customer_id
JOIN Order_Item oi ON oi.order_id = o.order_id
ORDER BY o.order_id, oi.order_item_id;
