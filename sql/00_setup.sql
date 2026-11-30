-- 00_setup.sql : split raw_sales into four tables.
-- raw_sales is created first by the Python loading cell (see notebook), because
-- the CSV is cp850-encoded, which pandas reads correctly.

-- 2. Customers: one row per customer
CREATE OR REPLACE TABLE customers AS
SELECT DISTINCT
    CUSTOMERNAME      AS customer_name,
    PHONE             AS phone,
    ADDRESSLINE1      AS address_line1,
    ADDRESSLINE2      AS address_line2,
    CITY              AS city,
    STATE             AS state,
    POSTALCODE        AS postal_code,
    COUNTRY           AS country,
    TERRITORY         AS territory,
    CONTACTLASTNAME   AS contact_last_name,
    CONTACTFIRSTNAME  AS contact_first_name
FROM raw_sales;

-- 3. Products: one row per product code
CREATE OR REPLACE TABLE products AS
SELECT DISTINCT
    PRODUCTCODE           AS product_code,
    PRODUCTLINE           AS product_line,
    CAST(MSRP AS INTEGER) AS msrp
FROM raw_sales;

-- 4. Orders: one row per order number
CREATE OR REPLACE TABLE orders AS
SELECT DISTINCT
    CAST(ORDERNUMBER AS INTEGER)                    AS order_number,
    CAST(strptime(ORDERDATE, '%m/%d/%Y %H:%M') AS DATE) AS order_date,
    STATUS                                          AS status,
    CAST(QTR_ID AS INTEGER)                         AS qtr_id,
    CAST(MONTH_ID AS INTEGER)                       AS month_id,
    CAST(YEAR_ID AS INTEGER)                        AS year_id,
    CUSTOMERNAME                                    AS customer_name
FROM raw_sales;

-- 5. Order lines: one row per line item (the "fact" table)
CREATE OR REPLACE TABLE order_lines AS
SELECT
    CAST(ORDERNUMBER AS INTEGER)       AS order_number,
    CAST(ORDERLINENUMBER AS INTEGER)   AS order_line_number,
    PRODUCTCODE                        AS product_code,
    CAST(QUANTITYORDERED AS INTEGER)   AS quantity_ordered,
    CAST(PRICEEACH AS DECIMAL(10,2))   AS price_each,
    CAST(SALES AS DECIMAL(12,2))       AS sales,
    DEALSIZE                           AS deal_size
FROM raw_sales;
