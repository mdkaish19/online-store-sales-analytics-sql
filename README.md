# Online Store Sales Analytics (SQL Project)

**Goal:** Analyse sales, customers and products of an online store using pure SQL.

**Database:** 5 tables: `customers`, `categories`, `products`, `orders`, `order_items`
(20 customers, 15 products, 90 orders, 179 order lines, year 2025).

**Skills shown:** JOINs (INNER/LEFT), GROUP BY + HAVING, subqueries, CTEs,
CASE WHEN, window functions (RANK, ROW_NUMBER, LAG, running total).

## How to run
1. Install MySQL 8 (or use https://sqliteonline.com for zero setup).
2. Run `01_schema_and_data.sql` to create tables and load data.
3. Run queries from `02_queries.sql` one by one.

## Business questions answered
- Total revenue, revenue by category and by city
- Best-selling products, products/customers with no sales
- Top customers, average order value, repeat customers
- Return rate per category
- Month-over-month growth and cumulative revenue

## Key insights (fill in after running the queries)
- Which category earns the most revenue?
- Which city and which customers drive sales?
- Which category has the highest return rate?

## Next steps
Connect the output of Q3, Q13 to Power BI / Excel and add a dashboard screenshot.
