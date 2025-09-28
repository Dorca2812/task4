-- Task 4: PostgreSQL SQL for Data Analysis
-- Author: Your Name
-- Run this file using: psql -U <username> -d <database> -f task4_solution.sql

-- ==============================
-- CLEANUP (SAFE TO RE-RUN)
-- ==============================
DROP MATERIALIZED VIEW IF EXISTS mv_monthly_sales;
DROP VIEW IF EXISTS v_order_summary;
DROP TABLE IF EXISTS order_items, orders, products, categories, customers;

-- ==============================
-- SCHEMA CREATION
-- ==============================
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    customer_name TEXT NOT NULL,
    email TEXT,
    city TEXT,
    state TEXT,
    signup_date DATE
);

CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name TEXT NOT NULL
);

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    product_name TEXT NOT NULL,
    category_id INT REFERENCES categories(category_id),
    price NUMERIC(10,2),
    cost NUMERIC(10,2)
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date DATE,
    ship_mode TEXT,
    order_status TEXT
);

CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES products(product_id),
    quantity INT,
    discount NUMERIC(5,2) DEFAULT 0,
    sales NUMERIC(12,2),
    profit NUMERIC(12,2)
);

-- ==============================
-- SAMPLE DATA
-- ==============================
INSERT INTO customers (customer_name, email, city, state, signup_date) VALUES
('Alice', 'alice@example.com','Mumbai','MH','2020-06-10'),
('Bob', 'bob@example.com','Bengaluru','KA','2019-11-02'),
('Carol', 'carol@example.com','Chennai','TN','2021-01-15'),
('Dave', 'dave@example.com','Pune','MH','2020-12-20'),
('Eve', 'eve@example.com','Delhi','DL','2018-08-09');

INSERT INTO categories (category_name) VALUES
('Furniture'), ('Office Supplies'), ('Technology');

INSERT INTO products (product_name, category_id, price, cost) VALUES
('Desk', 1, 300, 200),
('Chair', 1, 120, 80),
('Paper', 2, 10, 5),
('Pen', 2, 3, 1),
('Laptop', 3, 1200, 900),
('Printer', 3, 200, 150);

INSERT INTO orders (customer_id, order_date, ship_mode, order_status) VALUES
(1, '2021-01-15', 'Standard', 'Delivered'),
(2, '2021-02-20', 'First Class', 'Delivered'),
(3, '2021-03-05', 'Second Class', 'Delivered'),
(4, '2021-03-10', 'Standard', 'Delivered'),
(5, '2022-01-12', 'Same Day', 'Delivered'),
(1, '2022-02-14', 'Second Class', 'Delivered'),
(2, '2022-03-01', 'First Class', 'Delivered'),
(3, '2022-03-15', 'Standard', 'Delivered');

INSERT INTO order_items (order_id, product_id, quantity, discount, sales, profit) VALUES
(1, 1, 1, 0.00, 300.00, 100.00),
(2, 5, 1, 0.10, 1080.00, 270.00),
(3, 3, 20, 0.00, 200.00, 100.00),
(4, 2, 2, 0.05, 228.00, 76.00),
(5, 6, 1, 0.20, 160.00, 40.00),
(6, 4, 50, 0.10, 135.00, 90.00),
(7, 5, 1, 0.00, 1200.00, 300.00),
(8, 1, 1, 0.15, 255.00, 85.00);

-- ==============================
-- ANALYSIS QUERIES
-- ==============================

-- 1️⃣ Total Sales, Profit, Quantity
SELECT SUM(sales) AS total_sales, SUM(profit) AS total_profit, SUM(quantity) AS total_quantity
FROM order_items;

-- 2️⃣ Monthly Sales Trend
SELECT date_trunc('month', o.order_date)::date AS month, SUM(oi.sales) AS monthly_sales
FROM orders o JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY 1 ORDER BY 1;

-- 3️⃣ Sales by Category
SELECT c.category_name, SUM(oi.sales) AS sales, SUM(oi.profit) AS profit
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_name ORDER BY sales DESC;

-- 4️⃣ Top Customers by Sales
SELECT cu.customer_name, SUM(oi.sales) AS total_sales
FROM customers cu
JOIN orders o ON cu.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY cu.customer_name ORDER BY total_sales DESC;

-- ==============================
-- VIEW CREATION
-- ==============================
CREATE OR REPLACE VIEW v_order_summary AS
SELECT o.order_id, o.order_date, o.customer_id,
       SUM(oi.sales) AS order_sales, SUM(oi.profit) AS order_profit
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.order_date, o.customer_id;
