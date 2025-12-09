-- =========================================
-- 1. Top 10 users by total spending
SELECT u.user_id, u.first_name, u.last_name, SUM(o.total_amount) AS total_spent
FROM users u
JOIN orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.first_name, u.last_name
ORDER BY total_spent DESC
LIMIT 10;

-- 2. Total sales per product category
SELECT p.category, SUM(o.total_amount) AS total_sales
FROM products p
JOIN orders o ON p.product_id = o.product_id
GROUP BY p.category
ORDER BY total_sales DESC;

-- 3. Top 5 products by quantity sold
SELECT p.product_name, SUM(o.quantity) AS total_quantity
FROM products p
JOIN orders o ON p.product_id = o.product_id
GROUP BY p.product_name
ORDER BY total_quantity DESC
LIMIT 5;

-- 4. Average order value per user
SELECT u.user_id, AVG(o.total_amount) AS avg_order_value
FROM users u
JOIN orders o ON u.user_id = o.user_id
GROUP BY u.user_id
ORDER BY avg_order_value DESC
LIMIT 10;

-- 5. Total orders per country
SELECT u.country, COUNT(o.order_id) AS total_orders
FROM users u
JOIN orders o ON u.user_id = o.user_id
GROUP BY u.country
ORDER BY total_orders DESC;

-- 6. Most expensive product in each category
SELECT category, product_name, price
FROM (
    SELECT category, product_name, price,
           RANK() OVER (PARTITION BY category ORDER BY price DESC) AS rnk
    FROM products
) t
WHERE rnk = 1;

-- 7. Users who have ordered more than 10 times
SELECT u.user_id, u.first_name, u.last_name, COUNT(o.order_id) AS orders_count
FROM users u
JOIN orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.first_name, u.last_name
HAVING COUNT(o.order_id) > 10;

-- 8. Orders in last 30 days
SELECT *
FROM orders
WHERE order_date >= (CURRENT_DATE - INTERVAL '30 days');

-- 9. Total revenue per month
SELECT STRFTIME(order_date, '%Y-%m') AS month, SUM(total_amount) AS revenue
FROM orders
GROUP BY month
ORDER BY month;

-- 10. CTE: Top 10 users by spending
WITH user_spending AS (
    SELECT u.user_id, u.first_name, u.last_name, SUM(o.total_amount) AS total_spent
    FROM users u
    JOIN orders o ON u.user_id = o.user_id
    GROUP BY u.user_id, u.first_name, u.last_name
)
SELECT * FROM user_spending
ORDER BY total_spent DESC
LIMIT 10;

-- 11. User rank by total spending
SELECT user_id, first_name, last_name, SUM(total_amount) AS total_spent,
       RANK() OVER (ORDER BY SUM(total_amount) DESC) AS rank
FROM orders o
JOIN users u ON u.user_id = o.user_id
GROUP BY user_id, first_name, last_name;

-- 12. Rolling average of total_amount over last 5 orders per user
SELECT user_id, order_date, total_amount,
       AVG(total_amount) OVER (PARTITION BY user_id ORDER BY order_date ROWS BETWEEN 4 PRECEDING AND CURRENT ROW) AS rolling_avg
FROM orders;

-- 13. Products never ordered
SELECT * 
FROM products p
LEFT JOIN orders o ON p.product_id = o.product_id
WHERE o.order_id IS NULL;

-- 14. Top 5 countries by revenue
SELECT u.country, SUM(o.total_amount) AS revenue
FROM users u
JOIN orders o ON u.user_id = o.user_id
GROUP BY u.country
ORDER BY revenue DESC
LIMIT 5;

-- 15. User first and last order date
SELECT user_id, MIN(order_date) AS first_order, MAX(order_date) AS last_order
FROM orders
GROUP BY user_id;

-- 16. Average quantity per product
SELECT product_id, AVG(quantity) AS avg_quantity
FROM orders
GROUP BY product_id;

-- 17. Top 10 orders by amount
SELECT * 
FROM orders
ORDER BY total_amount DESC
LIMIT 10;

-- 18. Total sales per day
SELECT DATE(order_date) AS day, SUM(total_amount) AS revenue
FROM orders
GROUP BY day
ORDER BY day;

-- 19. Users who spent more than average
WITH avg_spent AS (
    SELECT AVG(total_amount) AS avg_total
    FROM orders
)
SELECT u.user_id, u.first_name, SUM(o.total_amount) AS user_total
FROM users u
JOIN orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.first_name
HAVING SUM(o.total_amount) > (SELECT avg_total FROM avg_spent);

-- 20. Subquery: top 3 users by spending
SELECT *
FROM users u
WHERE u.user_id IN (
    SELECT user_id
    FROM orders
    GROUP BY user_id
    ORDER BY SUM(total_amount) DESC
    LIMIT 3
);

-- 21. Top 5 categories by revenue
SELECT p.category, SUM(o.total_amount) AS total_sales
FROM products p
JOIN orders o ON p.product_id = o.product_id
GROUP BY p.category
ORDER BY total_sales DESC
LIMIT 5;

-- 22. Top 5 users by number of orders
SELECT u.user_id, u.first_name, COUNT(o.order_id) AS orders_count
FROM users u
JOIN orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.first_name
ORDER BY orders_count DESC
LIMIT 5;

-- 23. Total revenue per product
SELECT p.product_name, SUM(o.total_amount) AS revenue
FROM products p
JOIN orders o ON p.product_id = o.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;

-- 24. Average order value per month
SELECT STRFTIME(order_date, '%Y-%m') AS month, AVG(total_amount) AS avg_order_value
FROM orders
GROUP BY month
ORDER BY month;

-- 25. Top user per country
WITH country_user AS (
    SELECT u.country, u.user_id, SUM(o.total_amount) AS total_spent,
           RANK() OVER (PARTITION BY u.country ORDER BY SUM(o.total_amount) DESC) AS rnk
    FROM users u
    JOIN orders o ON u.user_id = o.user_id
    GROUP BY u.country, u.user_id
)
SELECT country, user_id, total_spent
FROM country_user
WHERE rnk = 1;

-- 26. Users with more than 3 orders of same product
SELECT user_id, product_id, COUNT(*) AS orders_count
FROM orders
GROUP BY user_id, product_id
HAVING COUNT(*) > 3;

-- 27. Full outer join of users and orders
SELECT u.user_id, u.first_name, o.order_id, o.total_amount
FROM users u
FULL OUTER JOIN orders o ON u.user_id = o.user_id
LIMIT 20;

-- 28. Users who never ordered
SELECT *
FROM users u
LEFT JOIN orders o ON u.user_id = o.user_id
WHERE o.order_id IS NULL;

-- 29. Top 3 products per category by revenue
WITH product_revenue AS (
    SELECT p.category, p.product_id, p.product_name, SUM(o.total_amount) AS revenue,
           RANK() OVER (PARTITION BY p.category ORDER BY SUM(o.total_amount) DESC) AS rnk
    FROM products p
    JOIN orders o ON p.product_id = o.product_id
    GROUP BY p.category, p.product_id, p.product_name
)
SELECT category, product_id, product_name, revenue
FROM product_revenue
WHERE rnk <= 3;

-- 30. Orders with previous order amount (LAG)
SELECT order_id, user_id, order_date, total_amount,
       LAG(total_amount) OVER (PARTITION BY user_id ORDER BY order_date) AS prev_order
FROM orders;

-- 31. Orders with next order amount (LEAD)
SELECT order_id, user_id, order_date, total_amount,
       LEAD(total_amount) OVER (PARTITION BY user_id ORDER BY order_date) AS next_order
FROM orders;

-- 32. Correlated subquery: users above average spending
SELECT u.user_id, u.first_name,
       (SELECT SUM(o2.total_amount) FROM orders o2 WHERE o2.user_id = u.user_id) AS total_spent
FROM users u
WHERE (SELECT SUM(o2.total_amount) FROM orders o2 WHERE o2.user_id = u.user_id) >
      (SELECT AVG(total_amount) FROM orders);

-- 33. Total revenue by week
SELECT STRFTIME(order_date, '%Y-%W') AS week, SUM(total_amount) AS revenue
FROM orders
GROUP BY week
ORDER BY week;

-- 34. Total quantity sold per category
SELECT p.category, SUM(o.quantity) AS total_quantity
FROM products p
JOIN orders o ON p.product_id = o.product_id
GROUP BY p.category
ORDER BY total_quantity DESC;

-- 35. Users ranked by total number of orders
SELECT user_id, COUNT(order_id) AS total_orders,
       DENSE_RANK() OVER (ORDER BY COUNT(order_id) DESC) AS rank
FROM orders
GROUP BY user_id;

-- 36. Average order value per user with CTE
WITH user_avg AS (
    SELECT user_id, AVG(total_amount) AS avg_order
    FROM orders
    GROUP BY user_id
)
SELECT * FROM user_avg
ORDER BY avg_order DESC
LIMIT 10;

-- 37. Products with orders above average quantity
WITH avg_qty AS (
    SELECT AVG(quantity) AS avg_quantity FROM orders
)
SELECT product_id, SUM(quantity) AS total_quantity
FROM orders
GROUP BY product_id
HAVING SUM(quantity) > (SELECT avg_quantity FROM avg_qty);

-- 38. Users with orders in multiple countries (assuming shipping country is in orders)
-- (For synthetic data, just same country)
SELECT user_id, COUNT(DISTINCT user_id) AS countries_count
FROM users u
JOIN orders o ON u.user_id = o.user_id
GROUP BY user_id
HAVING COUNT(DISTINCT user_id) > 1;

-- 39. Total revenue per user per month
SELECT user_id, STRFTIME(order_date, '%Y-%m') AS month, SUM(total_amount) AS revenue
FROM orders
GROUP BY user_id, month
ORDER BY user_id, month;

-- 40. Products ordered by top user
WITH top_user AS (
    SELECT user_id
    FROM orders
    GROUP BY user_id
    ORDER BY SUM(total_amount) DESC
    LIMIT 1
)
SELECT o.product_id, p.product_name, SUM(o.total_amount) AS revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id
WHERE o.user_id = (SELECT user_id FROM top_user)
GROUP BY o.product_id, p.product_name
ORDER BY revenue DESC;

-- 41. Count of orders per product
SELECT product_id, COUNT(*) AS order_count
FROM orders
GROUP BY product_id
ORDER BY order_count DESC;

-- 42. Total revenue per category per month
SELECT p.category, STRFTIME(o.order_date, '%Y-%m') AS month, SUM(o.total_amount) AS revenue
FROM products p
JOIN orders o ON p.product_id = o.product_id
GROUP BY p.category, month
ORDER BY p.category, month;

-- 43. Users with consecutive orders above 1000
WITH user_orders AS (
    SELECT user_id, total_amount,
           LAG(total_amount) OVER (PARTITION BY user_id ORDER BY order_date) AS prev_order
    FROM orders
)
SELECT user_id, total_amount, prev_order
FROM user_orders
WHERE total_amount > 1000 AND prev_order > 1000;

-- 44. Average revenue per order per category
SELECT p.category, AVG(o.total_amount) AS avg_order_value
FROM products p
JOIN orders o ON p.product_id = o.product_id
GROUP BY p.category
ORDER BY avg_order_value DESC;

-- 45. Users with exactly 1 order
SELECT u.user_id, u.first_name
FROM users u
JOIN orders o ON u.user_id = o.user_id
GROUP BY u.user_id, u.first_name
HAVING COUNT(o.order_id) = 1;

-- 46. Total revenue using subquery per category
SELECT category,
       (SELECT SUM(o.total_amount) 
        FROM orders o JOIN products p2 ON o.product_id = p2.product_id 
        WHERE p2.category = p.category) AS revenue
FROM products p
GROUP BY category;

-- 47. Top 5 most recent orders
SELECT *
FROM orders
ORDER BY order_date DESC
LIMIT 5;

-- 48. Total quantity per user
SELECT user_id, SUM(quantity) AS total_quantity
FROM orders
GROUP BY user_id
ORDER BY total_quantity DESC;

-- 49. Cumulative revenue per user
SELECT user_id, order_date, SUM(total_amount) OVER (PARTITION BY user_id ORDER BY order_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_revenue
FROM orders;

-- 50. Top 5 products by revenue per category using CTE
WITH product_revenue AS (
    SELECT p.category, p.product_id, p.product_name, SUM(o.total_amount) AS revenue,
           RANK() OVER (PARTITION BY p.category ORDER BY SUM(o.total_amount) DESC) AS rnk
    FROM products p
    JOIN orders o ON p.product_id = o.product_id
    GROUP BY p.category, p.product_id, p.product_name
)
SELECT category, product_id, product_name, revenue
FROM product_revenue
WHERE rnk <= 5;
