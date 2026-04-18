SET GLOBAL local_infile = 1;
SHOW GLOBAL VARIABLES LIKE 'local_infile';
USE shophub;

LOAD DATA LOCAL INFILE 'D:/projects/ShopHub/data/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(customer_id, customer_unique_id, customer_zip_code, customer_city, customer_state);

-- 2. geolocation
LOAD DATA LOCAL INFILE 'D:/projects/ShopHub/data/olist_geolocation_dataset.csv'
INTO TABLE geolocation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(geolocation_zip_code, geolocation_lat, geolocation_lng, geolocation_city, geolocation_state);

-- 3. products
LOAD DATA LOCAL INFILE 'D:/projects/ShopHub/data/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_id, product_category_name, product_name_length, product_description_length,
 product_photos_qty, product_weight_g, product_length_cm, product_height_cm, product_width_cm);

-- 4. sellers
LOAD DATA LOCAL INFILE 'D:/projects/ShopHub/data/olist_sellers_dataset.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(seller_id, seller_zip_code, seller_city, seller_state);

-- 5. orders
LOAD DATA LOCAL INFILE 'D:/projects/ShopHub/data/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, order_status, order_purchase_timestamp, order_approved_at,
 order_delivered_carrier_date, order_delivered_customer_date, order_estimated_delivery_date);

-- 6. order_items
LOAD DATA LOCAL INFILE 'D:/projects/ShopHub/data/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value);

-- 7. order_payments
LOAD DATA LOCAL INFILE 'D:/projects/ShopHub/data/olist_order_payments_dataset.csv'
INTO TABLE order_payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, payment_sequential, payment_type, payment_installments, payment_value);

-- 8. order_reviews
LOAD DATA LOCAL INFILE 'D:/projects/ShopHub/data/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(review_id, order_id, review_score, review_comment_title, review_comment_message,
 review_creation_date, review_answer_timestamp);

SELECT 'customers'      AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'orders',                        COUNT(*) FROM orders
UNION ALL
SELECT 'order_items',                   COUNT(*) FROM order_items
UNION ALL
SELECT 'products',                      COUNT(*) FROM products
UNION ALL
SELECT 'sellers',                       COUNT(*) FROM sellers
UNION ALL
SELECT 'order_payments',                COUNT(*) FROM order_payments
UNION ALL
SELECT 'order_reviews',                 COUNT(*) FROM order_reviews
UNION ALL
SELECT 'geolocation',                   COUNT(*) FROM geolocation;