# E-Commerce Order & Customer Data Management System

A MySQL mini project for the Data Engineer SQL assignment. It designs an e-commerce database, loads sample data (including deliberately bad data), cleans and validates it, and produces business reports using SQL.

## Database tables

`customers`, `products`, `orders`, `order_items`, `payments`, `delivery`

## Project structure

```
Ecommerce_SQL_Project/
├── README.md
├── sql/
│   ├── 01_create_database.sql    Creates the ecommerce_db database
│   ├── 02_create_tables.sql      Six tables with primary keys, foreign keys and constraints
│   ├── 03_insert_data.sql        Sample data with planted errors for testing
│   ├── 04_data_cleaning.sql      Data validation (Task 3) and scenarios (Task 6)
│   ├── 05_transformations.sql    Customer, sales and product queries (Task 4)
│   ├── 06_advanced_sql.sql       CTEs, window functions, procedures, trigger,
│   │                             transactions, indexes, EXPLAIN (Task 5)
│   └── 07_business_analysis.sql  Final business reports
└── documentation/
    └── project_notes.md          Design decisions and notes
```

## How to run

Requires MySQL 8.0 or newer.

1. Clone the repository:
   ```
   git clone https://github.com/gajalakshmi-r/Ecommerce-SQL-Mini-Project.git
   ```
2. Open MySQL Workbench (or the `mysql` command line).
3. Run the files in `sql/` in order, from `01` to `07`.

Run `03_insert_data.sql` only once. Running it twice gives a duplicate key error; to start again, re-run `02_create_tables.sql`, which drops and recreates the tables.

## Skills shown

- Relational database design with keys and constraints
- Data cleaning and validation
- Joins, aggregation, `CASE`, CTEs, recursive CTEs and window functions
- Stored procedures, triggers and transactions
- Indexes and `EXPLAIN`
