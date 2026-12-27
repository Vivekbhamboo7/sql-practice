-- Q49: Classify each order's status as completed, in progress, or unsuccessful.
-- Simple CASE groups multiple statuses into high-level reporting buckets.
SELECT order_id, status,
       CASE
           WHEN status = 'delivered' THEN 'completed'
           WHEN status IN ('placed', 'shipped') THEN 'in_progress'
           ELSE 'unsuccessful'
       END AS outcome_group
FROM orders
ORDER BY order_id;

-- Q50: Count delivered versus non-delivered orders for each payment method.
-- Conditional aggregation sums 1/0 CASE expressions inside GROUP BY.
SELECT payment_method,
       SUM(CASE WHEN status = 'delivered' THEN 1 ELSE 0 END) AS delivered_orders,
       SUM(CASE WHEN status <> 'delivered' THEN 1 ELSE 0 END) AS other_orders
FROM orders
GROUP BY payment_method
ORDER BY delivered_orders DESC, payment_method;

-- Q51: Flag products that need restocking based on current inventory levels.
-- Ordered WHEN branches classify stock into low, medium, and healthy bands.
SELECT product_id, product_name, stock_qty,
       CASE
           WHEN stock_qty <= 10 THEN 'low'
           WHEN stock_qty <= 30 THEN 'medium'
           ELSE 'healthy'
       END AS stock_band
FROM products
ORDER BY stock_qty, product_id;

-- Q52: Label each employee as a manager, individual contributor, or top leader.
-- Combine IS NULL with EXISTS to distinguish roles without extra joins.
SELECT e.employee_id, e.first_name || ' ' || e.last_name AS employee_name,
       CASE
           WHEN e.manager_id IS NULL THEN 'top_leader'
           WHEN EXISTS (SELECT 1 FROM employees r WHERE r.manager_id = e.employee_id) THEN 'manager'
           ELSE 'individual_contributor'
       END AS role_type
FROM employees e
ORDER BY e.employee_id;

-- Q53: Calculate each line item's net total and label whether a discount applied.
-- CASE can sit alongside arithmetic expressions in the same SELECT list.
SELECT order_item_id, order_id,
       ROUND(quantity * unit_price * (1 - discount_pct / 100.0), 2) AS net_amount,
       CASE WHEN discount_pct > 0 THEN 'discounted' ELSE 'full_price' END AS pricing_type
FROM order_items
ORDER BY order_item_id;
