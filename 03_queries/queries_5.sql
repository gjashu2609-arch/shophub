use shophub;

-- 7-day Moving Average of Daily Order Count

WITH daily_orders AS (
    SELECT
        DATE(order_purchase_timestamp)  AS order_date,
        COUNT(*)                        AS daily_count
    FROM orders
    WHERE order_status = 'delivered'
    GROUP BY DATE(order_purchase_timestamp)
)
SELECT
    order_date,
    daily_count,
    ROUND(
        AVG(daily_count) OVER (
            ORDER BY order_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    )                                   AS moving_avg_7day,
    SUM(daily_count) OVER (
        ORDER BY order_date
    )                                   AS running_total
FROM daily_orders
ORDER BY order_date;

-- Gap between consecutive orders per customer

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.order_purchase_timestamp,
        LAG(o.order_purchase_timestamp) OVER (
            PARTITION BY c.customer_unique_id
            ORDER BY o.order_purchase_timestamp
        )                               AS prev_order_date
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
)
SELECT
    customer_unique_id,
    order_id,
    order_purchase_timestamp        AS current_order_date,
    prev_order_date,
    DATEDIFF(
        order_purchase_timestamp,
        prev_order_date
    )                               AS days_between_orders
FROM customer_orders
WHERE prev_order_date IS NOT NULL
ORDER BY days_between_orders DESC
LIMIT 20;

-- Top 3 Sellers by Revenue per State

WITH seller_revenue AS (
    SELECT
        s.seller_id,
        s.seller_state,
        s.seller_city,
        ROUND(SUM(oi.price), 2)        AS total_revenue,
        COUNT(DISTINCT oi.order_id)    AS total_orders,
        RANK() OVER (
            PARTITION BY s.seller_state
            ORDER BY SUM(oi.price) DESC
        )                              AS state_rank
    FROM sellers s
    JOIN order_items oi ON s.seller_id = oi.seller_id
    JOIN orders o       ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY s.seller_id, s.seller_state, s.seller_city
)
SELECT
    seller_state,
    seller_id,
    seller_city,
    total_revenue,
    total_orders,
    state_rank
FROM seller_revenue
WHERE state_rank <= 3
ORDER BY seller_state, state_rank;


-- Running Total of Revenue with % of Grand Total

WITH daily_revenue AS (
    SELECT
        DATE(o.order_purchase_timestamp)  AS order_date,
        ROUND(SUM(op.payment_value), 2)   AS daily_revenue
    FROM orders o
    JOIN order_payments op ON o.order_id = op.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY DATE(o.order_purchase_timestamp)
),
revenue_with_running AS (
    SELECT
        order_date,
        daily_revenue,
        SUM(daily_revenue) OVER (
            ORDER BY order_date
        )                                  AS running_total,
        SUM(daily_revenue) OVER ()         AS grand_total
    FROM daily_revenue
)
SELECT
    order_date,
    daily_revenue,
    running_total,
    grand_total,
    ROUND(
        daily_revenue * 100.0 / grand_total,
        4
    )                                      AS pct_of_grand_total,
    ROUND(
        running_total * 100.0 / grand_total,
        2
    )                                      AS cumulative_pct
FROM revenue_with_running
ORDER BY order_date;
