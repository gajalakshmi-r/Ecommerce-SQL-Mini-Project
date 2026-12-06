-- 04_data_cleaning.sql
-- Task 3: Data Cleaning & Validation
-- Task 6: Data Engineering Scenarios
--
-- Everything is a read-only SELECT except the last section (the stock fix).
-- Expected results come from the planted test data in 03_insert_data.sql.

USE ecommerce_db;

-- =====================================================================
-- TASK 3 - DATA CLEANING & VALIDATION
-- =====================================================================

-- 3.1  Duplicate customer email addresses (expect 2 emails, 2 rows each)
SELECT c.customer_id, c.customer_name, c.email
FROM customers c
JOIN (
    SELECT email
    FROM customers
    WHERE email IS NOT NULL AND TRIM(email) <> ''
    GROUP BY email
    HAVING COUNT(*) > 1
) d ON d.email = c.email
ORDER BY c.email, c.customer_id;

-- 3.2  Orders without a valid customer record (expect orders 96, 97, 98)
SELECT o.order_id, o.customer_id, o.order_date, o.total_amount
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;

-- 3.3  Orders with missing payment details
--      (a) no payment row at all (expect 103, 104)
SELECT o.order_id, o.order_date, o.order_status, o.total_amount
FROM orders o
LEFT JOIN payments p ON p.order_id = o.order_id
WHERE p.payment_id IS NULL;

--      (b) payment row exists but mode or date is NULL (expect order 105)
SELECT p.payment_id, p.order_id, p.payment_date, p.payment_mode, p.payment_status
FROM payments p
WHERE p.payment_mode IS NULL OR p.payment_date IS NULL;

-- 3.4  Products with negative stock (expect products 31 and 32)
SELECT product_id, product_name, stock_quantity
FROM products
WHERE stock_quantity < 0;

-- 3.5  Orders whose total_amount does not match the sum of their items
--      (expect orders 101 and 102; orders with no items are in 6.7)
SELECT o.order_id,
       o.total_amount                       AS recorded_total,
       SUM(oi.quantity * oi.unit_price)     AS calculated_total,
       o.total_amount - SUM(oi.quantity * oi.unit_price) AS difference
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.total_amount
HAVING o.total_amount <> SUM(oi.quantity * oi.unit_price);

-- 3.6  Customers with missing email addresses (expect 53, 54, 55)
SELECT customer_id, customer_name, email
FROM customers
WHERE email IS NULL OR TRIM(email) = '';

-- =====================================================================
-- TASK 6 - DATA ENGINEERING SCENARIOS
-- =====================================================================

-- 6.1  Customer placed an order but payment failed
--      (failed attempt and no successful payment afterwards: expect 20, 45, 70;
--       order 30 failed once but then succeeded, so it is NOT listed)
SELECT DISTINCT o.order_id, o.customer_id, o.order_date, o.order_status, o.total_amount
FROM orders o
JOIN payments p ON p.order_id = o.order_id AND p.payment_status = 'Failed'
WHERE NOT EXISTS (
    SELECT 1 FROM payments s
    WHERE s.order_id = o.order_id AND s.payment_status = 'Success'
)
ORDER BY o.order_id;

-- 6.2  Order cancelled after payment: refund-related records
--      payment_status 'Success'  = money taken, refund still DUE
--      payment_status 'Refunded' = refund already done
SELECT o.order_id, o.customer_id, o.total_amount,
       p.payment_id, p.payment_mode, p.payment_status,
       CASE WHEN p.payment_status = 'Success' THEN 'Refund pending'
            ELSE 'Refund completed' END AS refund_state
FROM orders o
JOIN payments p ON p.order_id = o.order_id
WHERE o.order_status = 'Cancelled'
  AND p.payment_status IN ('Success', 'Refunded')
ORDER BY refund_state DESC, o.order_id;

-- 6.3  Product stock becomes negative: find it (the fix is at the bottom)
SELECT product_id, product_name, stock_quantity
FROM products
WHERE stock_quantity < 0;

-- 6.4  Order total does not match order items
--      (same as 3.5, but also catches orders that have NO items)
SELECT o.order_id,
       o.total_amount                                   AS recorded_total,
       COALESCE(SUM(oi.quantity * oi.unit_price), 0)    AS calculated_total
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.total_amount
HAVING o.total_amount <> COALESCE(SUM(oi.quantity * oi.unit_price), 0);

-- 6.5  Duplicate customer emails: group view with counts
SELECT email, COUNT(*) AS times_used, GROUP_CONCAT(customer_id ORDER BY customer_id) AS customer_ids
FROM customers
WHERE email IS NOT NULL AND TRIM(email) <> ''
GROUP BY email
HAVING COUNT(*) > 1;

-- 6.6  Delivery pending for more than 5 days (expect orders 91, 92, 93)
SELECT d.delivery_id, d.order_id, o.order_date, d.delivery_status,
       DATEDIFF(CURDATE(), o.order_date) AS days_since_order
FROM delivery d
JOIN orders o ON o.order_id = d.order_id
WHERE d.delivery_status IN ('Pending', 'Shipped')
  AND DATEDIFF(CURDATE(), o.order_date) > 5
ORDER BY days_since_order DESC;

-- 6.7  Orders that exist without any order items (expect 99, 100)
SELECT o.order_id, o.customer_id, o.order_date, o.total_amount
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.order_id
WHERE oi.item_id IS NULL;

-- 6.8  Incomplete transactions / consistency checks
--      Each row is one problem found, labelled by type.
SELECT 'No payment record' AS issue, o.order_id
FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM payments p WHERE p.order_id = o.order_id)
UNION ALL
SELECT 'No successful payment (not cancelled)', o.order_id
FROM orders o
WHERE o.order_status <> 'Cancelled'
  AND NOT EXISTS (SELECT 1 FROM payments p
                  WHERE p.order_id = o.order_id AND p.payment_status = 'Success')
UNION ALL
SELECT 'Paid but no delivery record (not cancelled)', o.order_id
FROM orders o
WHERE o.order_status <> 'Cancelled'
  AND EXISTS (SELECT 1 FROM payments p
              WHERE p.order_id = o.order_id AND p.payment_status = 'Success')
  AND NOT EXISTS (SELECT 1 FROM delivery d WHERE d.order_id = o.order_id)
UNION ALL
SELECT 'Order has no items', o.order_id
FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = o.order_id)
UNION ALL
SELECT 'Customer does not exist', o.order_id
FROM orders o
WHERE NOT EXISTS (SELECT 1 FROM customers c WHERE c.customer_id = o.customer_id)
ORDER BY issue, order_id;

-- =====================================================================
-- FIX: correct negative stock (run AFTER you have captured 3.4 / 6.3)
-- Negative stock means more was sold than we had; reset to 0 until restocked.
-- =====================================================================
UPDATE products
SET stock_quantity = 0
WHERE stock_quantity < 0;

-- Verify (should return no rows)
SELECT product_id, product_name, stock_quantity
FROM products
WHERE stock_quantity < 0;
