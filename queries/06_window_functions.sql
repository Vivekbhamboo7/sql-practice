-- Window functions: ROW_NUMBER, RANK, DENSE_RANK, LAG/LEAD, running totals, PARTITION BY

-- Q28: Rank employees by salary within each department.
-- Explanation: PARTITION BY restarts the ranking per department; RANK leaves gaps after ties.
SELECT first_name || ' ' || last_name AS employee, department, salary,
       RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS salary_rank_in_dept
FROM employees
ORDER BY department, salary_rank_in_dept;

-- Q29: Highest-paid employee in each department.
-- Explanation: ROW_NUMBER in a subquery, then keep rn = 1 (classic top-N-per-group pattern).
SELECT employee, department, salary
FROM (
    SELECT first_name || ' ' || last_name AS employee, department, salary,
           ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) AS rn
    FROM employees
)
WHERE rn = 1
ORDER BY salary DESC;

-- Q30: Each customer's orders numbered chronologically, with days since their previous order.
-- Explanation: LAG reads the previous row in the partition; julianday diff gives the gap in days.
SELECT c.first_name AS customer, o.order_id, o.order_date,
       ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS order_number,
       CAST(julianday(o.order_date) - julianday(
           LAG(o.order_date) OVER (PARTITION BY o.customer_id ORDER BY o.order_date)
       ) AS INTEGER) AS days_since_prev_order
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
ORDER BY c.first_name, o.order_date;

-- Q31: Running total of delivered revenue by month.
-- Explanation: SUM() OVER (ORDER BY month) accumulates row by row.
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'delivered'
    GROUP BY month
)
SELECT month,
       ROUND(revenue, 2) AS monthly_revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2) AS running_total
FROM monthly
ORDER BY month;

-- Q32: Products ranked by total quantity sold, with DENSE_RANK so ties share the next rank.
-- Explanation: Aggregate first in a CTE, then rank the aggregated rows.
WITH product_sales AS (
    SELECT p.product_name, SUM(oi.quantity) AS units_sold
    FROM order_items oi
    JOIN products p ON p.product_id = oi.product_id
    JOIN orders o   ON o.order_id = oi.order_id
    WHERE o.status = 'delivered'
    GROUP BY p.product_name
)
SELECT product_name, units_sold,
       DENSE_RANK() OVER (ORDER BY units_sold DESC) AS sales_rank
FROM product_sales
ORDER BY sales_rank, product_name;

-- Q33: Next order date for each customer order (LEAD), to spot churn gaps.
-- Explanation: LEAD looks one row ahead within each customer partition; last order shows NULL.
SELECT c.first_name AS customer, o.order_id, o.order_date,
       LEAD(o.order_date) OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS next_order_date
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
ORDER BY c.first_name, o.order_date;
