CREATE DATABASE IF NOT EXISTS olist;
USE olist;

-- QUERY 1: Monthly & Cumulative Delivered Revenue Trend

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(SUM(oi.price), 2) AS monthly_revenue
    FROM olist.orders o
    JOIN olist.order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp IS NOT NULL
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)
SELECT
    order_month,
    total_orders,
    monthly_revenue,
    ROUND(SUM(monthly_revenue) OVER (ORDER BY order_month), 2) AS cumulative_revenue
FROM monthly_sales
ORDER BY order_month;

-- QUERY 2: Top 10 Product Categories by Delivered Revenue

SELECT
    COALESCE(ct.product_category_name_english, p.product_category_name, 'Unknown') AS category_name,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(oi.order_item_id) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM olist.orders o
JOIN olist.order_items oi
    ON o.order_id = oi.order_id
JOIN olist.products p
    ON oi.product_id = p.product_id
LEFT JOIN olist.category_translation ct
    ON p.product_category_name = ct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY COALESCE(ct.product_category_name_english, p.product_category_name, 'Unknown')
ORDER BY total_revenue DESC
LIMIT 10;


-- QUERY 3: State-wise Delivered Revenue & Order Volume

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM olist.orders o
JOIN olist.customers c
    ON o.customer_id = c.customer_id
JOIN olist.order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_revenue DESC;

-- QUERY 4: Payment Method Breakdown & Installment Behavior

SELECT
    op.payment_type,
    COUNT(DISTINCT op.order_id) AS total_orders,
    ROUND(SUM(op.payment_value), 2) AS total_payment_value,
    ROUND(AVG(op.payment_installments), 2) AS avg_installments
FROM olist.orders o
JOIN olist.order_payments op
    ON o.order_id = op.order_id
WHERE o.order_status = 'delivered'
  AND op.payment_type <> 'not_defined'
GROUP BY op.payment_type
ORDER BY total_payment_value DESC;

-- QUERY 5: Late Delivery Impact on Customer Review Scores

WITH delivery_reviews AS (
    SELECT
        o.order_id,
        CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'Late'
            ELSE 'On Time / Early'
        END AS delivery_status,
        r.review_score
    FROM olist.orders o
    LEFT JOIN olist.order_reviews r
        ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)
SELECT
    delivery_status,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(COUNT(DISTINCT order_id) * 100.0 / SUM(COUNT(DISTINCT order_id)) OVER (), 2) AS order_share_pct,
    ROUND(AVG(review_score), 2) AS avg_review_score
FROM delivery_reviews
GROUP BY delivery_status;

-- QUERY 6: Top 10 Sellers by Delivered Revenue (Memory-Safe Aggregation)

WITH delivered_items AS (
    SELECT
        oi.seller_id,
        COUNT(DISTINCT oi.order_id) AS delivered_orders,
        ROUND(SUM(oi.price), 2) AS seller_revenue
    FROM olist.orders o
    JOIN olist.order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.seller_id
)
SELECT
    di.seller_id,
    s.seller_state,
    s.seller_city,
    di.delivered_orders,
    di.seller_revenue
FROM delivered_items di
LEFT JOIN olist.sellers s
    ON di.seller_id = s.seller_id
ORDER BY di.seller_revenue DESC
LIMIT 10;