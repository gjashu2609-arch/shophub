use shophub;

-- Customers who spent more than average in their state

WITH customer_spending AS (
    SELECT
        c.customer_unique_id,
        c.customer_state,
        c.customer_city,
        ROUND(SUM(op.payment_value), 2) AS total_spent
    FROM customers c
    JOIN orders o          ON c.customer_id = o.customer_id
    JOIN order_payments op ON o.order_id    = op.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id, c.customer_state, c.customer_city
),
state_averages AS (
    SELECT
        customer_state,
        ROUND(AVG(total_spent), 2) AS avg_state_spending
    FROM customer_spending
    GROUP BY customer_state
)
SELECT
    cs.customer_unique_id,
    cs.customer_state,
    cs.customer_city,
    cs.total_spent,
    sa.avg_state_spending,
    ROUND(cs.total_spent - sa.avg_state_spending, 2) AS above_average_by
FROM customer_spending cs
JOIN state_averages sa ON cs.customer_state = sa.customer_state
WHERE cs.total_spent > sa.avg_state_spending
ORDER BY above_average_by DESC
LIMIT 20;

-- 2nd highest revenue product per category

WITH product_revenue AS (
    SELECT
        p.product_category_name          AS category,
        oi.product_id,
        ROUND(SUM(oi.price), 2)         AS total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY p.product_category_name
            ORDER BY SUM(oi.price) DESC
        )                                AS revenue_rank
    FROM order_items oi
    JOIN products p ON oi.product_id = p.product_id
    WHERE p.product_category_name IS NOT NULL
    GROUP BY p.product_category_name, oi.product_id
)
SELECT
    category,
    product_id,
    total_revenue,
    revenue_rank
FROM product_revenue
WHERE revenue_rank = 2
ORDER BY total_revenue DESC;

--  Recursive CTE for category hierarchy

-- first create a category hierarchy table
CREATE TABLE IF NOT EXISTS product_categories (
    category_id     INT PRIMARY KEY AUTO_INCREMENT,
    category_name   VARCHAR(100),
    parent_id       INT,
    FOREIGN KEY (parent_id) REFERENCES product_categories(category_id)
);

-- insert sample hierarchy
INSERT INTO product_categories (category_name, parent_id) VALUES
('Electronics',          NULL),
('Computers',            1),
('Laptops',              2),
('Gaming Laptops',       3),
('Mobile Phones',        1),
('Smartphones',          5),
('Fashion',              NULL),
('Clothing',             7),
('Men Clothing',         8),
('Women Clothing',       8);

-- recursive CTE to show full hierarchy
WITH RECURSIVE category_tree AS (
    -- base case: top level categories
    SELECT
        category_id,
        category_name,
        parent_id,
        category_name   AS full_path,
        0               AS depth
    FROM product_categories
    WHERE parent_id IS NULL

    UNION ALL

    -- recursive case: child categories
    SELECT
        c.category_id,
        c.category_name,
        c.parent_id,
        CONCAT(ct.full_path, ' → ', c.category_name) AS full_path,
        ct.depth + 1                                   AS depth
    FROM product_categories c
    JOIN category_tree ct ON c.parent_id = ct.category_id
)
SELECT
    category_id,
    CONCAT(REPEAT('  ', depth), category_name) AS category_hierarchy,
    full_path,
    depth
FROM category_tree
ORDER BY full_path;

-- Customers with purchases in 3+ consecutive months

WITH customer_months AS (
    SELECT
        c.customer_unique_id,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS purchase_month,
        DENSE_RANK() OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
        )                                                 AS month_rank
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY
        c.customer_unique_id,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
),
consecutive_check AS (
    SELECT
        customer_unique_id,
        purchase_month,
        month_rank,
        -- subtract rank from month to find consecutive groups
        DATE_SUB(
            STR_TO_DATE(CONCAT(purchase_month, '-01'), '%Y-%m-%d'),
            INTERVAL month_rank MONTH
        ) AS consecutive_group
    FROM customer_months
),
consecutive_counts AS (
    SELECT
        customer_unique_id,
        consecutive_group,
        COUNT(*) AS consecutive_months,
        MIN(purchase_month) AS start_month,
        MAX(purchase_month) AS end_month
    FROM consecutive_check
    GROUP BY customer_unique_id, consecutive_group
    HAVING COUNT(*) >= 3
)
SELECT
    customer_unique_id,
    start_month,
    end_month,
    consecutive_months
FROM consecutive_counts
ORDER BY consecutive_months DESC
LIMIT 20;