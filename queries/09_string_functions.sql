-- Q44: Build each customer's full name and uppercase city label.
-- String concatenation with || joins columns; UPPER normalizes text casing.
SELECT customer_id,
       first_name || ' ' || last_name AS full_name,
       UPPER(city) AS city_upper
FROM customers
ORDER BY customer_id;

-- Q45: Extract the email domain for each customer and count customers per domain.
-- INSTR locates '@' and SUBSTR returns everything after it.
SELECT LOWER(SUBSTR(email, INSTR(email, '@') + 1)) AS email_domain,
       COUNT(*) AS customer_count
FROM customers
GROUP BY email_domain
ORDER BY customer_count DESC, email_domain;

-- Q46: List the five products with the longest product names.
-- LENGTH measures character length in SQLite strings.
SELECT product_id, product_name, LENGTH(product_name) AS name_length
FROM products
ORDER BY name_length DESC, product_name
LIMIT 5;

-- Q47: Format product categories as URL-friendly lowercase slugs.
-- REPLACE swaps spaces for hyphens; LOWER ensures consistent casing.
SELECT DISTINCT category,
       LOWER(REPLACE(category, ' ', '-')) AS category_slug
FROM products
ORDER BY category;

-- Q48: Mask the local part of each customer's email address for display.
-- Keep only the first character before '@' and preserve the domain.
SELECT customer_id,
       SUBSTR(email, 1, 1) || '***' || SUBSTR(email, INSTR(email, '@')) AS masked_email
FROM customers
ORDER BY customer_id;
