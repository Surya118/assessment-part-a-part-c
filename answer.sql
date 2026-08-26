-- Product Snapshot Comparison
-- Comparison key: product_id

-- 1. Price Changes
SELECT
    y.product_id,
    y.product_name,
    y.price AS old_price,
    t.price AS new_price
FROM products_yesterday y
INNER JOIN products_today t
    ON y.product_id = t.product_id
WHERE
    y.price <> t.price
    OR (y.price IS NULL AND t.price IS NOT NULL)
    OR (y.price IS NOT NULL AND t.price IS NULL);


-- 2. New Products
SELECT
    t.product_id,
    t.product_name,
    t.price,
    t.status
FROM products_today t
WHERE NOT EXISTS (
    SELECT 1
    FROM products_yesterday y
    WHERE y.product_id = t.product_id
);


-- 3. Missing Products
SELECT
    y.product_id,
    y.product_name,
    y.price,
    y.status
FROM products_yesterday y
WHERE NOT EXISTS (
    SELECT 1
    FROM products_today t
    WHERE t.product_id = y.product_id
);


-- 4. Status Changes
SELECT
    y.product_id,
    y.product_name,
    y.status AS old_status,
    t.status AS new_status
FROM products_yesterday y
INNER JOIN products_today t
    ON y.product_id = t.product_id
WHERE
    y.status <> t.status
    OR (y.status IS NULL AND t.status IS NOT NULL)
    OR (y.status IS NOT NULL AND t.status IS NULL);
