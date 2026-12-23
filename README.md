# Retail Sales Analysis (SQL)

Analysis of the Superstore Sales dataset (Kaggle) using SQLite and DB Browser for SQLite.

## Tables
`customers`, `products`, `orders`, `order_items`

## Key numbers
| Metric | Value |
|---|---|
| Total sales | 2,261,255.41 |
| Total orders | 4,922 |
| Average order value | 459.42 |

## Findings
- **Categories:** Technology leads with 36.6% of sales, followed by Furniture (32.2%) and Office Supplies (31.2%).
- **Yearly trend:** Sales dipped 4.2% in 2016, then grew 30.6% in 2017 and 20.3% in 2018. 2018 was about 51% higher than 2015.
- **Sub-categories:** 8 sell more than the average sub-category. Phones (327,782.45) and Chairs (322,541.36) lead.
- **States:** California (446,306.46), New York (306,361.15) and Texas (168,572.53) are the top three.
- **Customers:** 294 spend more than the average customer. The top one is Sean Miller (25,043.05).
- **Top product:** Canon imageCLASS 2200 Advanced Copier (61,599.82).
- **Shipping (average days):** Same Day 0.0, First Class 2.2, Second Class 3.2, Standard Class 5.0.

## SQL used
Joins, `GROUP BY`, `HAVING`, subqueries, CTEs and window functions (`RANK`, `ROW_NUMBER`, `LAG`, running totals).

## Files
- `queries.sql`: 13 business questions and their queries
- `cleaning_log.md`: data preparation notes
