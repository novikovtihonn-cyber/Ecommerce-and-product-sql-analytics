-- ============================================================================
-- E-COMMERCE SALES, CUSTOMER SEGMENTATION & COHORT REVENUE ANALYSIS (PostgreSQL)
-- ============================================================================

-- 1. Delivery SLA & Order Filtering
-- Business Goal: Retrieve completed (non-returned) orders created after Jan 5, 2024,
-- where the estimated delivery window falls between 5 and 10 days from order creation.
SELECT
    order_id,
    order_status,
    order_created_time
FROM orders
WHERE order_created_time >= '2024-01-05'
  AND order_estimated_delivery_time BETWEEN order_created_time + INTERVAL '5 days'
                                        AND order_created_time + INTERVAL '10 days'
  AND order_delivered_customer_time IS NOT NULL
  AND order_status != 'Returned'
ORDER BY order_created_time DESC;


-- 2. Regional Brand Availability (Multi-Table JOIN)
-- Business Goal: Identify all unique product brands successfully delivered to customers
-- in a specific target city using case-insensitive pattern matching.
SELECT DISTINCT
    p.product_brand
FROM customers AS c
JOIN orders AS o ON c.customer_id = o.customer_id
JOIN order_items AS oi ON o.order_id = oi.order_id
JOIN products AS p ON oi.product_id = p.product_id
WHERE c.customer_city ILIKE '%москва%'
  AND o.order_status = 'Delivered'
ORDER BY p.product_brand DESC;


-- 3. Order Cancellation & Return Rate by City
-- Business Goal: Evaluate regional logistics quality by calculating total orders,
-- returned orders, and return rate percentage per city.
SELECT
    customer_city,
    COUNT(order_id) AS total_orders,
    COUNT(CASE WHEN order_status = 'Returned' THEN order_id END) AS canceled_orders,
    ROUND(
        COUNT(CASE WHEN order_status = 'Returned' THEN order_id END) * 100.0 / COUNT(order_id),
        2
    ) AS cancel_rate_percent
FROM customers
JOIN orders USING (customer_id)
GROUP BY customer_city
ORDER BY cancel_rate_percent DESC;


-- 4. Customer Acquisition Segmentation (New vs. Returning)
-- Business Goal: Determine each customer's first purchase date using a CTE
-- and classify users into acquisition cohorts based on a cutoff date.
WITH customer_first_order AS (
    SELECT
        customer_id,
        MIN(order_created_time) AS first_order_date
    FROM orders
    GROUP BY customer_id
)
SELECT
    customer_id,
    first_order_date,
    CASE
        WHEN first_order_date > '2024-02-01' THEN 'New Customer'
        ELSE 'Returning Customer'
    END AS customer_segment
FROM customer_first_order
ORDER BY first_order_date;
