-- Basic filtering: WHERE, AND/OR, IN, BETWEEN, LIKE, ORDER BY, LIMIT

-- Q01: List premium customers from Pune or Delhi, newest signup first.
-- Explanation: AND binds tighter than OR, so parentheses group the city choices.
SELECT customer_id, first_name, last_name, city, signup_date
FROM customers
WHERE segment = 'premium' AND (city = 'Pune' OR city = 'Delhi')
ORDER BY signup_date DESC;

-- Q02: Products priced between 1000 and 3000, cheapest first.
-- Explanation: BETWEEN is inclusive on both ends.
SELECT product_name, category, unit_price
FROM products
WHERE unit_price BETWEEN 1000 AND 3000
ORDER BY unit_price ASC;

-- Q03: Customers whose email domain is example.com and first name starts with A.
-- Explanation: LIKE with % matches any suffix; 'A%' means starts with A.
SELECT first_name, last_name, email
FROM customers
WHERE email LIKE '%@example.com' AND first_name LIKE 'A%'
ORDER BY first_name;

-- Q04: Orders paid by UPI or card that were delivered.
-- Explanation: IN is cleaner than chained ORs for a fixed value list.
SELECT order_id, order_date, payment_method, status
FROM orders
WHERE payment_method IN ('upi', 'card') AND status = 'delivered'
ORDER BY order_date;

-- Q05: The 5 most expensive products still in stock.
-- Explanation: Filter stock first, sort descending, then LIMIT.
SELECT product_name, category, unit_price, stock_qty
FROM products
WHERE stock_qty > 0
ORDER BY unit_price DESC
LIMIT 5;

-- Q06: Distinct cities our customers come from, alphabetically.
-- Explanation: DISTINCT removes duplicate city rows.
SELECT DISTINCT city
FROM customers
ORDER BY city;
