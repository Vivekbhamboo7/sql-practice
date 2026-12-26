-- Subqueries: scalar, IN, EXISTS, correlated, nth-highest

-- Q19: Products priced above the average product price.
-- Explanation: Scalar subquery computes AVG once; outer query compares each row to it.
SELECT product_name, category, unit_price
FROM products
WHERE unit_price > (SELECT AVG(unit_price) FROM products)
ORDER BY unit_price DESC;

-- Q20: Customers who ordered a product from the Electronics category.
-- Explanation: IN-subquery collects customer ids from a three-table join; DISTINCT avoids repeats.
SELECT first_name, last_name, city
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT o.customer_id
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE p.category = 'Electronics' AND o.status = 'delivered'
)
ORDER BY last_name;

-- Q21: Employees earning more than their department's average salary.
-- Explanation: Correlated subquery re-runs per employee, filtered to their department.
SELECT e.first_name || ' ' || e.last_name AS employee, e.department, e.salary
FROM employees e
WHERE e.salary > (
    SELECT AVG(salary) FROM employees WHERE department = e.department
)
ORDER BY e.department, e.salary DESC;

-- Q22: Second-highest salary in the company (classic interview question).
-- Explanation: MAX below the overall MAX handles ties correctly, unlike LIMIT/OFFSET on rows.
SELECT MAX(salary) AS second_highest_salary
FROM employees
WHERE salary < (SELECT MAX(salary) FROM employees);

-- Q23: Customers who placed at least one cancelled or returned order.
-- Explanation: EXISTS stops at the first matching order per customer.
SELECT c.first_name, c.last_name, c.city
FROM customers c
WHERE EXISTS (
    SELECT 1 FROM orders o
    WHERE o.customer_id = c.customer_id AND o.status IN ('cancelled', 'returned')
)
ORDER BY c.last_name;
