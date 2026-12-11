use ecommerce_db;
select * from customers;

-- 3.1 identify duplicate customer email addresses. --
select email,count(*) as total_count from customers group by email having count(*)>1;

-- 3.2 Identify orders without valid customer records--
select * from orders; 
SELECT o.order_id, o.customer_id FROM orders o
LEFT JOIN customers c
ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- 3.3 Find orders with missing payment details
select * from payments;
SELECT *
FROM payments
WHERE payment_date IS NULL
   OR payment_mode IS NULL
   OR payment_status IS NULL;

-- 3.4 Identify products with negative stock quantities. 
select * from products;
SELECT product_id, product_name, stock_quantity
FROM products
WHERE stock_quantity < 0;

-- 3.5 Find orders with incorrect total amounts. 
SELECT
    o.order_id,
    o.total_amount,
    SUM(oi.quantity * oi.unit_price) AS calculated_total
FROM orders o
JOIN order_items oi
ON o.order_id = oi.order_id
GROUP BY o.order_id, o.total_amount
HAVING o.total_amount <> SUM(oi.quantity * oi.unit_price);

-- 3.6  Identify customers with missing email addresses.
select customer_id , email from customers 
where email is null;

select customer_id , email from customers 
where email is null or trim(email) = '';

