-- 05_transformations.sql  (simple version for beginners)
-- Task 4: SQL Transformations

USE ecommerce_db;

-- ---------------------------------------------------------
-- 4.1  Total order amount for each customer
-- ---------------------------------------------------------
SELECT c.customer_id,
       c.customer_name,
       SUM(o.total_amount) AS total_amount
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_amount DESC;

-- ---------------------------------------------------------
-- 4.2  Categorize customers by total purchase amount
-- ---------------------------------------------------------
SELECT c.customer_id,
       c.customer_name,
       SUM(o.total_amount) AS total_amount,
       CASE
           WHEN SUM(o.total_amount) >= 25000 THEN 'Platinum'
           WHEN SUM(o.total_amount) >= 12000 THEN 'Gold'
           WHEN SUM(o.total_amount) >= 5000  THEN 'Silver'
           ELSE 'Bronze'
       END AS category
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_amount DESC;

-- ---------------------------------------------------------
-- 4.3  Monthly sales
-- ---------------------------------------------------------
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
       SUM(total_amount)                AS monthly_sales
FROM orders
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;

-- ---------------------------------------------------------
-- 4.4  Top 5 selling products (by quantity sold)
-- ---------------------------------------------------------
SELECT p.product_name,
       SUM(oi.quantity) AS total_sold
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY total_sold DESC
LIMIT 5;

-- ---------------------------------------------------------
-- 4.5  Product-wise revenue
-- ---------------------------------------------------------
SELECT p.product_name,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;

-- ---------------------------------------------------------
-- 4.6  Customers who have never placed an order
-- (LEFT JOIN keeps all customers; no matching order = NULL)
-- ---------------------------------------------------------
SELECT c.customer_id, c.customer_name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- ---------------------------------------------------------
-- 4.7  Customers who placed more than 3 orders
-- ---------------------------------------------------------
SELECT c.customer_id,
       c.customer_name,
       COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 3
ORDER BY total_orders DESC;

-- ---------------------------------------------------------
-- 4.8  Average order value
-- ---------------------------------------------------------
SELECT ROUND(AVG(total_amount), 2) AS average_order_value
FROM orders;
