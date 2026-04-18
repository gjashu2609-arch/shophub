use shophub;

-- Customer 360-degree View

SELECT
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    p.product_category_name,
    oi.price,
    oi.freight_value,
    op.payment_type,
    op.payment_value,
    r.review_score,
    r.review_comment_message
FROM customers c
JOIN orders o          ON c.customer_id  = o.customer_id
JOIN order_items oi    ON o.order_id     = oi.order_id
JOIN products p        ON oi.product_id  = p.product_id
JOIN order_payments op ON o.order_id     = op.order_id
LEFT JOIN order_reviews r ON o.order_id  = r.order_id
ORDER BY o.order_purchase_timestamp DESC
LIMIT 20;

-- Customers who bought electronics but never book

SELECT DISTINCT
    c.customer_unique_id,
    c.customer_city,
    c.customer_state
FROM customers c
JOIN orders o       ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p     ON oi.product_id = p.product_id
WHERE p.product_category_name LIKE '%eletronico%'

AND c.customer_unique_id NOT IN (

    SELECT DISTINCT c2.customer_unique_id
    FROM customers c2
    JOIN orders o2       ON c2.customer_id = o2.customer_id
    JOIN order_items oi2 ON o2.order_id    = oi2.order_id
    JOIN products p2     ON oi2.product_id = p2.product_id
    WHERE p2.product_category_name LIKE '%livro%'
)
ORDER BY c.customer_state
LIMIT 20;

-- Sellers best-selling product per category

WITH seller_category_sales AS (
    SELECT
        s.seller_id,
        s.seller_city,
        s.seller_state,
        p.product_category_name          AS category,
        oi.product_id,
        COUNT(*)                         AS times_sold,
        ROUND(SUM(oi.price), 2)         AS total_revenue,
        RANK() OVER (
            PARTITION BY s.seller_id, p.product_category_name
            ORDER BY SUM(oi.price) DESC
        )                                AS rank_in_category
    FROM sellers s
    JOIN order_items oi ON s.seller_id   = oi.seller_id
    JOIN products p     ON oi.product_id = p.product_id
    WHERE p.product_category_name IS NOT NULL
    GROUP BY
        s.seller_id,
        s.seller_city,
        s.seller_state,
        p.product_category_name,
        oi.product_id
)
SELECT
    seller_id,
    seller_city,
    seller_state,
    category,
    product_id,
    times_sold,
    total_revenue
FROM seller_category_sales
WHERE rank_in_category = 1
ORDER BY total_revenue DESC
LIMIT 20;

-- Products frequently bought together

SELECT
    oi1.product_id   AS product_1,oi2.product_id AS product_2,p1.product_category_name AS category_1,
    p2.product_category_name AS category_2,COUNT(*) AS times_bought_together
FROM order_items oi1
JOIN order_items oi2
    ON  oi1.order_id   = oi2.order_id
    AND oi1.product_id < oi2.product_id
JOIN products p1 ON oi1.product_id = p1.product_id
JOIN products p2 ON oi2.product_id = p2.product_id
GROUP BY
    oi1.product_id,
    oi2.product_id,
    p1.product_category_name,
    p2.product_category_name
HAVING COUNT(*) > 1
ORDER BY times_bought_together DESC
LIMIT 20;

-- Orders with shipping delays


SELECT
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_estimated_delivery_date,
    o.order_delivered_customer_date,
    DATEDIFF(
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date
    )                                    AS days_delayed,
    c.customer_city,
    c.customer_state,
    s.seller_city                        AS seller_city,
    s.seller_state                       AS seller_state,
    r.review_score
FROM orders o
JOIN customers c    ON o.customer_id  = c.customer_id
JOIN order_items oi ON o.order_id     = oi.order_id
JOIN sellers s      ON oi.seller_id   = s.seller_id
LEFT JOIN order_reviews r ON o.order_id = r.order_id
WHERE
    o.order_delivered_customer_date IS NOT NULL
    AND o.order_estimated_delivery_date IS NOT NULL
    AND o.order_delivered_customer_date > o.order_estimated_delivery_date
ORDER BY days_delayed DESC
LIMIT 20;