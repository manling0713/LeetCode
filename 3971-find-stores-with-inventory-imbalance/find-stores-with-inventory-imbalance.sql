# Write your MySQL query statement below
WITH valid_invent AS(
    SELECT store_id
    FROM inventory
    GROUP BY store_id
    HAVING COUNT(product_name) >= 3
), exp_prod AS(
    SELECT store_id
        , product_name 
        , quantity
        , price
        , RANK() OVER(PARTITION BY store_id ORDER BY price DESC) AS exp_rank
    FROM inventory
    WHERE store_id IN (SELECT * FROM valid_invent)
), cheap_prod AS(
    SELECT store_id
        , product_name
        , quantity
        , price
        , RANK() OVER(PARTITION BY store_id ORDER BY price) AS cheap_rank
    FROM inventory
    WHERE store_id IN (SELECT * FROM valid_invent)
), exp_rank_table AS (
    SELECT store_id
        , product_name AS most_exp_product
        , quantity
        , price
    FROM exp_prod
    WHERE exp_rank = 1
), cheap_rank_table AS (
    SELECT store_id
        , product_name AS cheapest_product 
        , quantity
    FROM cheap_prod
    WHERE cheap_rank = 1
)

SELECT s.store_id
    , store_name
    , location
    , most_exp_product
    , cheapest_product
    , ROUND(c.quantity/e.quantity, 2) AS imbalance_ratio
FROM exp_rank_table e
INNER JOIN cheap_rank_table c
ON e.store_id = c.store_id
    AND e.quantity < c.quantity
LEFT JOIN stores s
ON s.store_id = e.store_id
ORDER BY imbalance_ratio DESC, store_name





