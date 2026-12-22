-- Name: Shaumadeep Jana
-- Roll Number / ERP: ERP-RU-25-11341
-- Unit Number: 4
-- Question Number: 4.2
-- Practical Title: Normalization Case Study: 1NF to BCNF

DROP TABLE IF EXISTS Order_Item, Orders, Product, Customer CASCADE;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    customer_city VARCHAR(80) NOT NULL
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id INT NOT NULL REFERENCES Customer(customer_id)
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);

CREATE TABLE Order_Item (
    order_id INT NOT NULL REFERENCES Orders(order_id),
    product_id INT NOT NULL REFERENCES Product(product_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO Customer VALUES
(1,'Aarav Sharma','Kolkata'),
(2,'Diya Sen','Delhi');

INSERT INTO Orders VALUES
(1001,'2026-12-01',1),
(1002,'2026-12-02',2);

INSERT INTO Product VALUES
(501,'Keyboard',1200.00),
(502,'Mouse',600.00),
(503,'Monitor',9000.00);

INSERT INTO Order_Item VALUES
(1001,501,1), (1001,502,2), (1002,503,1);

-- Reconstructed order details after normalization.
SELECT o.order_id, o.order_date, c.customer_name, c.customer_city,
       p.product_name, p.unit_price, oi.quantity,
       (p.unit_price * oi.quantity) AS line_total
FROM Orders o
JOIN Customer c ON c.customer_id = o.customer_id
JOIN Order_Item oi ON oi.order_id = o.order_id
JOIN Product p ON p.product_id = oi.product_id
ORDER BY o.order_id, p.product_id;

-- Verify primary-key uniqueness of each order-product pair.
SELECT order_id, product_id, COUNT(*)
FROM Order_Item
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;
