use ecommerce_db;
-- task 4 SQL Transformations 
-- 4.1 Calculate the total order amount for each customer. 
select 
	c.customer_id,
    c.customer_name,
    SUM(o.total_amount) AS total_order_amount
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY
 c.customer_id,
    c.customer_name;
    
-- 4.2 Categorize customers based on their total purchase amount. 

SELECT
    c.customer_id,
    c.customer_name,
    COALESCE(SUM(o.total_amount), 0) AS total_purchase_amount,

    CASE
        WHEN COALESCE(SUM(o.total_amount), 0) >= 50000 THEN 'High Value'
        WHEN COALESCE(SUM(o.total_amount), 0) >= 20000 THEN 'Medium Value'
        WHEN COALESCE(SUM(o.total_amount), 0) > 0 THEN 'Low Value'
        ELSE 'No Purchase'
    END AS customer_category

FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
    AND o.order_status = 'Delivered'

GROUP BY c.customer_id, c.customer_name
ORDER BY total_purchase_amount DESC;
-- 4.3 Calculate monthly sales
-- 4.3 Calculate monthly sales

SELECT
    DATE_FORMAT(order_date, '%Y-%m') AS sales_month,
    SUM(total_amount) AS monthly_sales
FROM orders
WHERE order_status = 'Delivered'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY sales_month;

-- 4.4 Find the top 5 selling products. 
-- 4.4 Find the top 5 selling products

SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold

FROM products p

JOIN order_items oi
    ON p.product_id = oi.product_id

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'Delivered'

GROUP BY
    p.product_id,
    p.product_name

ORDER BY total_quantity_sold DESC

LIMIT 5;

-- 4.5  Calculate product-wise revenue. 
-- 4.5 Calculate product-wise revenue

SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity * oi.unit_price) AS total_revenue

FROM products p

JOIN order_items oi
    ON p.product_id = oi.product_id

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'Delivered'

GROUP BY
    p.product_id,
    p.product_name

ORDER BY total_revenue DESC;

-- 4.6 Identify customers who have never placed an order

SELECT
    c.customer_id,
    c.customer_name
FROM customers c
LEFT JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- 4.7 Find customers who placed more than 3 orders

SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS total_orders

FROM customers c

JOIN orders o
    ON c.customer_id = o.customer_id

GROUP BY
    c.customer_id,
    c.customer_name

HAVING COUNT(o.order_id) > 3

ORDER BY total_orders DESC;

-- 4.8 Calculate the average order value

SELECT
    ROUND(AVG(total_amount), 2) AS average_order_value
FROM orders
WHERE order_status = 'Delivered';