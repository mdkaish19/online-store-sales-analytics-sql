-- =====================================================
-- Online Store Sales Analytics: 15 SQL queries
-- Run 01_schema_and_data.sql first.
-- Level: Beginner -> Intermediate -> Advanced
-- =====================================================

-- ---------- BEGINNER: joins, filters, aggregates ----------

-- Q1. Total revenue from delivered orders
SELECT ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered';

-- Q2. Number of orders by status
SELECT status, COUNT(*) AS total_orders
FROM orders
GROUP BY status
ORDER BY total_orders DESC;

-- Q3. Revenue by product category
SELECT c.category_name,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM order_items oi
JOIN orders o     ON o.order_id = oi.order_id
JOIN products p   ON p.product_id = oi.product_id
JOIN categories c ON c.category_id = p.category_id
WHERE o.status = 'Delivered'
GROUP BY c.category_name
ORDER BY revenue DESC;

-- Q4. Top 5 best-selling products by quantity
SELECT p.product_name, SUM(oi.quantity) AS units_sold
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
JOIN orders o   ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY p.product_name
ORDER BY units_sold DESC
LIMIT 5;

-- Q5. Customers who never placed an order (LEFT JOIN + IS NULL)
SELECT c.customer_id, c.name, c.city
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- ---------- INTERMEDIATE: GROUP BY + HAVING, subqueries, CTEs ----------

-- Q6. Customers who spent more than the average customer (subquery)
WITH customer_spend AS (
    SELECT o.customer_id,
           SUM(oi.quantity * oi.unit_price) AS spend
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'Delivered'
    GROUP BY o.customer_id
)
SELECT c.name, ROUND(cs.spend, 2) AS spend
FROM customer_spend cs
JOIN customers c ON c.customer_id = cs.customer_id
WHERE cs.spend > (SELECT AVG(spend) FROM customer_spend)
ORDER BY cs.spend DESC;

-- Q7. Cities with more than 100000 total revenue (HAVING)
SELECT c.city,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY c.city
HAVING SUM(oi.quantity * oi.unit_price) > 100000
ORDER BY revenue DESC;

-- Q8. Average order value (AOV) per customer
SELECT c.name,
       COUNT(DISTINCT o.order_id) AS orders_placed,
       ROUND(SUM(oi.quantity * oi.unit_price) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'Delivered'
GROUP BY c.name
ORDER BY avg_order_value DESC;

-- Q9. Return rate per category
SELECT c.category_name,
       ROUND(100.0 * SUM(CASE WHEN o.status = 'Returned' THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS return_rate_pct
FROM order_items oi
JOIN orders o     ON o.order_id = oi.order_id
JOIN products p   ON p.product_id = oi.product_id
JOIN categories c ON c.category_id = p.category_id
GROUP BY c.category_name
ORDER BY return_rate_pct DESC;

-- Q10. Products that were never sold
SELECT p.product_id, p.product_name
FROM products p
WHERE NOT EXISTS (
    SELECT 1 FROM order_items oi WHERE oi.product_id = p.product_id
);

-- ---------- ADVANCED: window functions ----------

-- Q11. Rank customers by spend (RANK)
WITH spend AS (
    SELECT o.customer_id, SUM(oi.quantity * oi.unit_price) AS total_spend
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'Delivered'
    GROUP BY o.customer_id
)
SELECT c.name,
       ROUND(s.total_spend, 2) AS total_spend,
       RANK() OVER (ORDER BY s.total_spend DESC) AS spend_rank
FROM spend s
JOIN customers c ON c.customer_id = s.customer_id;

-- Q12. Top 2 products in every category (ROW_NUMBER + PARTITION BY)
WITH product_revenue AS (
    SELECT c.category_name, p.product_name,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN orders o     ON o.order_id = oi.order_id
    JOIN products p   ON p.product_id = oi.product_id
    JOIN categories c ON c.category_id = p.category_id
    WHERE o.status = 'Delivered'
    GROUP BY c.category_name, p.product_name
),
ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY category_name ORDER BY revenue DESC) AS rn
    FROM product_revenue
)
SELECT category_name, product_name, ROUND(revenue, 2) AS revenue
FROM ranked
WHERE rn <= 2
ORDER BY category_name, rn;

-- Q13. Monthly revenue with month-over-month growth (LAG)
WITH monthly AS (
    SELECT SUBSTR(o.order_date, 1, 7) AS month,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'Delivered'
    GROUP BY SUBSTR(o.order_date, 1, 7)
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- Q14. Running (cumulative) revenue through the year
WITH monthly AS (
    SELECT SUBSTR(o.order_date, 1, 7) AS month,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'Delivered'
    GROUP BY SUBSTR(o.order_date, 1, 7)
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2) AS running_total
FROM monthly
ORDER BY month;

-- Q15. Repeat customers: placed 2+ orders, with first and last order date
SELECT c.name,
       COUNT(*) AS orders_placed,
       MIN(o.order_date) AS first_order,
       MAX(o.order_date) AS last_order
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.name
HAVING COUNT(*) >= 2
ORDER BY orders_placed DESC;

-- Note: SUBSTR(order_date,1,7) works on SQLite/MySQL for 'YYYY-MM-DD' text.
-- On MySQL you can also use DATE_FORMAT(order_date, '%Y-%m').
