-- 02_create_tables.sql
-- Creates all six tables for the E-Commerce database.
-- Safe to re-run: drops tables first (child tables before parents).

USE ecommerce_db;

DROP TABLE IF EXISTS delivery;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- Email is intentionally NOT UNIQUE here: Task 2 requires duplicate emails
-- as test data, and Task 3 detects them with a query.
CREATE TABLE customers (
    customer_id       INT PRIMARY KEY,
    customer_name     VARCHAR(100) NOT NULL,
    email             VARCHAR(100),
    city              VARCHAR(50),
    registration_date DATE
);

-- Stock has no >= 0 CHECK so negative-stock test rows can be loaded (Task 3.4, 6.3).
CREATE TABLE products (
    product_id     INT PRIMARY KEY,
    product_name   VARCHAR(100) NOT NULL UNIQUE,
    category       VARCHAR(50)  NOT NULL,
    price          DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    stock_quantity INT
);

CREATE TABLE orders (
    order_id     INT PRIMARY KEY,
    customer_id  INT NOT NULL,
    order_date   DATE NOT NULL,
    order_status VARCHAR(30) NOT NULL
        CHECK (order_status IN ('Pending','Shipped','Delivered','Cancelled')),
    total_amount DECIMAL(10,2) CHECK (total_amount >= 0),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    item_id    INT PRIMARY KEY,
    order_id   INT NOT NULL,
    product_id INT NOT NULL,
    quantity   INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- No UNIQUE on order_id: a failed payment can be retried (two rows for one order).
CREATE TABLE payments (
    payment_id     INT PRIMARY KEY,
    order_id       INT NOT NULL,
    payment_date   DATE,
    payment_mode   VARCHAR(30),
    payment_status VARCHAR(30) NOT NULL
        CHECK (payment_status IN ('Success','Failed','Pending','Refunded')),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE delivery (
    delivery_id     INT PRIMARY KEY,
    order_id        INT NOT NULL UNIQUE,
    delivery_date   DATE,
    delivery_status VARCHAR(30) NOT NULL
        CHECK (delivery_status IN ('Pending','Shipped','Delivered','Cancelled')),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
