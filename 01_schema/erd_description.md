# ShopHub Database Schema — 3NF

## Relationships
- customers (1) → (M) orders          via customer_id
- orders    (1) → (M) order_items     via order_id
- orders    (1) → (M) order_payments  via order_id
- orders    (1) → (M) order_reviews   via order_id
- products  (1) → (M) order_items     via product_id
- sellers   (1) → (M) order_items     via seller_id
- geolocation → customers             via zip_code (reference)

## 3NF Compliance
- No partial dependencies
- No transitive dependencies
- Every non-key column depends only on the primary key