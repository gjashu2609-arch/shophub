USE shophub;
SET SQL_SAFE_UPDATES = 0;
set sql_mode = '';

SELECT 'orders - null approved_at' AS issue,
    COUNT(*) AS count
FROM orders
WHERE order_approved_at IS NULL

UNION ALL

SELECT 'orders - null delivery date',
    COUNT(*)
FROM orders
WHERE order_delivered_customer_date IS NULL

UNION ALL


SELECT 'products - null category',
    COUNT(*)
FROM products
WHERE product_category_name IS NULL

UNION ALL


SELECT 'products - null weight',
    COUNT(*)
FROM products
WHERE product_weight_g IS NULL

UNION ALL

SELECT 'customers - duplicates',
    COUNT(*) - COUNT(DISTINCT customer_unique_id)
FROM customers

UNION ALL

SELECT 'orders - no items',
    COUNT(*)
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE oi.order_id IS NULL

UNION ALL

SELECT 'orders - no payment',
    COUNT(*)
FROM orders o
LEFT JOIN order_payments op ON o.order_id = op.order_id
WHERE op.order_id IS NULL

UNION ALL

SELECT 'order_items - negative price',
    COUNT(*)
FROM order_items
WHERE price < 0

UNION ALL

SELECT 'reviews - invalid score',
    COUNT(*)
FROM order_reviews
WHERE review_score NOT BETWEEN 1 AND 5

UNION ALL

SELECT 'orders - delivered before purchase',
    COUNT(*)
FROM orders
WHERE order_delivered_customer_date < order_purchase_timestamp

UNION ALL

SELECT 'orders - future dates',
    COUNT(*)
FROM orders
WHERE order_purchase_timestamp > NOW()

UNION ALL

SELECT 'order_items - orphan records',
    COUNT(*)
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- filling the incorrect date to null value to alter the table
UPDATE orders
SET order_approved_at = NULL
WHERE order_approved_at = '0000-00-00 00:00:00';

UPDATE orders
SET order_delivered_carrier_date = NULL
WHERE order_delivered_carrier_date = '0000-00-00 00:00:00';

UPDATE orders
SET order_delivered_customer_date = NULL
WHERE order_delivered_customer_date = '0000-00-00 00:00:00';

UPDATE orders
SET order_estimated_delivery_date = NULL
WHERE order_estimated_delivery_date = '0000-00-00 00:00:00';


ALTER TABLE order_items
    ADD CONSTRAINT chk_price
    CHECK (price >= 0);

ALTER TABLE order_items
    ADD CONSTRAINT chk_freight
    CHECK (freight_value >= 0);

ALTER TABLE order_payments
    ADD CONSTRAINT chk_payment_value
    CHECK (payment_value >= 0);
    
SELECT order_status, COUNT(*) as count
FROM orders
GROUP BY order_status
ORDER BY count DESC;

ALTER TABLE orders
 ADD constraint chk_status 
 check (order_status IN ('delivered','shipped',
'canceled','unavailable','invoiced',
'processing','created','approved'));

