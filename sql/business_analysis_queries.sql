-- ==========================================
-- E-COMMERCE BUSINESS ANALYSIS
-- Project: Brazilian E-Commerce (Olist)
-- Section 1: Overall Business Performance
-- ==========================================

USE ecommerce_analytics;

-- Query 1: Overall Business Performance

SELECT
    ROUND(SUM(price), 2) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(AVG(price), 2) AS average_item_price
FROM order_items;

-- Query 2: Overall Average Order Value

SELECT
    ROUND(SUM(price) / COUNT(DISTINCT order_id), 2)
    AS average_order_value
FROM order_items;


-- ==========================================
-- Section 2: Monthly Sales Analysis
-- ==========================================

-- Query 3: Monthly Revenue and Orders

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.price), 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY sales_month;


-- Query 4: Monthly Average Order Value

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.price), 2) AS monthly_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id), 2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY sales_month;


-- Query 5: Month-over-Month Revenue Growth

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
        SUM(oi.price) AS monthly_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
),
sales_growth AS (
    SELECT
        sales_month,
        monthly_revenue,
        LAG(monthly_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM monthly_sales
)
SELECT
    sales_month,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        (monthly_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0) * 100, 2
    ) AS growth_percentage
FROM sales_growth
ORDER BY sales_month;


-- ==========================================
-- Section 3: Customer Analysis
-- ==========================================

-- Query 6: Monthly New Customer Acquisition

WITH first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_purchase_date
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
)
SELECT
    DATE_FORMAT(first_purchase_date, '%Y-%m') AS acquisition_month,
    COUNT(*) AS new_customers
FROM first_purchase
GROUP BY DATE_FORMAT(first_purchase_date, '%Y-%m')
ORDER BY acquisition_month;


-- Query 7: One-Time vs Repeat Customer Analysis

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN total_orders = 1 THEN 1 ELSE 0 END)
        AS one_time_customers,
    SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)
        AS repeat_customers,
    ROUND(
        SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)
        / COUNT(*) * 100, 2
    ) AS repeat_customer_rate
FROM customer_orders;


-- Query 8: State-wise Unique Customer Distribution

SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(*) AS customer_records
FROM customers
GROUP BY customer_state
ORDER BY unique_customers DESC;


-- ==========================================
-- Section 4: Product Category Analysis
-- ==========================================

-- Query 9: Revenue by Product Category

SELECT
    COALESCE(ct.product_category_name_english,
             p.product_category_name,
             'Unknown') AS product_category,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY product_category
ORDER BY total_revenue DESC;


-- Query 10: Top 10 Categories by Revenue

SELECT
    COALESCE(ct.product_category_name_english,
             p.product_category_name,
             'Unknown') AS product_category,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY product_category
ORDER BY total_revenue DESC
LIMIT 10;


-- Query 11: Category-wise Average Product Price

SELECT
    COALESCE(ct.product_category_name_english,
             p.product_category_name,
             'Unknown') AS product_category,
    COUNT(*) AS total_items,
    ROUND(AVG(oi.price), 2) AS average_product_price
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY product_category
ORDER BY average_product_price DESC;


-- ==========================================
-- Section 5: Seller Performance Analysis
-- ==========================================

-- Query 12: Seller-wise Revenue and Orders

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_id, s.seller_city, s.seller_state
ORDER BY total_revenue DESC;


-- Query 13: Top 10 Sellers by Revenue

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_id, s.seller_city, s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;


-- Query 14: Top 10 Sellers by Order Volume

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY s.seller_id, s.seller_city, s.seller_state
ORDER BY total_orders DESC
LIMIT 10;


-- ==========================================
-- Section 6: Payment Analysis
-- ==========================================

-- Query 15: Payment Method Analysis

SELECT
    payment_type,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT order_id) AS unique_orders,
    ROUND(SUM(payment_value), 2) AS total_payment,
    ROUND(AVG(payment_value), 2) AS average_payment
FROM payments
GROUP BY payment_type
ORDER BY total_payment DESC;


-- Query 16: Payment Installment Analysis

SELECT
    payment_installments,
    COUNT(*) AS total_transactions,
    ROUND(SUM(payment_value), 2) AS total_payment,
    ROUND(AVG(payment_value), 2) AS average_payment
FROM payments
GROUP BY payment_installments
ORDER BY payment_installments;


-- Query 17: Year-wise Payment Method Analysis

SELECT
    YEAR(o.order_purchase_timestamp) AS order_year,
    p.payment_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(p.payment_value), 2) AS total_payment
FROM payments p
JOIN orders o
    ON p.order_id = o.order_id
GROUP BY
    YEAR(o.order_purchase_timestamp),
    p.payment_type
ORDER BY order_year, total_payment DESC;


-- ==========================================
-- Section 7: Delivery Performance Analysis
-- ==========================================

-- Query 18: Delivery Status Distribution

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- Query 19: Average Delivery Time

SELECT
    ROUND(
        AVG(DATEDIFF(
            order_delivered_customer_date,
            order_purchase_timestamp
        )), 2
    ) AS average_delivery_days,
    MIN(DATEDIFF(
        order_delivered_customer_date,
        order_purchase_timestamp
    )) AS minimum_delivery_days,
    MAX(DATEDIFF(
        order_delivered_customer_date,
        order_purchase_timestamp
    )) AS maximum_delivery_days
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;


-- Query 20: Early, On-Time and Late Delivery Analysis

SELECT
    CASE
        WHEN DATE(order_delivered_customer_date)
             < DATE(order_estimated_delivery_date)
            THEN 'Early'
        WHEN DATE(order_delivered_customer_date)
             = DATE(order_estimated_delivery_date)
            THEN 'On Time'
        ELSE 'Late'
    END AS delivery_performance,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM orders
         WHERE order_status = 'delivered'
           AND order_delivered_customer_date IS NOT NULL
           AND order_estimated_delivery_date IS NOT NULL),
        2
    ) AS percentage
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_performance
ORDER BY total_orders DESC;


-- Query 21: State-wise Average Delivery Time

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    ROUND(
        AVG(DATEDIFF(
            o.order_delivered_customer_date,
            o.order_purchase_timestamp
        )), 2
    ) AS average_delivery_days
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY average_delivery_days DESC;


-- ==========================================
-- Section 8: Customer Review & Satisfaction
-- ==========================================

-- Query 22: Review Score Distribution

SELECT
    review_score,
    COUNT(*) AS total_reviews,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM reviews),
        2
    ) AS review_percentage
FROM reviews
GROUP BY review_score
ORDER BY review_score;


-- Query 23: Overall Customer Satisfaction KPIs

SELECT
    COUNT(*) AS total_reviews,
    ROUND(AVG(review_score), 2) AS average_review_score,
    SUM(CASE WHEN review_score IN (4, 5) THEN 1 ELSE 0 END)
        AS positive_reviews,
    SUM(CASE WHEN review_score = 3 THEN 1 ELSE 0 END)
        AS neutral_reviews,
    SUM(CASE WHEN review_score IN (1, 2) THEN 1 ELSE 0 END)
        AS negative_reviews
FROM reviews;


-- Query 24: Monthly Average Review Rating

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
        AS order_month,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM reviews r
JOIN orders o
    ON r.order_id = o.order_id
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY order_month;


-- Query 25: Year-wise Customer Satisfaction

SELECT
    YEAR(o.order_purchase_timestamp) AS order_year,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score,
    SUM(CASE WHEN r.review_score IN (4, 5) THEN 1 ELSE 0 END)
        AS positive_reviews,
    SUM(CASE WHEN r.review_score IN (1, 2) THEN 1 ELSE 0 END)
        AS negative_reviews
FROM reviews r
JOIN orders o
    ON r.order_id = o.order_id
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY order_year;


-- ==========================================
-- Section 9: Advanced SQL Analysis
-- ==========================================

-- Query 26: Cumulative Monthly Revenue using Window Function

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
            AS sales_month,
        SUM(oi.price) AS monthly_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)
SELECT
    sales_month,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(
        SUM(monthly_revenue) OVER (
            ORDER BY sales_month
        ), 2
    ) AS cumulative_revenue
FROM monthly_sales
ORDER BY sales_month;


-- Query 27: Top 10 Products by Revenue using DENSE_RANK

WITH product_revenue AS (
    SELECT
        p.product_id,
        COALESCE(ct.product_category_name_english,
                 p.product_category_name,
                 'Unknown') AS product_category,
        SUM(oi.price) AS total_revenue
    FROM order_items oi
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY p.product_id, product_category
),
product_ranking AS (
    SELECT
        product_id,
        product_category,
        total_revenue,
        DENSE_RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM product_revenue
)
SELECT
    product_id,
    product_category,
    ROUND(total_revenue, 2) AS total_revenue,
    revenue_rank
FROM product_ranking
WHERE revenue_rank <= 10
ORDER BY revenue_rank;


-- Query 28: Customer RFM Analysis

WITH customer_metrics AS (
    SELECT
        c.customer_unique_id,
        DATEDIFF(
            (SELECT MAX(order_purchase_timestamp) FROM orders),
            MAX(o.order_purchase_timestamp)
        ) AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency,
        ROUND(SUM(oi.price), 2) AS monetary_value
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
)
SELECT
    customer_unique_id,
    recency_days,
    frequency,
    monetary_value
FROM customer_metrics
ORDER BY monetary_value DESC
LIMIT 20;


-- File write test

-- ==========================================
-- Section 10: RFM Customer Segmentation
-- ==========================================

-- Query 29: RFM Scoring using NTILE()

WITH customer_metrics AS (
    SELECT
        c.customer_unique_id,
        DATEDIFF(
            (SELECT MAX(order_purchase_timestamp) FROM orders),
            MAX(o.order_purchase_timestamp)
        ) AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price) AS monetary_value
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
),
rfm_scores AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary_value,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary_value ASC) AS m_score
    FROM customer_metrics
)
SELECT
    customer_unique_id,
    recency_days,
    frequency,
    ROUND(monetary_value, 2) AS monetary_value,
    r_score,
    f_score,
    m_score
FROM rfm_scores
ORDER BY monetary_value DESC
LIMIT 20;


-- Query 30: RFM Customer Segmentation

WITH customer_metrics AS (
    SELECT
        c.customer_unique_id,
        DATEDIFF(
            (SELECT MAX(order_purchase_timestamp) FROM orders),
            MAX(o.order_purchase_timestamp)
        ) AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price) AS monetary_value
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
),
rfm_scores AS (
    SELECT
        customer_unique_id,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary_value ASC) AS m_score
    FROM customer_metrics
),
customer_segments AS (
    SELECT
        customer_unique_id,
        r_score,
        f_score,
        m_score,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4
                THEN 'High Value'
            WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3
                THEN 'Potential'
            ELSE 'At Risk'
        END AS customer_segment
    FROM rfm_scores
)
SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customer_segments),
        2
    ) AS customer_percentage
FROM customer_segments
GROUP BY customer_segment
ORDER BY total_customers DESC;

