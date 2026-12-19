-- =====================================================================
-- AnalystLab Africa - Week 2 - Maven Fuzzy Factory
-- Data preparation and transformation steps (MySQL)
-- Tables: orders_mav, order_items, order_item_refunds, products,
--         website_sessions, website_pageviews
-- =====================================================================
USE africa;

-- ---------------------------------------------------------------------
-- Step 0: Session settings
-- local_infile is needed for LOAD DATA LOCAL INFILE.
-- sql_safe_updates = 0 allows UPDATE statements without a key filter.
-- ---------------------------------------------------------------------
SET GLOBAL local_infile = 1;
SET SQL_SAFE_UPDATES = 0;

-- ---------------------------------------------------------------------
-- Step 1: Inspect the imported tables
-- ---------------------------------------------------------------------
SELECT * FROM website_sessions LIMIT 10;
DESCRIBE website_sessions;
DESCRIBE order_item_refunds;

-- Show the first column of every table (the ones with a BOM prefix
-- appear as "ï»¿<name>")
SELECT table_name, column_name
FROM information_schema.columns
WHERE table_schema = 'africa' AND ordinal_position = 1;

-- ---------------------------------------------------------------------
-- Step 2: Fix the first column name in every table
-- The CSV files were saved as UTF-8 with a hidden BOM character, so the
-- first column of each table was imported as "ï»¿<name>".
-- (Check each name with DESCRIBE and adjust if it differs.)
-- ---------------------------------------------------------------------
ALTER TABLE orders_mav          RENAME COLUMN `ï»¿order_id`           TO order_id;
ALTER TABLE order_items         RENAME COLUMN `ï»¿order_item_id`      TO order_item_id;
ALTER TABLE products            RENAME COLUMN `ï»¿product_id`         TO product_id;
ALTER TABLE website_sessions    RENAME COLUMN `ï»¿website_session_id` TO website_session_id;
ALTER TABLE website_pageviews   RENAME COLUMN `ï»¿website_pageview_id` TO website_pageview;

-- order_item_refunds: first column renamed to match the data dictionary
ALTER TABLE order_item_refunds  RENAME COLUMN order_item_refunds TO order_item_refund_id;

-- ---------------------------------------------------------------------
-- Step 3: Reload website_pageviews (only needed when re-importing)
-- WARNING: TRUNCATE deletes ALL rows. Leave commented out unless reloading.
-- ---------------------------------------------------------------------
-- TRUNCATE website_pageviews;

LOAD DATA LOCAL INFILE 'C:/Users/ABCD/Downloads/website_pageviews.csv'
INTO TABLE website_pageviews
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- ---------------------------------------------------------------------
-- Step 4: Convert created_at from TEXT to DATETIME in every table
-- Method for each table: add a new DATETIME column, fill it with
-- STR_TO_DATE, drop the old text column, rename the new one back to
-- created_at.
-- The format string below is the one used for order_item_refunds
-- (m/d/Y H:i). If another table's text dates look different, change the
-- format string for that table only.
-- ---------------------------------------------------------------------

-- 4a. order_item_refunds
ALTER TABLE order_item_refunds ADD COLUMN created_at_new DATETIME;
UPDATE order_item_refunds
SET created_at_new = STR_TO_DATE(created_at, '%c/%e/%Y %H:%i');
ALTER TABLE order_item_refunds DROP COLUMN created_at;
ALTER TABLE order_item_refunds RENAME COLUMN created_at_new TO created_at;

-- 4b. orders_mav
ALTER TABLE orders_mav ADD COLUMN created_at_new DATETIME;
UPDATE orders_mav
SET created_at_new = STR_TO_DATE(created_at, '%c/%e/%Y %H:%i');
ALTER TABLE orders_mav DROP COLUMN created_at;
ALTER TABLE orders_mav RENAME COLUMN created_at_new TO created_at;

-- 4c. order_items
ALTER TABLE order_items ADD COLUMN created_at_new DATETIME;
UPDATE order_items
SET created_at_new = STR_TO_DATE(created_at, '%c/%e/%Y %H:%i');
ALTER TABLE order_items DROP COLUMN created_at;
ALTER TABLE order_items RENAME COLUMN created_at_new TO created_at;

-- 4d. products
ALTER TABLE products ADD COLUMN created_at_new DATETIME;
UPDATE products
SET created_at_new = STR_TO_DATE(created_at, '%c/%e/%Y %H:%i');
ALTER TABLE products DROP COLUMN created_at;
ALTER TABLE products RENAME COLUMN created_at_new TO created_at;

-- 4e. website_sessions
ALTER TABLE website_sessions ADD COLUMN created_at_new DATETIME;
UPDATE website_sessions
SET created_at_new = STR_TO_DATE(created_at, '%c/%e/%Y %H:%i');
ALTER TABLE website_sessions DROP COLUMN created_at;
ALTER TABLE website_sessions RENAME COLUMN created_at_new TO created_at;
-- (If created_at was already in YYYY-MM-DD HH:MM:SS text format, the
--  simpler form also works: ALTER TABLE website_sessions MODIFY COLUMN created_at DATETIME;)

-- 4f. website_pageviews
ALTER TABLE website_pageviews ADD COLUMN created_at_new DATETIME;
UPDATE website_pageviews
SET created_at_new = STR_TO_DATE(created_at, '%c/%e/%Y %H:%i');
ALTER TABLE website_pageviews DROP COLUMN created_at;
ALTER TABLE website_pageviews RENAME COLUMN created_at_new TO created_at;

-- ---------------------------------------------------------------------
-- Step 5: Validation checks
-- Null dates after conversion mean the format string did not match.
-- ---------------------------------------------------------------------
SELECT 'orders_mav' AS tbl, COUNT(*) AS total_rows, SUM(created_at IS NULL) AS null_dates FROM orders_mav
UNION ALL SELECT 'order_items', COUNT(*), SUM(created_at IS NULL) FROM order_items
UNION ALL SELECT 'order_item_refunds', COUNT(*), SUM(created_at IS NULL) FROM order_item_refunds
UNION ALL SELECT 'products', COUNT(*), SUM(created_at IS NULL) FROM products
UNION ALL SELECT 'website_sessions', COUNT(*), SUM(created_at IS NULL) FROM website_sessions
UNION ALL SELECT 'website_pageviews', COUNT(*), SUM(created_at IS NULL) FROM website_pageviews;

SELECT MIN(created_at) AS first_session, MAX(created_at) AS last_session
FROM website_sessions;
