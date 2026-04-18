# ShopHub Data Dictionary

## customers
| Column | Type | Description |
|---|---|---|
| customer_id | VARCHAR(50) PK | Unique ID per order (one customer can have multiple) |
| customer_unique_id | VARCHAR(50) | True unique customer identifier |
| customer_zip_code | VARCHAR(10) | Customer zip code |
| customer_city | VARCHAR(100) | Customer city |
| customer_state | CHAR(2) | Brazilian state abbreviation |

## orders
| Column | Type | Description |
|---|---|---|
| order_id | VARCHAR(50) PK | Unique order identifier |
| customer_id | VARCHAR(50) FK | Links to customers table |
| order_status | VARCHAR(20) | delivered/shipped/canceled etc |
| order_purchase_timestamp | DATETIME | When customer placed order |
| order_approved_at | DATETIME | When payment was approved |
| order_delivered_carrier_date | DATETIME | When handed to carrier |
| order_delivered_customer_date | DATETIME | When customer received it |
| order_estimated_delivery_date | DATETIME | Promised delivery date |

## order_items
| Column | Type | Description |
|---|---|---|
| order_id | VARCHAR(50) FK | Links to orders |
| order_item_id | INT | Item number within order |
| product_id | VARCHAR(50) FK | Links to products |
| seller_id | VARCHAR(50) FK | Links to sellers |
| price | DECIMAL(10,2) | Item price in BRL |
| freight_value | DECIMAL(10,2) | Shipping cost in BRL |

## products
| Column | Type | Description |
|---|---|---|
| product_id | VARCHAR(50) PK | Unique product identifier |
| product_category_name | VARCHAR(100) | Product category in Portuguese |
| product_weight_g | DECIMAL | Weight in grams |

## sellers
| Column | Type | Description |
|---|---|---|
| seller_id | VARCHAR(50) PK | Unique seller identifier |
| seller_zip_code | VARCHAR(10) | Seller zip code |
| seller_city | VARCHAR(100) | Seller city |
| seller_state | CHAR(2) | Brazilian state |

## order_payments
| Column | Type | Description |
|---|---|---|
| order_id | VARCHAR(50) FK | Links to orders |
| payment_sequential | INT | Payment number (split payments) |
| payment_type | VARCHAR(20) | credit_card/boleto/voucher/debit_card |
| payment_installments | INT | Number of installments |
| payment_value | DECIMAL(10,2) | Amount paid in BRL |

## order_reviews
| Column | Type | Description |
|---|---|---|
| review_id | VARCHAR(50) PK | Unique review identifier |
| order_id | VARCHAR(50) FK | Links to orders |
| review_score | TINYINT | Rating 1-5 |
| review_comment_title | VARCHAR(100) | Review title |
| review_comment_message | TEXT | Full review text |

## geolocation
| Column | Type | Description |
|---|---|---|
| geolocation_zip_code | VARCHAR(10) | Brazilian zip code |
| geolocation_lat | DECIMAL(10,8) | Latitude coordinate |
| geolocation_lng | DECIMAL(11,8) | Longitude coordinate |
| geolocation_city | VARCHAR(100) | City name |
| geolocation_state | CHAR(2) | State abbreviation |
