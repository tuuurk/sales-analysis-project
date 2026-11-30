-- 02_queries.sql : analysis queries for the SQL section of the guide.
-- Each query is separated by a blank line and ends with a semicolon.

-- Q1. FILTER with case-insensitive text matching (WHERE + ILIKE)
-- How many line items and how much revenue came from any product line containing "classic"?
-- ILIKE ignores upper/lower case, so 'classic', 'Classic', and 'CLASSIC' all match.
SELECT
    p.product_line,
    COUNT(*)       AS line_items,
    SUM(ol.sales)  AS total_sales
FROM order_lines ol
JOIN products p ON ol.product_code = p.product_code
WHERE p.product_line ILIKE '%classic%'
GROUP BY p.product_line;

-- Q2. JOIN + GROUP BY
-- Total revenue by product line and year (joins three tables).
SELECT
    p.product_line,
    o.year_id,
    COUNT(DISTINCT o.order_number) AS orders,
    SUM(ol.sales)                  AS total_sales
FROM order_lines ol
JOIN orders   o ON ol.order_number = o.order_number
JOIN products p ON ol.product_code = p.product_code
GROUP BY p.product_line, o.year_id
ORDER BY p.product_line, o.year_id;

-- Q3. GROUP BY + HAVING
-- Customers who placed at least 5 separate orders.
-- WHERE filters rows BEFORE grouping, and HAVING filters groups AFTER aggregation,
-- so a condition on COUNT(...) has to go in HAVING.
SELECT
    c.customer_name,
    c.country,
    COUNT(DISTINCT o.order_number) AS orders,
    SUM(ol.sales)                  AS total_sales
FROM order_lines ol
JOIN orders    o ON ol.order_number = o.order_number
JOIN customers c ON o.customer_name = c.customer_name
GROUP BY c.customer_name, c.country
HAVING COUNT(DISTINCT o.order_number) >= 5
ORDER BY total_sales DESC;

-- Q4. CTE + WINDOW FUNCTION (RANK)
-- Top 3 products by revenue in each year.
-- The CTE totals sales per product per year, and RANK() then ranks products
-- within each year without collapsing the rows.
WITH product_year_sales AS (
    SELECT
        o.year_id,
        ol.product_code,
        p.product_line,
        SUM(ol.sales) AS total_sales
    FROM order_lines ol
    JOIN orders   o ON ol.order_number = o.order_number
    JOIN products p ON ol.product_code = p.product_code
    GROUP BY o.year_id, ol.product_code, p.product_line
),
ranked AS (
    SELECT
        *,
        RANK() OVER (PARTITION BY year_id ORDER BY total_sales DESC) AS sales_rank
    FROM product_year_sales
)
SELECT year_id, sales_rank, product_code, product_line, total_sales
FROM ranked
WHERE sales_rank <= 3
ORDER BY year_id, sales_rank;