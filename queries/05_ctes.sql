-- CTEs (WITH): readable multi-step queries

-- Q24: Top 3 customers by delivered-order spend.
-- Explanation: CTE computes spend per customer once; outer query just sorts and limits.
WITH customer_spend AS (
    SELECT o.customer_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS spend
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'delivered'
    GROUP BY o.customer_id
)
SELECT c.first_name || ' ' || c.last_name AS customer, ROUND(cs.spend, 2) AS total_spend
FROM customer_spend cs
JOIN customers c ON c.customer_id = cs.customer_id
ORDER BY cs.spend DESC
LIMIT 3;

-- Q25: Orders whose total value is above the average order value.
-- Explanation: First CTE totals each order; second computes the average of those totals.
WITH order_totals AS (
    SELECT order_id,
           SUM(quantity * unit_price * (1 - discount_pct / 100.0)) AS total
    FROM order_items
    GROUP BY order_id
),
avg_total AS (
    SELECT AVG(total) AS avg_order_value FROM order_totals
)
SELECT ot.order_id, ROUND(ot.total, 2) AS order_total,
       ROUND(at.avg_order_value, 2) AS avg_order_value
FROM order_totals ot, avg_total at
WHERE ot.total > at.avg_order_value
ORDER BY ot.total DESC;

-- Q26: Repeat vs one-time customers among delivered orders.
-- Explanation: CTE counts delivered orders per customer; CASE buckets them in the outer query.
WITH delivered_counts AS (
    SELECT customer_id, COUNT(*) AS n
    FROM orders
    WHERE status = 'delivered'
    GROUP BY customer_id
)
SELECT CASE WHEN n > 1 THEN 'repeat' ELSE 'one-time' END AS customer_type,
       COUNT(*) AS customers
FROM delivered_counts
GROUP BY customer_type
ORDER BY customers DESC;

-- Q27: Category revenue share (%) of total delivered revenue.
-- Explanation: CTE for category revenue, scalar subquery over it for the grand total.
WITH category_revenue AS (
    SELECT p.category,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS revenue
    FROM order_items oi
    JOIN products p ON p.product_id = oi.product_id
    JOIN orders o   ON o.order_id = oi.order_id
    WHERE o.status = 'delivered'
    GROUP BY p.category
)
SELECT category,
       ROUND(revenue, 2) AS revenue,
       ROUND(revenue * 100.0 / (SELECT SUM(revenue) FROM category_revenue), 1) AS pct_of_total
FROM category_revenue
ORDER BY revenue DESC;
