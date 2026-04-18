use shophub ;

-- Month-over-Month (MoM) growth percentage
WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
        ROUND(SUM(op.payment_value), 2)                  AS revenue
    FROM orders o
    JOIN order_payments op ON o.order_id = op.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)
SELECT
    month,
    revenue,
    LAG(revenue) OVER (ORDER BY month)  AS prev_month_revenue,
    ROUND(
        CASE
            WHEN LAG(revenue) OVER (ORDER BY month) IS NULL THEN NULL
            ELSE (revenue - LAG(revenue) OVER (ORDER BY month))
                 * 100.0
                 / LAG(revenue) OVER (ORDER BY month)
        END, 2
    )                                    AS mom_growth_pct
FROM monthly_revenue
ORDER BY month;

-- top 10 products
WITH product_revenue AS (
    SELECT
        p.product_category_name                          AS category,
        oi.product_id,
        ROUND(SUM(oi.price), 2)                         AS total_revenue,
        RANK() OVER (
            PARTITION BY p.product_category_name
            ORDER BY SUM(oi.price) DESC
        )                                                AS revenue_rank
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
WHERE revenue_rank <= 10
ORDER BY category, revenue_rank;

-- customer life values

WITH customer_clv AS (
    SELECT
        c.customer_unique_id,
        c.customer_city,
        c.customer_state,
        COUNT(DISTINCT o.order_id)      AS total_orders,
        ROUND(SUM(op.payment_value), 2) AS lifetime_value
    FROM customers c
    JOIN orders o        ON c.customer_id  = o.customer_id
    JOIN order_payments op ON o.order_id   = op.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id, c.customer_city, c.customer_state
)
SELECT
    customer_unique_id,
    customer_city,
    customer_state,
    total_orders,
    lifetime_value,
    CASE
        WHEN lifetime_value >= 1000 THEN 'Gold'
        WHEN lifetime_value >= 500  THEN 'Silver'
        ELSE                             'Bronze'
    END AS clv_category
FROM customer_clv
ORDER BY lifetime_value DESC;

-- summary
SELECT
    CASE
        WHEN lifetime_value >= 1000 THEN 'Gold'
        WHEN lifetime_value >= 500  THEN 'Silver'
        ELSE                             'Bronze'
    END                          AS clv_category,
    COUNT(*)                     AS customer_count,
    ROUND(AVG(lifetime_value),2) AS avg_lifetime_value,
    ROUND(SUM(lifetime_value),2) AS total_revenue
FROM (
    SELECT
        c.customer_unique_id,
        ROUND(SUM(op.payment_value), 2) AS lifetime_value
    FROM customers c
    JOIN orders o          ON c.customer_id = o.customer_id
    JOIN order_payments op ON o.order_id    = op.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) clv
GROUP BY clv_category
ORDER BY total_revenue DESC;

set sql_mode ="";
-- sales report with rollback

SELECT
    COALESCE(DATE_FORMAT(o.order_purchase_timestamp, '%Y'), 'GRAND TOTAL') AS year,
    COALESCE(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m'), 'SUBTOTAL') AS month,
    COALESCE(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-%d'), 'SUBTOTAL') AS day,
    COUNT(DISTINCT o.order_id)      AS total_orders,
    ROUND(SUM(op.payment_value), 2) AS total_revenue
FROM orders o
JOIN order_payments op ON o.order_id = op.order_id
WHERE o.order_status = 'delivered'
    AND YEAR(o.order_purchase_timestamp) = 2018
GROUP BY
    DATE_FORMAT(o.order_purchase_timestamp, '%Y'),
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m'),
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-%d')
WITH ROLLUP
ORDER BY year, month, day;

--  seasonal pattern by category

SELECT
    p.product_category_name                              AS category,
    DATE_FORMAT(o.order_purchase_timestamp, '%m')        AS month_num,
    MONTHNAME(o.order_purchase_timestamp)                AS month_name,
    COUNT(DISTINCT o.order_id)                           AS total_orders,
    ROUND(SUM(oi.price), 2)                             AS total_revenue,
    RANK() OVER (
        PARTITION BY p.product_category_name
        ORDER BY SUM(oi.price) DESC
    )                                                    AS best_month_rank
FROM orders o
JOIN order_items oi ON o.order_id    = oi.order_id
JOIN products p    ON oi.product_id  = p.product_id
WHERE o.order_status = 'delivered'
    AND p.product_category_name IS NOT NULL
GROUP BY
    p.product_category_name,
    DATE_FORMAT(o.order_purchase_timestamp, '%m'),
    MONTHNAME(o.order_purchase_timestamp)
ORDER BY category, total_revenue DESC;
