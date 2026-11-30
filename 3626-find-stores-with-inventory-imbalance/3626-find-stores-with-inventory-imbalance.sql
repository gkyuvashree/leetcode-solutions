
SELECT
    s.store_id,
    s.store_name,
    s.location,
    MAX(CASE WHEN i.price = t.max_price
        THEN i.product_name END) AS most_exp_product,
    MAX(CASE WHEN i.price = t.min_price
        THEN i.product_name END) AS cheapest_product,
    ROUND(
        MAX(CASE WHEN i.price = t.min_price
            THEN i.quantity END) /
        MAX(CASE WHEN i.price = t.max_price
            THEN i.quantity END),
        2
    ) AS imbalance_ratio
FROM stores s
JOIN inventory i
    ON s.store_id = i.store_id
JOIN (
    SELECT
        store_id,
        MAX(price) AS max_price,
        MIN(price) AS min_price,
        COUNT(DISTINCT product_name) AS product_count
    FROM inventory
    GROUP BY store_id
    HAVING COUNT(DISTINCT product_name) >= 3
) t
    ON i.store_id = t.store_id
GROUP BY s.store_id, s.store_name, s.location
HAVING
    MAX(CASE WHEN i.price = t.max_price
        THEN i.quantity END)
    <
    MAX(CASE WHEN i.price = t.min_price
        THEN i.quantity END)
ORDER BY imbalance_ratio DESC, s.store_name ASC;
