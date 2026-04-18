# ShopHub Query Optimization Report

## Indexes Created
| Index | Table | Column(s) | Type |
|---|---|---|---|
| idx_orders_customer | orders | customer_id | B-tree |
| idx_orders_status | orders | order_status | B-tree |
| idx_orders_purchase_date | orders | order_purchase_timestamp | B-tree |
| idx_orders_delivery | orders | delivered + estimated date | B-tree |
| idx_order_items_product | order_items | product_id | B-tree |
| idx_order_items_seller | order_items | seller_id | B-tree |
| idx_payments_order | order_payments | order_id | B-tree |
| idx_products_category | products | product_category_name | B-tree |
| idx_customers_unique | customers | customer_unique_id | B-tree |
| idx_customers_state | customers | customer_state | B-tree |