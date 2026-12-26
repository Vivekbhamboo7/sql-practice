-- Q39: How many orders were placed in each calendar month?
-- Keep the year so January in different years stays separate.
SELECT strftime('%Y-%m', order_date) AS month, COUNT(*) AS orders_placed
FROM orders
GROUP BY month
ORDER BY month;

-- Q40: How many days elapsed between each repeat customer's first and last orders?
SELECT customer_id, CAST(julianday(MAX(order_date)) - julianday(MIN(order_date)) AS INTEGER) AS days_elapsed
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY days_elapsed DESC, customer_id;

-- Q41: Which orders fall in the last 30 calendar days of the sample?
-- The latest day counts as one, so include the preceding 29 days.
SELECT order_id, customer_id, order_date
FROM orders
WHERE order_date >= date((SELECT MAX(order_date) FROM orders), '-29 days')
ORDER BY order_date, order_id;

-- Q42: Which weekdays attract the most orders? SQLite numbers Sunday 0 through Saturday 6.
SELECT strftime('%w', order_date) AS weekday, COUNT(*) AS orders_placed
FROM orders
GROUP BY weekday
ORDER BY orders_placed DESC, weekday;

-- Q43: How many orders had been placed by the end of each order date?
-- Group first so orders on the same day share a single closing total.
SELECT order_date, COUNT(*) AS daily_orders,
       SUM(COUNT(*)) OVER (ORDER BY order_date) AS cumulative_orders
FROM orders
GROUP BY order_date
ORDER BY order_date;
