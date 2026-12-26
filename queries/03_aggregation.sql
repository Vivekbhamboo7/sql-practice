-- Aggregation: COUNT, SUM, AVG, GROUP BY, HAVING

-- Q13: Total revenue from delivered orders.
-- Explanation: Revenue = quantity * price after discount, summed over delivered orders only.
SELECT ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS delivered_revenue
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
WHERE o.status = 'delivered';

-- Q14: Number of orders and average items per order, by order status.
-- Explanation: COUNT DISTINCT counts orders; SUM(quantity)/orders gives items per order.
SELECT o.status,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(oi.quantity) * 1.0 / COUNT(DISTINCT o.order_id), 2) AS avg_items_per_order
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY o.status
ORDER BY orders DESC;

-- Q15: Revenue by product category for delivered orders, highest first.
-- Explanation: GROUP BY category after joining items to products and orders.
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS revenue
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
JOIN orders o   ON o.order_id = oi.order_id
WHERE o.status = 'delivered'
GROUP BY p.category
ORDER BY revenue DESC;

-- Q16: Customers with more than one delivered order, with their order count.
-- Explanation: HAVING filters after grouping, unlike WHERE which filters before.
SELECT c.first_name || ' ' || c.last_name AS customer, COUNT(*) AS delivered_orders
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = 'delivered'
GROUP BY c.customer_id, customer
HAVING COUNT(*) > 1
ORDER BY delivered_orders DESC;

-- Q17: Average, minimum and maximum salary by department.
-- Explanation: Multiple aggregates in one GROUP BY pass.
SELECT department,
       COUNT(*) AS headcount,
       ROUND(AVG(salary), 0) AS avg_salary,
       MIN(salary) AS min_salary,
       MAX(salary) AS max_salary
FROM employees
GROUP BY department
ORDER BY avg_salary DESC;

-- Q18: Monthly delivered-order count and revenue in 2025.
-- Explanation: strftime extracts YYYY-MM from the ISO order_date for grouping.
SELECT strftime('%Y-%m', o.order_date) AS month,
       COUNT(DISTINCT o.order_id) AS delivered_orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 2) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status = 'delivered'
GROUP BY month
ORDER BY month;
