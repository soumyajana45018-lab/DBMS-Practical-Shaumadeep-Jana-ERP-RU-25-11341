-- Name: Shaumadeep Jana
-- Roll Number / ERP: ERP-RU-25-11341
-- Unit Number: 3
-- Question Number: 3.2
-- Practical Title: Retail Analytics Using Joins, Subqueries & Aggregates

DROP TABLE IF EXISTS Order_Item, Orders, Product, Customer CASCADE;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(80)
);
CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(60) NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);
CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES Customer(customer_id),
    order_date DATE NOT NULL
);
CREATE TABLE Order_Item (
    order_item_id INT PRIMARY KEY,
    order_id INT NOT NULL REFERENCES Orders(order_id) ON DELETE CASCADE,
    product_id INT NOT NULL REFERENCES Product(product_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);

INSERT INTO Customer VALUES
(1,'Aarav Sharma','Kolkata'), (2,'Diya Sen','Delhi'),
(3,'Rohan Das','Mumbai'), (4,'Isha Roy','Kolkata'),
(5,'Kabir Singh','Pune');

INSERT INTO Product VALUES
(101,'Keyboard','Electronics',1200),
(102,'Mouse','Electronics',600),
(103,'Notebook','Stationery',80),
(104,'Pen Pack','Stationery',50),
(105,'Monitor','Electronics',9000),
(106,'Desk Lamp','Home',750);

INSERT INTO Orders VALUES
(1001,1,'2026-01-10'), (1002,2,'2026-01-15'),
(1003,1,'2026-02-05'), (1004,3,'2026-02-20'),
(1005,4,'2026-03-02'), (1006,5,'2026-03-11');

INSERT INTO Order_Item VALUES
(1,1001,101,1,1200), (2,1001,102,2,600),
(3,1002,103,5,80), (4,1002,104,2,50),
(5,1003,105,1,9000), (6,1003,103,3,80),
(7,1004,102,1,600), (8,1004,104,5,50),
(9,1005,101,2,1200), (10,1006,106,1,750);

-- 1. Customer-wise order totals (LEFT JOIN includes customers with no orders).
SELECT c.customer_id, c.customer_name,
       COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_spent
FROM Customer c
LEFT JOIN Orders o ON o.customer_id = c.customer_id
LEFT JOIN Order_Item oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;

-- 2. Products never ordered (correlated NOT EXISTS).
SELECT p.product_id, p.product_name
FROM Product p
WHERE NOT EXISTS (
    SELECT 1 FROM Order_Item oi WHERE oi.product_id = p.product_id
);

-- 3. Highest-value order.
SELECT o.order_id, c.customer_name,
       SUM(oi.quantity * oi.unit_price) AS order_value
FROM Orders o
JOIN Customer c ON c.customer_id = o.customer_id
JOIN Order_Item oi ON oi.order_id = o.order_id
GROUP BY o.order_id, c.customer_name
ORDER BY order_value DESC
LIMIT 1;

-- 4. Monthly revenue.
SELECT DATE_TRUNC('month', o.order_date)::DATE AS revenue_month,
       SUM(oi.quantity * oi.unit_price) AS monthly_revenue
FROM Orders o
JOIN Order_Item oi ON oi.order_id = o.order_id
GROUP BY DATE_TRUNC('month', o.order_date)
ORDER BY revenue_month;

-- 5. Category-wise sales.
SELECT p.category, SUM(oi.quantity * oi.unit_price) AS category_sales
FROM Product p
JOIN Order_Item oi ON oi.product_id = p.product_id
GROUP BY p.category
HAVING SUM(oi.quantity * oi.unit_price) > 0
ORDER BY category_sales DESC;

-- 6. Customers spending above the average customer spending.
WITH customer_spending AS (
    SELECT c.customer_id, c.customer_name,
           COALESCE(SUM(oi.quantity * oi.unit_price), 0) AS total_spent
    FROM Customer c
    LEFT JOIN Orders o ON o.customer_id = c.customer_id
    LEFT JOIN Order_Item oi ON oi.order_id = o.order_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT customer_id, customer_name, total_spent
FROM customer_spending
WHERE total_spent > (SELECT AVG(total_spent) FROM customer_spending)
ORDER BY total_spent DESC;
