-- 06_advanced_sql.sql  (simple version for beginners)
-- Task 5: Advanced SQL. Run one section at a time in MySQL Workbench.

USE ecommerce_db;

-- ---------------------------------------------------------
-- 5.1  CTE (WITH): customer purchase summary
-- A CTE is a named temporary result you can query like a table.
-- ---------------------------------------------------------
WITH customer_summary AS (
    SELECT customer_id,
           COUNT(*)          AS total_orders,
           SUM(total_amount) AS total_spent
    FROM orders
    GROUP BY customer_id
)
SELECT c.customer_name, s.total_orders, s.total_spent
FROM customer_summary s
JOIN customers c ON c.customer_id = s.customer_id
ORDER BY s.total_spent DESC;

-- ---------------------------------------------------------
-- 5.2  Recursive CTE: make a list of dates (1 Nov to 10 Nov 2026)
-- Start with one row, then keep adding 1 day until the end date.
-- ---------------------------------------------------------
WITH RECURSIVE dates AS (
    SELECT DATE('2026-11-01') AS day
    UNION ALL
    SELECT DATE_ADD(day, INTERVAL 1 DAY)
    FROM dates
    WHERE day < '2026-11-10'
)
SELECT day FROM dates;

-- ---------------------------------------------------------
-- 5.3  Window function: rank products by revenue
-- RANK() gives 1 to the highest revenue, 2 to the next, and so on.
-- ---------------------------------------------------------
WITH product_revenue AS (
    SELECT p.product_name,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.product_name
)
SELECT product_name,
       revenue,
       RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM product_revenue;

-- ---------------------------------------------------------
-- 5.4  CASE WHEN: label each order as Large, Medium or Small
-- ---------------------------------------------------------
SELECT order_id,
       total_amount,
       CASE
           WHEN total_amount >= 8000 THEN 'Large'
           WHEN total_amount >= 3000 THEN 'Medium'
           ELSE 'Small'
       END AS order_size
FROM orders;

-- ---------------------------------------------------------
-- 5.6  Trigger: reduce product stock when an order item is added
-- A trigger runs by itself when something happens to a table.
-- (Created before the procedures/transactions so they use it.)
-- ---------------------------------------------------------
DROP TRIGGER IF EXISTS trg_reduce_stock;

DELIMITER $$
CREATE TRIGGER trg_reduce_stock
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE product_id = NEW.product_id;
END$$
DELIMITER ;

-- ---------------------------------------------------------
-- 5.5  Stored procedures: one to insert an order, one to update it
-- ---------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_insert_order;
DROP PROCEDURE IF EXISTS sp_update_order_status;

DELIMITER $$
CREATE PROCEDURE sp_insert_order(
    IN p_order_id    INT,
    IN p_customer_id INT,
    IN p_total       DECIMAL(10,2)
)
BEGIN
    INSERT INTO orders (order_id, customer_id, order_date, order_status, total_amount)
    VALUES (p_order_id, p_customer_id, CURDATE(), 'Pending', p_total);
END$$

CREATE PROCEDURE sp_update_order_status(
    IN p_order_id INT,
    IN p_status   VARCHAR(30)
)
BEGIN
    UPDATE orders
    SET order_status = p_status
    WHERE order_id = p_order_id;
END$$
DELIMITER ;

-- Try them
CALL sp_insert_order(201, 1, 1500.00);
CALL sp_update_order_status(201, 'Shipped');
SELECT * FROM orders WHERE order_id = 201;

-- Test the trigger: add an item and watch the stock go down
SELECT product_id, stock_quantity FROM products WHERE product_id = 1;   -- before
INSERT INTO order_items (item_id, order_id, product_id, quantity, unit_price)
VALUES (9001, 201, 1, 2, 799.00);
SELECT product_id, stock_quantity FROM products WHERE product_id = 1;   -- 2 less

-- ---------------------------------------------------------
-- 5.7  Transaction: do several steps together, or none of them
-- COMMIT saves everything. ROLLBACK undoes everything.
-- ---------------------------------------------------------

-- Example 1: save the order, item and payment together (COMMIT)
START TRANSACTION;

INSERT INTO orders (order_id, customer_id, order_date, order_status, total_amount)
VALUES (202, 2, CURDATE(), 'Pending', 2499.00);

INSERT INTO order_items (item_id, order_id, product_id, quantity, unit_price)
VALUES (9002, 202, 2, 1, 2499.00);

INSERT INTO payments (payment_id, order_id, payment_date, payment_mode, payment_status)
VALUES (9002, 202, CURDATE(), 'UPI', 'Success');

COMMIT;

-- Example 2: something went wrong, so undo it (ROLLBACK)
START TRANSACTION;

INSERT INTO orders (order_id, customer_id, order_date, order_status, total_amount)
VALUES (203, 3, CURDATE(), 'Pending', 999.00);

ROLLBACK;

SELECT * FROM orders WHERE order_id IN (202, 203);   -- only 202 exists

-- ---------------------------------------------------------
-- 5.9  EXPLAIN (before the index): look at the "type" column
-- "ALL" means MySQL read every row in the table.
-- ---------------------------------------------------------
EXPLAIN
SELECT * FROM orders WHERE order_date = '2026-11-05';

-- ---------------------------------------------------------
-- 5.8  Index: makes searches on a column faster
-- ---------------------------------------------------------
CREATE INDEX idx_order_date ON orders (order_date);
CREATE INDEX idx_customer_email ON customers (email);

-- 5.9  EXPLAIN (after the index): "type" should now be "ref" and
-- "key" should show idx_order_date, with far fewer rows.
EXPLAIN
SELECT * FROM orders WHERE order_date = '2026-11-05';
