use shophub ;

-- demonstrate successful transaction  -- commit
START TRANSACTION;

INSERT INTO order_reviews (
    review_id, order_id, review_score,
    review_comment_title, review_comment_message,
    review_creation_date, review_answer_timestamp
)
VALUES (
    'test_review_001',
    (SELECT order_id FROM orders LIMIT 1),
    5,
    'Great product',
    'Very happy with my purchase',
    NOW(), NOW()
);

SELECT * FROM order_reviews WHERE review_id = 'test_review_001';

COMMIT;


-- demonstrate ROLLBACK 
START TRANSACTION;

INSERT INTO order_reviews (
    review_id, order_id, review_score,
    review_comment_title, review_comment_message,
    review_creation_date, review_answer_timestamp
)
VALUES (
    'test_review_002',
    (SELECT order_id FROM orders LIMIT 1),
    1,
    'Bad product',
    'Very unhappy',
    NOW(), NOW()
);

-- verify it exists before rollback
SELECT * FROM order_reviews WHERE review_id = 'test_review_002';

-- undo the insert
ROLLBACK;

-- verify it's gone
SELECT * FROM order_reviews WHERE review_id = 'test_review_002';

-- order_items referencing non-existent orders
SELECT 'orphan order_items → orders' AS issue,
    COUNT(*) AS count
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

-- order_items referencing non-existent products
SELECT 'orphan order_items → products',
    COUNT(*)
FROM order_items oi
LEFT JOIN products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

-- order_items referencing non-existent sellers
SELECT 'orphan order_items → sellers',
    COUNT(*)
FROM order_items oi
LEFT JOIN sellers s ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

-- order_payments referencing non-existent orders
SELECT 'orphan order_payments → orders',
    COUNT(*)
FROM order_payments op
LEFT JOIN orders o ON op.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

-- order_reviews referencing non-existent orders
SELECT 'orphan order_reviews → orders',
    COUNT(*)
FROM order_reviews r
LEFT JOIN orders o ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

-- no orphan records


-- these are conversion funnel leaks
SELECT
    c.customer_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_state;

-- summary count
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN o.order_id IS NULL THEN 1 ELSE 0 END) AS never_ordered,
    ROUND(
        SUM(CASE WHEN o.order_id IS NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS pct_never_ordered
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id;

-- orders where payment_value != sum of order items
SELECT
    o.order_id,
    ROUND(SUM(oi.price + oi.freight_value), 2)  AS items_total,
    ROUND(SUM(op.payment_value), 2)              AS payment_total,
    ROUND(
        SUM(op.payment_value) -
        SUM(oi.price + oi.freight_value),
        2
    )                                            AS difference
FROM orders o
JOIN order_items    oi ON o.order_id = oi.order_id
JOIN order_payments op ON o.order_id = op.order_id
GROUP BY o.order_id
HAVING ABS(
    SUM(op.payment_value) -
    SUM(oi.price + oi.freight_value)
) > 0.01
ORDER BY ABS(difference) DESC
LIMIT 20;

