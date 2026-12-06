-- 07_business_analysis.sql  (simple version for beginners)
-- Final business analysis queries

USE ecommerce_db;

-- 1. Total revenue from orders that were not cancelled
SELECT SUM(total_amount) AS total_revenue
FROM orders
WHERE order_status <> 'Cancelled';

-- 2. Number of orders by status
SELECT order_status, COUNT(*) AS total_orders
FROM orders
GROUP BY order_status;

-- 3. Top 5 customers by total spending
SELECT c.customer_name, SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.customer_name
ORDER BY total_spent DESC
LIMIT 5;

-- 4. Revenue by product category
SELECT p.category, SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
JOIN orders o   ON o.order_id = oi.order_id
WHERE o.order_status <> 'Cancelled'
GROUP BY p.category
ORDER BY revenue DESC;

-- 5. Monthly sales trend
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
       COUNT(*)                         AS orders,
       SUM(total_amount)                AS sales
FROM orders
WHERE order_status <> 'Cancelled'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;

-- 6. Which payment modes are used most
SELECT payment_mode, COUNT(*) AS times_used
FROM payments
WHERE payment_status = 'Success'
GROUP BY payment_mode
ORDER BY times_used DESC;

-- 7. Delivery status summary
SELECT delivery_status, COUNT(*) AS deliveries
FROM delivery
GROUP BY delivery_status;

-- 8. Customers by city
SELECT city, COUNT(*) AS customers
FROM customers
GROUP BY city
ORDER BY customers DESC;

-- 9. Products that are low on stock (10 or fewer)
SELECT product_name, stock_quantity
FROM products
WHERE stock_quantity <= 10
ORDER BY stock_quantity;

-- 10. Money to refund: cancelled orders that were paid but not yet refunded
SELECT o.order_id, o.total_amount
FROM orders o
JOIN payments p ON p.order_id = o.order_id
WHERE o.order_status = 'Cancelled'
  AND p.payment_status = 'Success';
