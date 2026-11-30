-- 01_checks.sql : confirm the split worked. Every query should match the expected value.

-- Row counts. Expected: raw 2823, customers 92, products 109, orders 307, order_lines 2823
SELECT 'raw_sales' AS tbl, COUNT(*) AS n FROM raw_sales
UNION ALL SELECT 'customers',   COUNT(*) FROM customers
UNION ALL SELECT 'products',    COUNT(*) FROM products
UNION ALL SELECT 'orders',      COUNT(*) FROM orders
UNION ALL SELECT 'order_lines', COUNT(*) FROM order_lines;

-- Keys are unique. Expected: 0 for each
SELECT
  (SELECT COUNT(*) - COUNT(DISTINCT customer_name) FROM customers) AS dup_customers,
  (SELECT COUNT(*) - COUNT(DISTINCT product_code)  FROM products)  AS dup_products,
  (SELECT COUNT(*) - COUNT(DISTINCT order_number)  FROM orders)    AS dup_orders;

-- Rejoining the tables gives back every row and the same total. Expected: 2823 rows, 10032628.85
SELECT COUNT(*) AS n_rows, SUM(ol.sales) AS total_sales
FROM order_lines ol
JOIN orders    o ON ol.order_number  = o.order_number
JOIN customers c ON o.customer_name  = c.customer_name
JOIN products  p ON ol.product_code  = p.product_code;

-- Territory 'NA' kept as North America. Expected: EMEA 1407, NA 1074, APAC 221, Japan 121
SELECT c.territory, COUNT(*) AS n
FROM order_lines ol
JOIN orders o    ON ol.order_number = o.order_number
JOIN customers c ON o.customer_name = c.customer_name
GROUP BY c.territory ORDER BY n DESC;
