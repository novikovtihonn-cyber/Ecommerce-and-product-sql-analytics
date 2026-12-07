-- ============================================================================
-- WINDOW FUNCTIONS, CUMULATIVE REVENUE & USER SESSIONIZATION (PostgreSQL)
-- ============================================================================

-- 1. Cumulative Customer Spend (Running LTV)
-- Business Goal: Track each customer's cumulative spending progression across
-- consecutive orders using a CTE and an unbounded window function.
WITH order_costs AS (
    SELECT
        o.customer_id,
        o.order_id,
        o.order_created_time,
        SUM(oi.price) AS order_total_price
    FROM orders AS o
    JOIN order_items AS oi USING (order_id)
    GROUP BY o.customer_id, o.order_id, o.order_created_time
)
SELECT
    customer_id,
    order_id,
    order_created_time,
    order_total_price,
    SUM(order_total_price) OVER (
        PARTITION BY customer_id
        ORDER BY order_created_time ASC
    ) AS cumulative_spend
FROM order_costs
ORDER BY customer_id ASC, order_created_time ASC;


-- 2. Monthly Category Revenue & Historical Prior-Month Cumulative Total
-- Business Goal: Calculate monthly revenue per product category alongside the
-- cumulative revenue generated strictly in all preceding months.
WITH monthly_category_sales AS (
    SELECT
        CAST(DATE_TRUNC('month', o.order_created_time) AS DATE) AS category_month,
        p.product_category_name,
        SUM(oi.price) AS monthly_revenue
    FROM orders AS o
    JOIN order_items AS oi USING (order_id)
    JOIN products AS p USING (product_id)
    GROUP BY DATE_TRUNC('month', o.order_created_time), p.product_category_name
)
SELECT
    category_month,
    product_category_name,
    monthly_revenue,
    COALESCE(
        SUM(monthly_revenue) OVER (
            PARTITION BY product_category_name
            ORDER BY category_month
            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
        ),
        0
    ) AS total_revenue_before_this_month
FROM monthly_category_sales
ORDER BY product_category_name, category_month;


-- 3. Clickstream User Event Sessionization (30-Minute Inactivity Timeout)
-- Business Goal: Group raw user clickstream events into distinct behavioral sessions
-- by detecting gaps exceeding 30 minutes using LAG() and cumulative window sums.
WITH events_with_lag AS (
    SELECT
        customer_id,
        event_timestamp,
        LAG(event_timestamp) OVER (
            PARTITION BY customer_id
            ORDER BY event_timestamp
        ) AS prev_event_time
    FROM customer_actions
),
session_boundaries AS (
    SELECT
        customer_id,
        event_timestamp,
        CASE
            WHEN prev_event_time IS NULL
                 OR (event_timestamp - prev_event_time) > INTERVAL '30 minutes'
                THEN 1
            ELSE 0
        END AS is_new_session
    FROM events_with_lag
),
sessions AS (
    SELECT
        customer_id,
        event_timestamp,
        SUM(is_new_session) OVER (
            PARTITION BY customer_id
            ORDER BY event_timestamp
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS session_num
    FROM session_boundaries
)
SELECT
    customer_id,
    event_timestamp,
    CONCAT(customer_id, '_', session_num) AS session_id
FROM sessions
ORDER BY customer_id, event_timestamp;
