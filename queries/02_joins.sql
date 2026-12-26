-- Joins: INNER, LEFT, self-join, multi-table

-- Q07: Each order with the customer's name and city.
-- Explanation: INNER JOIN keeps only orders that match a customer (all of them here).
SELECT o.order_id, o.order_date, c.first_name || ' ' || c.last_name AS customer, c.city
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
ORDER BY o.order_id;

-- Q08: Every product and how many times it was ordered, including never-ordered products.
-- Explanation: LEFT JOIN keeps products with no order_items; COUNT of the joined key gives 0 for them.
SELECT p.product_name, COUNT(oi.order_item_id) AS times_ordered
FROM products p
LEFT JOIN order_items oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY times_ordered DESC, p.product_name;

-- Q09: Line-item detail: order, customer, product, quantity and line total after discount.
-- Explanation: Four-table join; line total applies discount_pct per row.
SELECT o.order_id, c.first_name AS customer, p.product_name, oi.quantity,
       ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0), 2) AS line_total
FROM order_items oi
JOIN orders o    ON o.order_id = oi.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN products p  ON p.product_id = oi.product_id
ORDER BY o.order_id, oi.order_item_id;

-- Q10: Each employee with their manager's name (employees without a manager included).
-- Explanation: Self-join on manager_id; LEFT JOIN keeps top-level managers with NULL manager.
SELECT e.first_name || ' ' || e.last_name AS employee,
       e.department,
       m.first_name || ' ' || m.last_name AS manager
FROM employees e
LEFT JOIN employees m ON m.employee_id = e.manager_id
ORDER BY e.department, e.employee_id;

-- Q11: Customers who have never placed a delivered order.
-- Explanation: LEFT JOIN with the status filter in ON, then keep NULL matches.
SELECT c.customer_id, c.first_name, c.last_name, c.city
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.status = 'delivered'
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- Q12: Which sales employee handled each delivered order, and for which customer?
-- Explanation: Join orders to both employees and customers in one query.
SELECT o.order_id, e.first_name || ' ' || e.last_name AS handled_by,
       c.first_name || ' ' || c.last_name AS customer
FROM orders o
JOIN employees e ON e.employee_id = o.employee_id
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.status = 'delivered'
ORDER BY o.order_id;
