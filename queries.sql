-- Retail Sales Analysis | SQLite
-- Dataset: Superstore Sales (Kaggle)
-- Tables: customers, products, orders, order_items

-- Q1. What are the overall business numbers?
SELECT ROUND(SUM(sales),2) AS total_sales,
       COUNT(DISTINCT order_id) AS total_orders,
       ROUND(SUM(sales)/COUNT(DISTINCT order_id),2) AS avg_order_value
FROM order_items;

-- Q2. Which categories bring in the most sales?
SELECT p.category, ROUND(SUM(oi.sales),2) AS total_sales
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY total_sales DESC;

-- Q3. Who are the top 10 customers by sales?
SELECT c.customer_name, c.segment, ROUND(SUM(oi.sales),2) AS total_sales
FROM customers c
JOIN orders o       ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
GROUP BY c.customer_id
ORDER BY total_sales DESC
LIMIT 10;

-- Q4. Which states have more than 20,000 in sales?
SELECT o.state, o.region, ROUND(SUM(oi.sales),2) AS total_sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.state, o.region
HAVING SUM(oi.sales) > 20000
ORDER BY total_sales DESC;

-- Q5. How many days does shipping take, by ship mode?
SELECT ship_mode,
       ROUND(AVG(julianday(ship_date) - julianday(order_date)),1) AS avg_days_to_ship
FROM orders
GROUP BY ship_mode;

-- Q6. Which sub-categories sell more than the average sub-category?
WITH sub_totals AS (
  SELECT p.sub_category, SUM(oi.sales) AS total_sales
  FROM order_items oi
  JOIN products p ON p.product_id = oi.product_id
  GROUP BY p.sub_category
)
SELECT sub_category, ROUND(total_sales,2) AS total_sales
FROM sub_totals
WHERE total_sales > (SELECT AVG(total_sales) FROM sub_totals)
ORDER BY total_sales DESC;

-- Q7. Which customers spend more than the average customer?
WITH customer_totals AS (
  SELECT o.customer_id, SUM(oi.sales) AS total_sales
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  GROUP BY o.customer_id
)
SELECT c.customer_name, ROUND(ct.total_sales,2) AS total_sales
FROM customer_totals ct
JOIN customers c ON c.customer_id = ct.customer_id
WHERE ct.total_sales > (SELECT AVG(total_sales) FROM customer_totals)
ORDER BY ct.total_sales DESC;

-- Q8. Which customers placed more than 5 orders?
SELECT customer_name
FROM customers
WHERE customer_id IN (
  SELECT customer_id
  FROM orders
  GROUP BY customer_id
  HAVING COUNT(*) > 5
);

-- Q9. Rank customers by sales within each segment.
WITH customer_totals AS (
  SELECT c.customer_name, c.segment, SUM(oi.sales) AS total_sales
  FROM customers c
  JOIN orders o       ON o.customer_id = c.customer_id
  JOIN order_items oi ON oi.order_id   = o.order_id
  GROUP BY c.customer_id
)
SELECT segment, customer_name, ROUND(total_sales,2) AS total_sales,
       RANK() OVER (PARTITION BY segment ORDER BY total_sales DESC) AS rank_in_segment
FROM customer_totals;

-- Q10. Monthly sales with running total and month-over-month % change.
WITH monthly AS (
  SELECT strftime('%Y-%m', o.order_date) AS month, SUM(oi.sales) AS sales
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  GROUP BY month
)
SELECT month,
       ROUND(sales,2) AS sales,
       ROUND(SUM(sales) OVER (ORDER BY month),2) AS running_total,
       ROUND(100.0 * (sales - LAG(sales) OVER (ORDER BY month))
             / LAG(sales) OVER (ORDER BY month),1) AS mom_change_pct
FROM monthly;

-- Q11. What are the top 3 products in each category?
WITH product_totals AS (
  SELECT p.category, p.product_name, SUM(oi.sales) AS total_sales
  FROM order_items oi
  JOIN products p ON p.product_id = oi.product_id
  GROUP BY p.category, p.product_id
),
ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY category ORDER BY total_sales DESC) AS rn
  FROM product_totals
)
SELECT category, product_name, ROUND(total_sales,2) AS total_sales
FROM ranked
WHERE rn <= 3;

-- Q12. How much did sales grow each year?
WITH yearly AS (
  SELECT strftime('%Y', o.order_date) AS year, SUM(oi.sales) AS sales
  FROM orders o
  JOIN order_items oi ON oi.order_id = o.order_id
  GROUP BY year
)
SELECT year, ROUND(sales,2) AS sales,
       ROUND(100.0 * (sales - LAG(sales) OVER (ORDER BY year))
             / LAG(sales) OVER (ORDER BY year),1) AS yoy_growth_pct
FROM yearly;

-- Q13. What share of total sales does each category contribute?
SELECT p.category,
       ROUND(SUM(oi.sales),2) AS total_sales,
       ROUND(100.0 * SUM(oi.sales) / (SELECT SUM(sales) FROM order_items), 1) AS pct_of_total
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY pct_of_total DESC;