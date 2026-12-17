# Online Store Sales Analytics (SQL Project)

**Goal:** Analyse sales, customers and products of an online store using pure SQL.

**Database:** 5 tables: `customers`, `categories`, `products`, `orders`, `order_items`
(20 customers, 15 products, 90 orders, 179 order lines, year 2025).

**Skills shown:** JOINs (INNER/LEFT), GROUP BY + HAVING, subqueries, CTEs,
CASE WHEN, window functions (RANK, ROW_NUMBER, LAG, running total).

## Tool Used: SQLite.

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
- Which category has the highest return rate?

**Solutions:**
- Top category by revenue: Home.
- Highest Return rates: Books.


<img width="1919" height="901" alt="Screenshot 2026-12-17 151741" src="https://github.com/user-attachments/assets/4d3fa4a4-f50a-48b3-b9f9-16dd1ea7386e" />

<img width="1918" height="917" alt="Screenshot 2026-12-17 152020" src="https://github.com/user-attachments/assets/91392de9-58ed-48f3-9b11-7edba9b8b1bf" />

<img width="1919" height="914" alt="Screenshot 2026-12-17 152122" src="https://github.com/user-attachments/assets/3d5124b1-eae8-4d2b-b2d1-6fbd7b693ca8" />




