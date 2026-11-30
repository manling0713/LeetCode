# Write your MySQL query statement below
SELECT customer_id
    , COUNT(order_id) AS total_orders
    , ROUND(SUM(CASE WHEN HOUR(order_timestamp) BETWEEN 11 AND 13 THEN 1
        WHEN HOUR(order_timestamp) BETWEEN 18 AND 20 THEN 1 
        ELSE 0 END)/COUNT(order_id), 2)*100 AS peak_hour_percentage
    , ROUND(AVG(order_rating), 2) AS average_rating
FROM restaurant_orders
GROUP BY customer_id
HAVING COUNT(order_id) >= 3
    AND SUM(CASE WHEN HOUR(order_timestamp) BETWEEN 11 AND 13 THEN 1
        WHEN HOUR(order_timestamp) BETWEEN 18 AND 20 THEN 1 ELSE 0 END)/COUNT(order_id) >= 0.6
    AND ROUND(AVG(order_rating), 2) >= 4
    AND SUM(CASE WHEN order_rating IS NOT NULL THEN 1 ELSE 0 END)/COUNT(order_id) >= 0.5
ORDER BY average_rating DESC, customer_id DESC