-- Date functions, CASE, deduplication, interview favourites

-- Q34: Customers who signed up in 2025, with signup month name-ish label.
-- Explanation: strftime('%Y') filters the year; '%Y-%m' gives a sortable month label.
SELECT first_name, last_name, signup_date, strftime('%Y-%m', signup_date) AS signup_month
FROM customers
WHERE strftime('%Y', signup_date) = '2025'
ORDER BY signup_date;

-- Q35: Orders placed in the last 90 days of the dataset (relative to the max order date).
-- Explanation: date(max, '-90 days') keeps the query correct whenever it is run on this data.
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE order_date >= date((SELECT MAX(order_date) FROM orders), '-90 days')
ORDER BY order_date;

-- Q36: Bucket products into price bands with CASE and count each band.
-- Explanation: CASE evaluates top-down; the first matching WHEN wins.
SELECT CASE
           WHEN unit_price < 1000 THEN 'budget (<1000)'
           WHEN unit_price < 3000 THEN 'mid (1000-2999)'
           ELSE 'premium (3000+)'
       END AS price_band,
       COUNT(*) AS products
FROM products
GROUP BY price_band
ORDER BY MIN(unit_price);

-- Q37: Find duplicate customer emails if any existed (deduplication check).
-- Explanation: GROUP BY email HAVING COUNT > 1 is the standard duplicate-finder;
-- the seed has none, so this returns a single summary row instead of zero rows.
SELECT COUNT(*) AS duplicate_email_groups
FROM (
    SELECT email FROM customers GROUP BY email HAVING COUNT(*) > 1
);

-- Q38: Latest order per customer (dedupe to one row per customer).
-- Explanation: ROW_NUMBER partitioned by customer, newest first, keep rn = 1.
SELECT customer, order_id, order_date, status
FROM (
    SELECT c.first_name || ' ' || c.last_name AS customer,
           o.order_id, o.order_date, o.status,
           ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY o.order_date DESC, o.order_id DESC) AS rn
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
)
WHERE rn = 1
ORDER BY order_date DESC;
