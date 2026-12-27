-- =====================================================================
-- GreenBox · Episode 1 · Data Basics: tables, keys and relationships
-- Sara Explains AI
--
-- Fictional teaching data. Prices in USD.
-- Works as written in SQLite (e.g. https://sqliteonline.com or DB Browser
-- for SQLite). PostgreSQL: delete the PRAGMA line and use to_char in query 6.
-- MySQL: also use VARCHAR(10) for the text IDs, VARCHAR(100) for
-- product_name, and write each foreign key on its own FOREIGN KEY line.
--
-- Golden rule: store each fact once, calculate totals.
-- =====================================================================

PRAGMA foreign_keys = ON;   -- SQLite only: switches on the foreign-key rules

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- One row = one customer
CREATE TABLE customers (
  customer_id   TEXT PRIMARY KEY,
  customer_name TEXT NOT NULL,
  country       TEXT NOT NULL,
  city          TEXT
);

-- One row = one product (list_price = today's price)
CREATE TABLE products (
  product_id   TEXT PRIMARY KEY,
  product_name TEXT NOT NULL UNIQUE,
  category     TEXT,
  list_price   DECIMAL(8,2) NOT NULL CHECK (list_price > 0)
);

-- One row = one order (no money here: totals are calculated)
CREATE TABLE orders (
  order_id    INTEGER PRIMARY KEY,
  customer_id TEXT NOT NULL REFERENCES customers(customer_id),
  order_date  DATE NOT NULL
);

-- One row = one plant line inside one order (unit_price = price paid)
CREATE TABLE order_items (
  order_id   INTEGER NOT NULL REFERENCES orders(order_id),
  line_no    INTEGER NOT NULL,
  product_id TEXT    NOT NULL REFERENCES products(product_id),
  quantity   INTEGER NOT NULL CHECK (quantity > 0),
  unit_price DECIMAL(8,2) NOT NULL CHECK (unit_price > 0),
  PRIMARY KEY (order_id, line_no)
);

-- NORMALIZATION: why these 4 tables are in third normal form (3NF)
--   1NF  one value in each cell            -> one row per plant line
--   2NF  every fact needs the whole key    -> order_date is in orders, not in order_items
--   3NF  facts depend only on the key      -> country is in customers, not in orders

-- Fill the tables. For big files: save each Excel sheet as CSV and import it.
-- Always name the columns. Without the names, a swapped name and country is
-- saved with no error, because both are text.
INSERT INTO customers (customer_id, customer_name, country, city) VALUES
  ('C1','Anna','Germany','Berlin'),
  ('C2','Tom','Canada','Toronto'),
  ('C3','Yuki','Japan','Osaka'),
  ('C4','Lukas','Germany','Munich'),
  ('C5','Emma','Canada','Vancouver');

INSERT INTO products (product_id, product_name, category, list_price) VALUES
  ('P1','Cactus Mini','Succulent',15),
  ('P2','Boston Fern','Fern',30),
  ('P3','White Orchid','Flowering',25),
  ('P4','Snake Plant','Foliage',20);

INSERT INTO orders (order_id, customer_id, order_date) VALUES
  (101,'C1','2026-03-04'),
  (102,'C2','2026-03-18'),
  (103,'C3','2026-04-07'),
  (104,'C1','2026-04-22'),
  (105,'C4','2026-05-03'),
  (106,'C2','2026-05-12'),
  (107,'C5','2026-05-20'),
  (108,'C3','2026-05-27');

INSERT INTO order_items (order_id, line_no, product_id, quantity, unit_price) VALUES
  (101,1,'P1',1,15),
  (101,2,'P2',1,30),
  (102,1,'P2',1,30),
  (103,1,'P1',4,15),
  (104,1,'P3',1,25),
  (105,1,'P4',1,20),
  (105,2,'P2',1,30),
  (106,1,'P1',2,15),
  (107,1,'P3',1,25),
  (108,1,'P4',1,20),
  (108,2,'P1',1,15);

-- =====================================================================
-- CHECKS (expected results in the comments)
-- =====================================================================

-- 1. Row counts                         expected: 5 | 4 | 8 | 11
SELECT (SELECT COUNT(*) FROM customers)   AS customers,
       (SELECT COUNT(*) FROM products)    AS products,
       (SELECT COUNT(*) FROM orders)      AS orders,
       (SELECT COUNT(*) FROM order_items) AS order_items;

-- 2. Duplicate keys                     expected: no rows
SELECT order_id, COUNT(*) AS times
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 3. Broken links (orphans)             expected: 0 | 0 | 0
SELECT
  (SELECT COUNT(*) FROM orders o
     WHERE NOT EXISTS (SELECT 1 FROM customers c WHERE c.customer_id = o.customer_id)) AS orders_without_customer,
  (SELECT COUNT(*) FROM order_items i
     WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.order_id = i.order_id))         AS lines_without_order,
  (SELECT COUNT(*) FROM order_items i
     WHERE NOT EXISTS (SELECT 1 FROM products p WHERE p.product_id = i.product_id))   AS lines_without_product;

-- 4. The JOIN keeps one row per plant line   expected: 11 rows
--    JOIN = INNER JOIN: it keeps only the matching rows
SELECT o.order_id, i.line_no, o.order_date, c.customer_name, c.country,
       p.product_name, i.quantity, i.unit_price,
       i.quantity * i.unit_price AS line_total
FROM order_items i
JOIN orders    o ON o.order_id    = i.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN products  p ON p.product_id  = i.product_id
ORDER BY o.order_id, i.line_no;

-- 5. Leo's question: March + April revenue   expected: 160
SELECT SUM(i.quantity * i.unit_price) AS revenue_mar_apr
FROM order_items i
JOIN orders o ON o.order_id = i.order_id
WHERE o.order_date >= '2026-03-01' AND o.order_date < '2026-05-01';

-- 6. Revenue per month                  expected: 2026-03 = 75 | 2026-04 = 85 | 2026-05 = 140
SELECT substr(o.order_date, 1, 7) AS month,      -- PostgreSQL: to_char(o.order_date, 'YYYY-MM')
       SUM(i.quantity * i.unit_price) AS revenue
FROM order_items i
JOIN orders o ON o.order_id = i.order_id
GROUP BY month
ORDER BY month;

-- 7. Order totals are calculated, not stored   expected: 101 = 45, 105 = 50, 108 = 35 ...
SELECT order_id, SUM(quantity * unit_price) AS order_total
FROM order_items
GROUP BY order_id
ORDER BY order_id;

-- =====================================================================
-- BREAK IT: run these one at a time (remove the -- in front).
-- Every one of them must fail. How many rows get in? Zero.
-- =====================================================================

-- Order 101 a second time              -> PRIMARY KEY stops it
-- INSERT INTO orders (order_id, customer_id, order_date) VALUES (101, 'C2', '2026-06-01');

-- A plant that does not exist          -> FOREIGN KEY stops it
-- INSERT INTO order_items (order_id, line_no, product_id, quantity, unit_price) VALUES (106, 2, 'P9', 1, 18);

-- A negative quantity                  -> CHECK stops it
-- INSERT INTO order_items (order_id, line_no, product_id, quantity, unit_price) VALUES (107, 2, 'P1', -2, 15);

-- A product with no name               -> NOT NULL stops it
-- INSERT INTO products (product_id, product_name, category, list_price) VALUES ('P5', NULL, 'Fern', 12);

-- QUIZ: order 101, line 2 already exists  -> PRIMARY KEY stops it
-- INSERT INTO order_items (order_id, line_no, product_id, quantity, unit_price) VALUES (101, 2, 'P3', 1, 25);

-- =====================================================================
-- UPDATE: Anna moves to Canada (DML: changes rows)
-- One row changes, and all her orders follow. Never forget WHERE!
-- ROLLBACK takes the change back, so the practice data stays the same.
-- =====================================================================
-- First run a SELECT with the same WHERE. Expected: 1 row (Anna)
SELECT * FROM customers
WHERE customer_id = 'C1';

BEGIN;
UPDATE customers
SET country = 'Canada', city = 'Toronto'
WHERE customer_id = 'C1';

-- Her old orders now count as Canada too (Canada 100, Japan 60, total still 160)
SELECT c.country, SUM(i.quantity * i.unit_price) AS revenue
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_date BETWEEN '2026-03-01' AND '2026-04-30'
GROUP BY c.country;
ROLLBACK;
