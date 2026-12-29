CREATE DATABASE ecommerce_analytics;
use ecommerce_analytics;
CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);
CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),
    PRIMARY KEY (order_id, order_item_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);
CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);
CREATE TABLE payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value DECIMAL(10,2),
    PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
CREATE TABLE reviews (
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME
);
CREATE TABLE geolocation (
    geolocation_zip_code_prefix INT,
    geolocation_lat DECIMAL(10,7),
    geolocation_lng DECIMAL(10,7),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);
CREATE TABLE category_translation (
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);
SHOW TABLES;
DESCRIBE customers;
SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;
SHOW VARIABLES LIKE 'local_infile';
SELECT COUNT(*) AS existing_customers
FROM customers;
DELETE FROM customers;
SELECT COUNT(*) AS remaining_customers
FROM customers;
DELETE FROM ecommerce_analytics.customers;
SELECT COUNT(*) AS remaining_customers
FROM ecommerce_analytics.customers;
SET SQL_SAFE_UPDATES = 0;
DELETE FROM ecommerce_analytics.customers;
COMMIT;
SELECT COUNT(*) AS remaining_customers
FROM ecommerce_analytics.customers;
SHOW VARIABLES LIKE 'local_infile';

LOAD DATA LOCAL INFILE
'C:/Users/bhuva/ecommerce_analytics/data/raw/olist_customers_dataset.csv'
INTO TABLE ecommerce_analytics.customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
);

import mysql.connector
import pandas as pd
from getpass import getpass

# Read customer CSV
df = pd.read_csv("data/raw/olist_customers_dataset.csv")

print("CSV Records:", len(df))

# Connect to MySQL
connection = mysql.connector.connect(
    host="localhost",
    user="root",
    password=getpass("Enter MySQL password: "),
    database="ecommerce_analytics",
    allow_local_infile=True
)

cursor = connection.cursor()

# Insert customer records
sql = """
INSERT INTO customers (
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
)
VALUES (%s, %s, %s, %s, %s)
"""

data = [
    tuple(None if pd.isna(value) else value for value in row)
    for row in df.itertuples(index=False, name=None)
]

cursor.executemany(sql, data)
connection.commit()

print("Inserted rows:", cursor.rowcount)

cursor.close()
connection.close()

print("Customer import completed successfully!")

USE ecommerce_analytics;

SELECT COUNT(*) AS total_customers
FROM customers;
SELECT COUNT(*) AS total_orders
FROM orders;
SELECT COUNT(*) AS total_products
FROM products;
SELECT COUNT(*) AS total_sellers
FROM sellers;
SELECT COUNT(*) AS total_order_items
FROM order_items;
SELECT COUNT(*) AS total_payments
FROM payments;
SELECT COUNT(*) AS total_reviews
FROM reviews;
SELECT COUNT(*) AS total_geolocation_records
FROM geolocation;

USE ecommerce_analytics;

SELECT 'customers' AS table_name, COUNT(*) AS total_records FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation;
SELECT
    ROUND(SUM(price), 2) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(AVG(price), 2) AS average_item_price
FROM order_items;
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.price), 2) AS monthly_revenue,
    COUNT(DISTINCT oi.order_id) AS total_orders
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY monthly_revenue DESC;
SELECT
    COALESCE(ct.product_category_name_english,
             p.product_category_name,
             'Unknown') AS category,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_items
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY category
ORDER BY total_revenue DESC
LIMIT 10;
SELECT
    payment_type,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(payment_value), 2) AS total_payment,
    ROUND(AVG(payment_value), 2) AS average_payment
FROM payments
GROUP BY payment_type
ORDER BY total_payment DESC;
SELECT
    CASE
        WHEN order_delivered_customer_date < order_estimated_delivery_date
            THEN 'Early'
        WHEN order_delivered_customer_date = order_estimated_delivery_date
            THEN 'On Time'
        WHEN order_delivered_customer_date > order_estimated_delivery_date
            THEN 'Late'
    END AS delivery_status,
    COUNT(*) AS total_orders
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_status
ORDER BY total_orders DESC;
SELECT
    COUNT(*) AS on_time_orders
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
  AND order_delivered_customer_date = order_estimated_delivery_date;
SELECT
    COUNT(*) AS total_delivered,
    SUM(CASE
        WHEN DATE(order_delivered_customer_date)
           = DATE(order_estimated_delivery_date)
        THEN 1 ELSE 0
    END) AS same_delivery_date
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;
SELECT
    CASE
        WHEN DATE(order_delivered_customer_date)
             < DATE(order_estimated_delivery_date)
            THEN 'Early'
        WHEN DATE(order_delivered_customer_date)
             = DATE(order_estimated_delivery_date)
            THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(*) AS total_orders
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_status
ORDER BY total_orders DESC;
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN order_count = 1 THEN 1 ELSE 0 END)
        AS one_time_customers,
    SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END)
        AS repeat_customers,
    ROUND(
        SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS repeat_customer_percentage
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
) AS customer_orders;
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
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;
SELECT
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS total_customers,
    COUNT(DISTINCT customer_id) AS total_customer_records
FROM customers
GROUP BY customer_state
ORDER BY total_customers DESC
LIMIT 10;
SELECT
    ROUND(SUM(price), 2) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(
        SUM(price) / COUNT(DISTINCT order_id), 2
    ) AS average_order_value
FROM order_items;
SELECT
    DATE_FORMAT(first_purchase, '%Y-%m') AS customer_month,
    COUNT(*) AS new_customers
FROM (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_purchase
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
) AS first_orders
GROUP BY DATE_FORMAT(first_purchase, '%Y-%m')
ORDER BY customer_month;
SELECT
    review_score,
    COUNT(*) AS total_reviews,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM reviews),
        2
    ) AS review_percentage
FROM reviews
GROUP BY review_score
ORDER BY review_score;
SELECT
    ROUND(
        AVG(
            DATEDIFF(
                order_delivered_customer_date,
                order_purchase_timestamp
            )
        ), 2
    ) AS average_delivery_days,
    MIN(
        DATEDIFF(
            order_delivered_customer_date,
            order_purchase_timestamp
        )
    ) AS minimum_delivery_days,
    MAX(
        DATEDIFF(
            order_delivered_customer_date,
            order_purchase_timestamp
        )
    ) AS maximum_delivery_days
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;
SELECT
    COUNT(*) AS late_orders,
    ROUND(
        AVG(
            DATEDIFF(
                order_delivered_customer_date,
                order_estimated_delivery_date
            )
        ), 2
    ) AS average_delay_days,
    MAX(
        DATEDIFF(
            order_delivered_customer_date,
            order_estimated_delivery_date
        )
    ) AS maximum_delay_days
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
  AND DATE(order_delivered_customer_date)
      > DATE(order_estimated_delivery_date);
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
),
revenue_comparison AS (
    SELECT
        sales_month,
        revenue,
        LAG(revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue
    FROM monthly_sales
)
SELECT
    sales_month,
    ROUND(revenue, 2) AS current_revenue,
    ROUND(previous_month_revenue, 2) AS previous_revenue,
    ROUND(
        (revenue - previous_month_revenue)
        * 100.0 / NULLIF(previous_month_revenue, 0), 2
    ) AS mom_growth_percentage
FROM revenue_comparison
ORDER BY sales_month;
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)
SELECT
    sales_month,
    ROUND(revenue, 2) AS monthly_revenue,
    ROUND(
        SUM(revenue) OVER (
            ORDER BY sales_month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ), 2
    ) AS cumulative_revenue
FROM monthly_sales
ORDER BY sales_month;
SELECT
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    ROUND(SUM(oi.price), 2) AS total_spending,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    c.customer_unique_id,
    c.customer_city,
    c.customer_state
ORDER BY total_spending DESC
LIMIT 10;
SELECT
    oi.product_id,
    COALESCE(ct.product_category_name_english,
             p.product_category_name,
             'Unknown') AS category,
    COUNT(*) AS total_units_sold,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY
    oi.product_id,
    category
ORDER BY total_units_sold DESC
LIMIT 10;
WITH product_sales AS (
    SELECT
        oi.product_id,
        COALESCE(ct.product_category_name_english,
                 p.product_category_name,
                 'Unknown') AS category,
        SUM(oi.price) AS revenue
    FROM order_items oi
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY oi.product_id, category
),
ranked_products AS (
    SELECT
        product_id,
        category,
        revenue,
        DENSE_RANK() OVER (
            ORDER BY revenue DESC
        ) AS revenue_rank
    FROM product_sales
)
SELECT
    product_id,
    category,
    ROUND(revenue, 2) AS total_revenue,
    revenue_rank
FROM ranked_products
WHERE revenue_rank <= 10
ORDER BY revenue_rank;
WITH customer_value AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS lifetime_revenue,
        MIN(o.order_purchase_timestamp) AS first_purchase,
        MAX(o.order_purchase_timestamp) AS last_purchase
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
)
SELECT
    customer_unique_id,
    total_orders,
    ROUND(lifetime_revenue, 2) AS lifetime_revenue,
    DATE(first_purchase) AS first_purchase,
    DATE(last_purchase) AS last_purchase
FROM customer_value
ORDER BY lifetime_revenue DESC
LIMIT 10;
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
ORDER BY monetary_value DESC
LIMIT 10;
WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,
        DATEDIFF(
            (SELECT MAX(order_purchase_timestamp) FROM orders),
            MAX(o.order_purchase_timestamp)
        ) AS recency,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price) AS monetary
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
),
rfm_scores AS (
    SELECT
        *,
        NTILE(5) OVER (ORDER BY recency DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
    FROM customer_rfm
)
SELECT
    customer_unique_id,
    recency,
    frequency,
    ROUND(monetary, 2) AS monetary,
    r_score,
    f_score,
    m_score,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4
            THEN 'High Value'
        WHEN r_score >= 3 AND f_score >= 3
            THEN 'Potential'
        ELSE 'At Risk'
    END AS customer_segment
FROM rfm_scores
ORDER BY monetary DESC
LIMIT 20;
WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,
        DATEDIFF(
            (SELECT MAX(order_purchase_timestamp) FROM orders),
            MAX(o.order_purchase_timestamp)
        ) AS recency,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price) AS monetary
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_unique_id
),
rfm_scores AS (
    SELECT
        *,
        NTILE(5) OVER (ORDER BY recency DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
    FROM customer_rfm
),
segmented_customers AS (
    SELECT
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4
                THEN 'High Value'
            WHEN r_score >= 3 AND f_score >= 3
                THEN 'Potential'
            ELSE 'At Risk'
        END AS customer_segment
    FROM rfm_scores
)
SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS customer_percentage
FROM segmented_customers
GROUP BY customer_segment
ORDER BY total_customers DESC;
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category,
    ROUND(SUM(oi.price), 2) AS monthly_revenue,
    COUNT(DISTINCT oi.order_id) AS total_orders
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY sales_month, category
ORDER BY sales_month, monthly_revenue DESC;
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    p.payment_type,
    ROUND(SUM(p.payment_value), 2) AS total_payment,
    COUNT(DISTINCT p.order_id) AS total_orders
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
GROUP BY
    sales_month,
    p.payment_type
ORDER BY
    sales_month,
    total_payment DESC;
WITH monthly_orders AS (
    SELECT
        DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS sales_month,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY sales_month
),
order_growth AS (
    SELECT
        sales_month,
        total_orders,
        LAG(total_orders) OVER (
            ORDER BY sales_month
        ) AS previous_month_orders
    FROM monthly_orders
)
SELECT
    sales_month,
    total_orders,
    previous_month_orders,
    ROUND(
        (total_orders - previous_month_orders)
        / previous_month_orders * 100,
        2
    ) AS growth_percentage
FROM order_growth
ORDER BY sales_month;
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY sales_month
ORDER BY sales_month;
WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
        SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY sales_month
)
SELECT
    sales_month,
    ROUND(revenue, 2) AS monthly_revenue,
    ROUND(
        revenue / SUM(revenue) OVER () * 100,
        2
    ) AS revenue_contribution_percentage
FROM monthly_revenue
ORDER BY revenue DESC;
SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    DENSE_RANK() OVER (
        ORDER BY SUM(oi.price) DESC
    ) AS revenue_rank
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY category
ORDER BY revenue_rank;
SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT oi.order_id),
        2
    ) AS average_order_value
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY category
ORDER BY average_order_value DESC;
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_state
ORDER BY total_orders DESC;
SELECT
    c.customer_state,
    COUNT(*) AS total_delivered_orders,
    SUM(
        CASE
            WHEN DATE(o.order_delivered_customer_date)
                 > DATE(o.order_estimated_delivery_date)
            THEN 1 ELSE 0
        END
    ) AS late_deliveries,
    ROUND(
        SUM(
            CASE
                WHEN DATE(o.order_delivered_customer_date)
                     > DATE(o.order_estimated_delivery_date)
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_delivery_percentage DESC;
SELECT
    c.customer_state,
    COUNT(*) AS delivered_orders,
    ROUND(
        AVG(
            DATEDIFF(
                o.order_delivered_customer_date,
                o.order_purchase_timestamp
            )
        ),
        2
    ) AS average_delivery_days
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY average_delivery_days DESC;
SELECT
    COALESCE(
        ct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_rating,
    SUM(
        CASE
            WHEN r.review_score IN (1, 2) THEN 1
            ELSE 0
        END
    ) AS negative_reviews
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN orders o
    ON oi.order_id = o.order_id
JOIN reviews r
    ON o.order_id = r.order_id
LEFT JOIN category_translation ct
    ON p.product_category_name = ct.product_category_name
GROUP BY category
HAVING COUNT(r.review_id) >= 50
ORDER BY average_rating ASC;
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS review_month,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_rating
FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id
GROUP BY review_month
ORDER BY review_month;
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_spent,
    MIN(o.order_purchase_timestamp) AS first_purchase,
    MAX(o.order_purchase_timestamp) AS last_purchase
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY total_orders DESC, total_spent DESC
LIMIT 20;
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
    SUM(
        CASE WHEN total_orders > 1 THEN 1 ELSE 0 END
    ) AS repeat_customers,
    SUM(
        CASE WHEN total_orders = 1 THEN 1 ELSE 0 END
    ) AS one_time_customers,
    ROUND(
        SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS repeat_customer_percentage
FROM customer_orders;
WITH customer_months AS (
    SELECT DISTINCT
        c.customer_unique_id,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS purchase_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
),
first_purchase AS (
    SELECT
        customer_unique_id,
        MIN(purchase_month) AS cohort_month
    FROM customer_months
    GROUP BY customer_unique_id
)
SELECT
    fp.cohort_month,
    COUNT(DISTINCT fp.customer_unique_id) AS cohort_customers,
    COUNT(DISTINCT CASE
        WHEN cm.purchase_month >
             fp.cohort_month
        THEN cm.customer_unique_id
    END) AS customers_returned
FROM first_purchase fp
LEFT JOIN customer_months cm
    ON fp.customer_unique_id = cm.customer_unique_id
GROUP BY fp.cohort_month
ORDER BY fp.cohort_month;
WITH customer_months AS (
    SELECT DISTINCT
        c.customer_unique_id,
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS purchase_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
),
first_purchase AS (
    SELECT
        customer_unique_id,
        MIN(purchase_month) AS cohort_month
    FROM customer_months
    GROUP BY customer_unique_id
),
cohort_summary AS (
    SELECT
        fp.cohort_month,
        COUNT(DISTINCT fp.customer_unique_id) AS cohort_customers,
        COUNT(DISTINCT CASE
            WHEN cm.purchase_month > fp.cohort_month
            THEN cm.customer_unique_id
        END) AS returned_customers
    FROM first_purchase fp
    LEFT JOIN customer_months cm
        ON fp.customer_unique_id = cm.customer_unique_id
    GROUP BY fp.cohort_month
)
SELECT
    cohort_month,
    cohort_customers,
    returned_customers,
    ROUND(
        returned_customers * 100.0 / cohort_customers,
        2
    ) AS retention_percentage
FROM cohort_summary
ORDER BY cohort_month;
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY total_revenue DESC;
WITH state_revenue AS (
    SELECT
        c.customer_state,
        SUM(oi.price) AS total_revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY c.customer_state
)
SELECT
    customer_state,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(
        total_revenue * 100.0 / SUM(total_revenue) OVER (),
        2
    ) AS revenue_contribution_percentage
FROM state_revenue
ORDER BY total_revenue DESC;
SELECT
    c.customer_city,
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    c.customer_city,
    c.customer_state
ORDER BY total_revenue DESC
LIMIT 20;
SELECT
    c.customer_city,
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    c.customer_city,
    c.customer_state
HAVING COUNT(DISTINCT o.order_id) >= 100
ORDER BY average_order_value DESC
LIMIT 20;
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    sales_month,
    c.customer_state
ORDER BY
    sales_month,
    total_revenue DESC;
WITH monthly_state_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
        c.customer_state,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        sales_month,
        c.customer_state
),
ranked_states AS (
    SELECT
        sales_month,
        customer_state,
        total_orders,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY sales_month
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM monthly_state_sales
)
SELECT
    sales_month,
    customer_state,
    total_orders,
    ROUND(total_revenue, 2) AS total_revenue,
    revenue_rank
FROM ranked_states
WHERE revenue_rank <= 5
ORDER BY sales_month, revenue_rank;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY sales_year;
USE ecommerce_analytics;
WITH yearly_sales AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY YEAR(o.order_purchase_timestamp)
),
revenue_growth AS (
    SELECT
        sales_year,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY sales_year
        ) AS previous_year_revenue
    FROM yearly_sales
)
SELECT
    sales_year,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(previous_year_revenue, 2) AS previous_year_revenue,
    ROUND(
        (total_revenue - previous_year_revenue)
        * 100.0 / previous_year_revenue,
        2
    ) AS growth_percentage
FROM revenue_growth
ORDER BY sales_year;
WITH yearly_category_sales AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS category,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY
        sales_year,
        category
),
ranked_categories AS (
    SELECT
        sales_year,
        category,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM yearly_category_sales
)
SELECT
    sales_year,
    category,
    ROUND(total_revenue, 2) AS total_revenue,
    revenue_rank
FROM ranked_categories
WHERE revenue_rank <= 5
ORDER BY sales_year, revenue_rank;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    p.payment_type,
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT p.order_id) AS total_orders,
    ROUND(SUM(p.payment_value), 2) AS total_payment
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
GROUP BY
    sales_year,
    p.payment_type
ORDER BY
    sales_year,
    total_payment DESC;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    ROUND(SUM(oi.price), 2) AS yearly_revenue,
    ROUND(
        SUM(oi.price) * 100 /
        SUM(SUM(oi.price)) OVER (),
        2
    ) AS revenue_contribution_percentage
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY sales_year;
WITH first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(o.order_purchase_timestamp) AS first_order_date
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT
    YEAR(first_order_date) AS acquisition_year,
    COUNT(*) AS new_customers
FROM first_purchase
GROUP BY YEAR(first_order_date)
ORDER BY acquisition_year;
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        YEAR(o.order_purchase_timestamp) AS sales_year,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        c.customer_unique_id,
        YEAR(o.order_purchase_timestamp)
)
SELECT
    sales_year,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(
        SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) * 100.0
        / COUNT(*),
        2
    ) AS repeat_customer_percentage
FROM customer_orders
GROUP BY sales_year
ORDER BY sales_year;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY sales_year;
SELECT
    YEAR(order_purchase_timestamp) AS sales_year,
    COUNT(*) AS total_delivered_orders,

    SUM(
        CASE
            WHEN DATE(order_delivered_customer_date)
                 < DATE(order_estimated_delivery_date)
            THEN 1 ELSE 0
        END
    ) AS early_deliveries,

    SUM(
        CASE
            WHEN DATE(order_delivered_customer_date)
                 = DATE(order_estimated_delivery_date)
            THEN 1 ELSE 0
        END
    ) AS on_time_deliveries,

    SUM(
        CASE
            WHEN DATE(order_delivered_customer_date)
                 > DATE(order_estimated_delivery_date)
            THEN 1 ELSE 0
        END
    ) AS late_deliveries

FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL

GROUP BY YEAR(order_purchase_timestamp)
ORDER BY sales_year;
SELECT
    YEAR(order_purchase_timestamp) AS sales_year,
    COUNT(*) AS total_delivered_orders,

    SUM(
        CASE
            WHEN DATE(order_delivered_customer_date)
                 > DATE(order_estimated_delivery_date)
            THEN 1 ELSE 0
        END
    ) AS late_orders,

    ROUND(
        SUM(
            CASE
                WHEN DATE(order_delivered_customer_date)
                     > DATE(order_estimated_delivery_date)
                THEN 1 ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS late_delivery_percentage

FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL

GROUP BY YEAR(order_purchase_timestamp)
ORDER BY sales_year;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score,

    SUM(
        CASE
            WHEN r.review_score >= 4 THEN 1
            ELSE 0
        END
    ) AS positive_reviews,

    SUM(
        CASE
            WHEN r.review_score <= 2 THEN 1
            ELSE 0
        END
    ) AS negative_reviews

FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id

GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY sales_year;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(DISTINCT oi.seller_id) AS total_sellers,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS average_item_price
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY sales_year;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(DISTINCT p.product_category_name) AS total_categories,
    COUNT(DISTINCT oi.product_id) AS unique_products,
    COUNT(*) AS total_items,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY sales_year;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(AVG(oi.freight_value), 2) AS average_freight_per_item,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(
        SUM(oi.freight_value) * 100 /
        SUM(oi.price),
        2
    ) AS freight_percentage_of_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY YEAR(o.order_purchase_timestamp)
ORDER BY sales_year;
SELECT
    YEAR(order_purchase_timestamp) AS sales_year,
    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN order_status = 'canceled' THEN 1
            ELSE 0
        END
    ) AS canceled_orders,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'canceled' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS cancellation_percentage

FROM orders
GROUP BY YEAR(order_purchase_timestamp)
ORDER BY sales_year;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    p.payment_installments,
    COUNT(*) AS total_transactions,
    ROUND(SUM(p.payment_value), 2) AS total_payment
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
GROUP BY
    sales_year,
    p.payment_installments
ORDER BY
    sales_year,
    p.payment_installments;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    p.payment_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(p.payment_value), 2) AS total_payment,
    ROUND(AVG(p.payment_value), 2) AS average_payment
FROM orders o
JOIN payments p
    ON o.order_id = p.order_id
GROUP BY
    sales_year,
    p.payment_type
ORDER BY
    sales_year,
    average_payment DESC;
WITH yearly_revenue AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY YEAR(o.order_purchase_timestamp)
),
revenue_comparison AS (
    SELECT
        sales_year,
        total_revenue,
        LAG(total_revenue) OVER (
            ORDER BY sales_year
        ) AS previous_year_revenue
    FROM yearly_revenue
)
SELECT
    sales_year,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(previous_year_revenue, 2) AS previous_year_revenue,
    ROUND(
        (total_revenue - previous_year_revenue)
        * 100.0 / previous_year_revenue,
        2
    ) AS revenue_growth_percentage
FROM revenue_comparison
ORDER BY sales_year;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    sales_year,
    c.customer_state
ORDER BY
    sales_year,
    total_revenue DESC;
WITH state_revenue AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        c.customer_state,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        sales_year,
        c.customer_state
),
ranked_states AS (
    SELECT
        sales_year,
        customer_state,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM state_revenue
)
SELECT
    sales_year,
    customer_state,
    ROUND(total_revenue, 2) AS total_revenue,
    revenue_rank
FROM ranked_states
WHERE revenue_rank <= 5
ORDER BY sales_year, revenue_rank;
WITH category_orders AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS category,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY
        sales_year,
        category
),
ranked_categories AS (
    SELECT
        sales_year,
        category,
        total_orders,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY total_orders DESC
        ) AS order_rank
    FROM category_orders
)
SELECT
    sales_year,
    category,
    total_orders,
    order_rank
FROM ranked_categories
WHERE order_rank <= 5
ORDER BY sales_year, order_rank;
WITH seller_revenue AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        oi.seller_id,
        s.seller_city,
        s.seller_state,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN sellers s
        ON oi.seller_id = s.seller_id
    GROUP BY
        sales_year,
        oi.seller_id,
        s.seller_city,
        s.seller_state
),
ranked_sellers AS (
    SELECT
        sales_year,
        seller_id,
        seller_city,
        seller_state,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM seller_revenue
)
SELECT
    sales_year,
    seller_city,
    seller_state,
    ROUND(total_revenue, 2) AS total_revenue,
    revenue_rank
FROM ranked_sellers
WHERE revenue_rank <= 5
ORDER BY sales_year, revenue_rank;
WITH product_revenue AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        oi.product_id,
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS category,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY
        sales_year,
        oi.product_id,
        category
),
ranked_products AS (
    SELECT
        sales_year,
        product_id,
        category,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM product_revenue
)
SELECT
    sales_year,
    product_id,
    category,
    ROUND(total_revenue, 2) AS total_revenue,
    revenue_rank
FROM ranked_products
WHERE revenue_rank <= 5
ORDER BY sales_year, revenue_rank;
WITH category_revenue AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS category,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY
        sales_year,
        category
),
ranked_categories AS (
    SELECT
        sales_year,
        category,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM category_revenue
)
SELECT
    sales_year,
    category,
    ROUND(total_revenue, 2) AS total_revenue,
    revenue_rank
FROM ranked_categories
WHERE revenue_rank <= 5
ORDER BY sales_year, revenue_rank;
WITH category_revenue AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS category,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY
        sales_year,
        category
),
category_contribution AS (
    SELECT
        sales_year,
        category,
        total_revenue,
        SUM(total_revenue) OVER (
            PARTITION BY sales_year
        ) AS yearly_revenue
    FROM category_revenue
)
SELECT
    sales_year,
    category,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(
        total_revenue / yearly_revenue * 100,
        2
    ) AS revenue_contribution_pct
FROM category_contribution
ORDER BY sales_year, revenue_contribution_pct DESC;
WITH category_orders AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS category,
        COUNT(DISTINCT oi.order_id) AS total_orders
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY
        sales_year,
        category
),
ranked_categories AS (
    SELECT
        sales_year,
        category,
        total_orders,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY total_orders DESC
        ) AS order_rank
    FROM category_orders
)
SELECT
    sales_year,
    category,
    total_orders,
    order_rank
FROM ranked_categories
WHERE order_rank <= 5
ORDER BY sales_year, order_rank;
WITH category_price AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS category,
        AVG(oi.price) AS average_price,
        COUNT(*) AS total_items
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY
        sales_year,
        category
),
ranked_categories AS (
    SELECT
        sales_year,
        category,
        average_price,
        total_items,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY average_price DESC
        ) AS price_rank
    FROM category_price
)
SELECT
    sales_year,
    category,
    ROUND(average_price, 2) AS average_price,
    total_items,
    price_rank
FROM ranked_categories
WHERE price_rank <= 5
ORDER BY sales_year, price_rank;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(AVG(oi.freight_value), 2) AS avg_freight_per_item,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(
        SUM(oi.freight_value) / NULLIF(SUM(oi.price), 0) * 100,
        2
    ) AS freight_percentage
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    sales_year,
    c.customer_state
ORDER BY
    sales_year,
    total_freight DESC;
WITH state_freight AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        c.customer_state,
        COUNT(DISTINCT o.order_id) AS total_orders,
        AVG(oi.freight_value) AS avg_freight
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        sales_year,
        c.customer_state
),
ranked_states AS (
    SELECT
        sales_year,
        customer_state,
        total_orders,
        avg_freight,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY avg_freight DESC
        ) AS freight_rank
    FROM state_freight
)
SELECT
    sales_year,
    customer_state,
    total_orders,
    ROUND(avg_freight, 2) AS avg_freight,
    freight_rank
FROM ranked_states
WHERE freight_rank <= 5
ORDER BY sales_year, freight_rank;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS product_revenue,
    ROUND(SUM(oi.freight_value), 2) AS total_freight,
    ROUND(
        SUM(oi.freight_value) / NULLIF(SUM(oi.price), 0) * 100,
        2
    ) AS freight_percentage
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    sales_year
ORDER BY
    sales_year;
WITH city_revenue AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        c.customer_city,
        c.customer_state,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        sales_year,
        c.customer_city,
        c.customer_state
),
ranked_cities AS (
    SELECT
        sales_year,
        customer_city,
        customer_state,
        total_orders,
        total_revenue,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM city_revenue
)
SELECT
    sales_year,
    customer_city,
    customer_state,
    total_orders,
    ROUND(total_revenue, 2) AS total_revenue,
    revenue_rank
FROM ranked_cities
WHERE revenue_rank <= 5
ORDER BY sales_year, revenue_rank;
WITH city_orders AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        c.customer_city,
        c.customer_state,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    GROUP BY
        sales_year,
        c.customer_city,
        c.customer_state
),
ranked_cities AS (
    SELECT
        sales_year,
        customer_city,
        customer_state,
        total_orders,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY total_orders DESC
        ) AS order_rank
    FROM city_orders
)
SELECT
    sales_year,
    customer_city,
    customer_state,
    total_orders,
    order_rank
FROM ranked_cities
WHERE order_rank <= 5
ORDER BY sales_year, order_rank;
WITH city_sales AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        c.customer_city,
        c.customer_state,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        sales_year,
        c.customer_city,
        c.customer_state
),
city_aov AS (
    SELECT
        sales_year,
        customer_city,
        customer_state,
        total_orders,
        total_revenue,
        total_revenue / total_orders AS average_order_value
    FROM city_sales
    WHERE total_orders >= 100
),
ranked_cities AS (
    SELECT
        sales_year,
        customer_city,
        customer_state,
        total_orders,
        average_order_value,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY average_order_value DESC
        ) AS aov_rank
    FROM city_aov
)
SELECT
    sales_year,
    customer_city,
    customer_state,
    total_orders,
    ROUND(average_order_value, 2) AS average_order_value,
    aov_rank
FROM ranked_cities
WHERE aov_rank <= 5
ORDER BY sales_year, aov_rank;
WITH customer_orders AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        sales_year,
        c.customer_unique_id
)
SELECT
    sales_year,
    COUNT(*) AS total_customers,
    SUM(CASE
        WHEN total_orders > 1 THEN 1
        ELSE 0
    END) AS repeat_customers,
    SUM(CASE
        WHEN total_orders = 1 THEN 1
        ELSE 0
    END) AS one_time_customers,
    ROUND(
        SUM(CASE
            WHEN total_orders > 1 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*),
        2
    ) AS repeat_purchase_rate
FROM customer_orders
GROUP BY sales_year
ORDER BY sales_year;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score,
    SUM(CASE
        WHEN r.review_score >= 4 THEN 1
        ELSE 0
    END) AS positive_reviews,
    SUM(CASE
        WHEN r.review_score <= 2 THEN 1
        ELSE 0
    END) AS negative_reviews,
    ROUND(
        SUM(CASE
            WHEN r.review_score >= 4 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(r.review_id),
        2
    ) AS positive_review_percentage
FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id
GROUP BY
    sales_year
ORDER BY
    sales_year;
SELECT
    YEAR(o.order_purchase_timestamp) AS sales_year,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score,
    SUM(CASE
        WHEN r.review_score >= 4 THEN 1
        ELSE 0
    END) AS positive_reviews,
    SUM(CASE
        WHEN r.review_score <= 2 THEN 1
        ELSE 0
    END) AS negative_reviews,
    ROUND(
        SUM(CASE
            WHEN r.review_score >= 4 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(r.review_id),
        2
    ) AS positive_review_percentage
FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id
GROUP BY
    sales_year
ORDER BY
    sales_year;
WITH seller_orders AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        oi.seller_id,
        s.seller_city,
        s.seller_state,
        COUNT(DISTINCT oi.order_id) AS total_orders
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN sellers s
        ON oi.seller_id = s.seller_id
    GROUP BY
        sales_year,
        oi.seller_id,
        s.seller_city,
        s.seller_state
),
ranked_sellers AS (
    SELECT
        sales_year,
        seller_id,
        seller_city,
        seller_state,
        total_orders,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY total_orders DESC
        ) AS order_rank
    FROM seller_orders
)
SELECT
    sales_year,
    seller_city,
    seller_state,
    total_orders,
    order_rank
FROM ranked_sellers
WHERE order_rank <= 5
ORDER BY sales_year, order_rank;
WITH seller_sales AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        oi.seller_id,
        s.seller_city,
        s.seller_state,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN sellers s
        ON oi.seller_id = s.seller_id
    GROUP BY
        sales_year,
        oi.seller_id,
        s.seller_city,
        s.seller_state
),
seller_aov AS (
    SELECT
        sales_year,
        seller_id,
        seller_city,
        seller_state,
        total_orders,
        total_revenue / total_orders AS average_order_value
    FROM seller_sales
    WHERE total_orders >= 20
),
ranked_sellers AS (
    SELECT
        sales_year,
        seller_city,
        seller_state,
        total_orders,
        average_order_value,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY average_order_value DESC
        ) AS aov_rank
    FROM seller_aov
)
SELECT
    sales_year,
    seller_city,
    seller_state,
    total_orders,
    ROUND(average_order_value, 2) AS average_order_value,
    aov_rank
FROM ranked_sellers
WHERE aov_rank <= 5
ORDER BY sales_year, aov_rank;
WITH category_sales AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        COALESCE(
            ct.product_category_name_english,
            'unknown'
        ) AS category,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY
        sales_year,
        category
),
category_aov AS (
    SELECT
        sales_year,
        category,
        total_orders,
        total_revenue,
        total_revenue / total_orders AS average_order_value
    FROM category_sales
    WHERE total_orders >= 20
),
ranked_categories AS (
    SELECT
        sales_year,
        category,
        total_orders,
        average_order_value,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY average_order_value DESC
        ) AS category_rank
    FROM category_aov
)
SELECT
    sales_year,
    category,
    total_orders,
    ROUND(average_order_value, 2) AS average_order_value,
    category_rank
FROM ranked_categories
WHERE category_rank <= 5
ORDER BY sales_year, category_rank;
WITH category_customers AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        COALESCE(
            ct.product_category_name_english,
            'unknown'
        ) AS category,
        COUNT(DISTINCT c.customer_unique_id) AS total_customers
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY
        sales_year,
        category
),
ranked_categories AS (
    SELECT
        sales_year,
        category,
        total_customers,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY total_customers DESC
        ) AS customer_rank
    FROM category_customers
)
SELECT
    sales_year,
    category,
    total_customers,
    customer_rank
FROM ranked_categories
WHERE customer_rank <= 5
ORDER BY sales_year, customer_rank;
WITH customer_category_orders AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        COALESCE(
            ct.product_category_name_english,
            'unknown'
        ) AS category,
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    GROUP BY
        sales_year,
        category,
        c.customer_unique_id
),
category_repeat_customers AS (
    SELECT
        sales_year,
        category,
        COUNT(*) AS repeat_customers
    FROM customer_category_orders
    WHERE total_orders > 1
    GROUP BY
        sales_year,
        category
),
ranked_categories AS (
    SELECT
        sales_year,
        category,
        repeat_customers,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY repeat_customers DESC
        ) AS category_rank
    FROM category_repeat_customers
)
SELECT
    sales_year,
    category,
    repeat_customers,
    category_rank
FROM ranked_categories
WHERE category_rank <= 5
ORDER BY sales_year, category_rank;
WITH customer_state_orders AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS sales_year,
        c.customer_state,
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY
        sales_year,
        c.customer_state,
        c.customer_unique_id
),
state_repeat_analysis AS (
    SELECT
        sales_year,
        customer_state,
        COUNT(*) AS total_customers,
        SUM(
            CASE WHEN total_orders > 1 THEN 1 ELSE 0 END
        ) AS repeat_customers
    FROM customer_state_orders
    GROUP BY
        sales_year,
        customer_state
),
ranked_states AS (
    SELECT
        sales_year,
        customer_state,
        total_customers,
        repeat_customers,
        ROUND(
            repeat_customers * 100.0 / total_customers,
            2
        ) AS repeat_purchase_rate,
        DENSE_RANK() OVER (
            PARTITION BY sales_year
            ORDER BY repeat_customers * 100.0 / total_customers DESC
        ) AS state_rank
    FROM state_repeat_analysis
)
SELECT
    sales_year,
    customer_state,
    total_customers,
    repeat_customers,
    repeat_purchase_rate,
    state_rank
FROM ranked_states
WHERE state_rank <= 5
ORDER BY sales_year, state_rank;
WITH state_delivery AS (
    SELECT
        YEAR(order_purchase_timestamp) AS delivery_year,
        c.customer_state,
        COUNT(*) AS delivered_orders,
        AVG(
            DATEDIFF(
                o.order_delivered_customer_date,
                o.order_purchase_timestamp
            )
        ) AS avg_delivery_days
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
    GROUP BY
        delivery_year,
        c.customer_state
    HAVING COUNT(*) >= 20
),
ranked_states AS (
    SELECT
        delivery_year,
        customer_state,
        delivered_orders,
        avg_delivery_days,
        DENSE_RANK() OVER (
            PARTITION BY delivery_year
            ORDER BY avg_delivery_days DESC
        ) AS delivery_rank
    FROM state_delivery
)
SELECT
    delivery_year,
    customer_state,
    delivered_orders,
    ROUND(avg_delivery_days, 2) AS avg_delivery_days,
    delivery_rank
FROM ranked_states
WHERE delivery_rank <= 5
ORDER BY delivery_year, delivery_rank;
WITH state_delivery AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS delivery_year,
        c.customer_state,
        COUNT(*) AS total_delivered,
        SUM(
            CASE
                WHEN DATE(o.order_delivered_customer_date)
                     <= DATE(o.order_estimated_delivery_date)
                THEN 1 ELSE 0
            END
        ) AS on_time_or_early
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
    GROUP BY
        delivery_year,
        c.customer_state
    HAVING COUNT(*) >= 20
),
ranked_states AS (
    SELECT
        delivery_year,
        customer_state,
        total_delivered,
        on_time_or_early,
        ROUND(
            on_time_or_early * 100.0 / total_delivered,
            2
        ) AS delivery_success_rate,
        DENSE_RANK() OVER (
            PARTITION BY delivery_year
            ORDER BY
                on_time_or_early * 100.0 / total_delivered DESC
        ) AS state_rank
    FROM state_delivery
)
SELECT
    delivery_year,
    customer_state,
    total_delivered,
    on_time_or_early,
    delivery_success_rate,
    state_rank
FROM ranked_states
WHERE state_rank <= 5
ORDER BY delivery_year, state_rank;
WITH state_delivery AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS delivery_year,
        c.customer_state,
        COUNT(*) AS total_delivered,
        SUM(
            CASE
                WHEN DATE(o.order_delivered_customer_date)
                     > DATE(o.order_estimated_delivery_date)
                THEN 1 ELSE 0
            END
        ) AS late_orders
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
    GROUP BY
        delivery_year,
        c.customer_state
    HAVING COUNT(*) >= 20
),
ranked_states AS (
    SELECT
        delivery_year,
        customer_state,
        total_delivered,
        late_orders,
        ROUND(
            late_orders * 100.0 / total_delivered,
            2
        ) AS late_delivery_rate,
        DENSE_RANK() OVER (
            PARTITION BY delivery_year
            ORDER BY late_orders * 100.0 / total_delivered DESC
        ) AS state_rank
    FROM state_delivery
)
SELECT
    delivery_year,
    customer_state,
    total_delivered,
    late_orders,
    late_delivery_rate,
    state_rank
FROM ranked_states
WHERE state_rank <= 5
ORDER BY delivery_year, state_rank;
WITH state_late_delivery AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS delivery_year,
        c.customer_state,
        COUNT(*) AS late_orders,
        AVG(
            DATEDIFF(
                o.order_delivered_customer_date,
                o.order_estimated_delivery_date
            )
        ) AS avg_late_days
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
        AND DATE(o.order_delivered_customer_date)
            > DATE(o.order_estimated_delivery_date)
    GROUP BY
        delivery_year,
        c.customer_state
    HAVING COUNT(*) >= 10
),
ranked_states AS (
    SELECT
        delivery_year,
        customer_state,
        late_orders,
        avg_late_days,
        DENSE_RANK() OVER (
            PARTITION BY delivery_year
            ORDER BY avg_late_days DESC
        ) AS state_rank
    FROM state_late_delivery
)
SELECT
    delivery_year,
    customer_state,
    late_orders,
    ROUND(avg_late_days, 2) AS avg_late_days,
    state_rank
FROM ranked_states
WHERE state_rank <= 5
ORDER BY delivery_year, state_rank;
WITH category_delivery AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS delivery_year,
        COALESCE(
            ct.product_category_name_english,
            'unknown'
        ) AS category,
        COUNT(DISTINCT o.order_id) AS total_orders,
        COUNT(
            DISTINCT CASE
                WHEN DATE(o.order_delivered_customer_date)
                     > DATE(o.order_estimated_delivery_date)
                THEN o.order_id
            END
        ) AS late_orders
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
    GROUP BY
        delivery_year,
        category
    HAVING COUNT(DISTINCT o.order_id) >= 50
),
ranked_categories AS (
    SELECT
        delivery_year,
        category,
        total_orders,
        late_orders,
        ROUND(
            late_orders * 100.0 / total_orders,
            2
        ) AS late_delivery_rate,
        DENSE_RANK() OVER (
            PARTITION BY delivery_year
            ORDER BY late_orders * 100.0 / total_orders DESC
        ) AS category_rank
    FROM category_delivery
)
SELECT
    delivery_year,
    category,
    total_orders,
    late_orders,
    late_delivery_rate,
    category_rank
FROM ranked_categories
WHERE category_rank <= 5
ORDER BY delivery_year, category_rank;
WITH category_delivery AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS delivery_year,
        COALESCE(
            ct.product_category_name_english,
            'unknown'
        ) AS category,
        COUNT(DISTINCT o.order_id) AS total_orders,
        AVG(
            DATEDIFF(
                o.order_delivered_customer_date,
                o.order_purchase_timestamp
            )
        ) AS avg_delivery_days
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
    GROUP BY
        delivery_year,
        category
    HAVING COUNT(DISTINCT o.order_id) >= 50
),
ranked_categories AS (
    SELECT
        delivery_year,
        category,
        total_orders,
        avg_delivery_days,
        DENSE_RANK() OVER (
            PARTITION BY delivery_year
            ORDER BY avg_delivery_days DESC
        ) AS category_rank
    FROM category_delivery
)
SELECT
    delivery_year,
    category,
    total_orders,
    ROUND(avg_delivery_days, 2) AS avg_delivery_days,
    category_rank
FROM ranked_categories
WHERE category_rank <= 5
ORDER BY delivery_year, category_rank;
WITH seller_delivery AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS delivery_year,
        oi.seller_id,
        s.seller_city,
        s.seller_state,
        COUNT(DISTINCT o.order_id) AS total_orders,
        COUNT(
            DISTINCT CASE
                WHEN DATE(o.order_delivered_customer_date)
                     > DATE(o.order_estimated_delivery_date)
                THEN o.order_id
            END
        ) AS late_orders
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN sellers s
        ON oi.seller_id = s.seller_id
    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
        AND o.order_estimated_delivery_date IS NOT NULL
    GROUP BY
        delivery_year,
        oi.seller_id,
        s.seller_city,
        s.seller_state
    HAVING COUNT(DISTINCT o.order_id) >= 20
),
ranked_sellers AS (
    SELECT
        delivery_year,
        seller_id,
        seller_city,
        seller_state,
        total_orders,
        late_orders,
        ROUND(
            late_orders * 100.0 / total_orders,
            2
        ) AS late_delivery_rate,
        DENSE_RANK() OVER (
            PARTITION BY delivery_year
            ORDER BY late_orders * 100.0 / total_orders DESC
        ) AS seller_rank
    FROM seller_delivery
)
SELECT
    delivery_year,
    seller_id,
    seller_city,
    seller_state,
    total_orders,
    late_orders,
    late_delivery_rate,
    seller_rank
FROM ranked_sellers
WHERE seller_rank <= 5
ORDER BY delivery_year, seller_rank;
WITH seller_delivery AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS delivery_year,
        oi.seller_id,
        s.seller_city,
        s.seller_state,
        COUNT(DISTINCT o.order_id) AS total_orders,
        AVG(
            DATEDIFF(
                o.order_delivered_customer_date,
                o.order_purchase_timestamp
            )
        ) AS avg_delivery_days
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN sellers s
        ON oi.seller_id = s.seller_id
    WHERE
        o.order_status = 'delivered'
        AND o.order_delivered_customer_date IS NOT NULL
    GROUP BY
        delivery_year,
        oi.seller_id,
        s.seller_city,
        s.seller_state
    HAVING COUNT(DISTINCT o.order_id) >= 20
),
ranked_sellers AS (
    SELECT
        delivery_year,
        seller_id,
        seller_city,
        seller_state,
        total_orders,
        avg_delivery_days,
        DENSE_RANK() OVER (
            PARTITION BY delivery_year
            ORDER BY avg_delivery_days DESC
        ) AS seller_rank
    FROM seller_delivery
)
SELECT
    delivery_year,
    seller_id,
    seller_city,
    seller_state,
    total_orders,
    ROUND(avg_delivery_days, 2) AS avg_delivery_days,
    seller_rank
FROM ranked_sellers
WHERE seller_rank <= 5
ORDER BY delivery_year, seller_rank;
WITH state_reviews AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS review_year,
        c.customer_state,
        COUNT(r.review_id) AS total_reviews,
        AVG(r.review_score) AS avg_review_score
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN reviews r
        ON o.order_id = r.order_id
    GROUP BY
        review_year,
        c.customer_state
    HAVING COUNT(r.review_id) >= 20
),
ranked_states AS (
    SELECT
        review_year,
        customer_state,
        total_reviews,
        avg_review_score,
        DENSE_RANK() OVER (
            PARTITION BY review_year
            ORDER BY avg_review_score DESC
        ) AS state_rank
    FROM state_reviews
)
SELECT
    review_year,
    customer_state,
    total_reviews,
    ROUND(avg_review_score, 2) AS avg_review_score,
    state_rank
FROM ranked_states
WHERE state_rank <= 5
ORDER BY review_year, state_rank;
WITH state_reviews AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS review_year,
        c.customer_state,
        COUNT(r.review_id) AS total_reviews,
        AVG(r.review_score) AS avg_review_score
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN reviews r
        ON o.order_id = r.order_id
    GROUP BY
        review_year,
        c.customer_state
    HAVING COUNT(r.review_id) >= 20
),
ranked_states AS (
    SELECT
        review_year,
        customer_state,
        total_reviews,
        avg_review_score,
        DENSE_RANK() OVER (
            PARTITION BY review_year
            ORDER BY avg_review_score ASC
        ) AS state_rank
    FROM state_reviews
)
SELECT
    review_year,
    customer_state,
    total_reviews,
    ROUND(avg_review_score, 2) AS avg_review_score,
    state_rank
FROM ranked_states
WHERE state_rank <= 5
ORDER BY review_year, state_rank;
SELECT
    YEAR(o.order_purchase_timestamp) AS review_year,
    r.review_score,
    COUNT(r.review_id) AS total_reviews,
    ROUND(
        COUNT(r.review_id) * 100.0 /
        SUM(COUNT(r.review_id)) OVER (
            PARTITION BY YEAR(o.order_purchase_timestamp)
        ),
        2
    ) AS review_percentage
FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id
GROUP BY
    review_year,
    r.review_score
ORDER BY
    review_year,
    r.review_score;
SELECT
    YEAR(o.order_purchase_timestamp) AS review_year,

    COUNT(r.review_id) AS total_reviews,

    SUM(
        CASE WHEN r.review_score IN (4, 5)
        THEN 1 ELSE 0 END
    ) AS positive_reviews,

    SUM(
        CASE WHEN r.review_score = 3
        THEN 1 ELSE 0 END
    ) AS neutral_reviews,

    SUM(
        CASE WHEN r.review_score IN (1, 2)
        THEN 1 ELSE 0 END
    ) AS negative_reviews,

    ROUND(
        SUM(CASE WHEN r.review_score IN (4, 5)
        THEN 1 ELSE 0 END) * 100.0 /
        COUNT(r.review_id),
        2
    ) AS positive_percentage,

    ROUND(
        SUM(CASE WHEN r.review_score IN (1, 2)
        THEN 1 ELSE 0 END) * 100.0 /
        COUNT(r.review_id),
        2
    ) AS negative_percentage

FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id

GROUP BY
    review_year

ORDER BY
    review_year;
WITH yearly_reviews AS (
    SELECT
        YEAR(o.order_purchase_timestamp) AS review_year,
        COUNT(r.review_id) AS total_reviews
    FROM orders o
    JOIN reviews r
        ON o.order_id = r.order_id
    GROUP BY
        YEAR(o.order_purchase_timestamp)
),
review_growth AS (
    SELECT
        review_year,
        total_reviews,
        LAG(total_reviews) OVER (
            ORDER BY review_year
        ) AS previous_year_reviews
    FROM yearly_reviews
)
SELECT
    review_year,
    total_reviews,
    previous_year_reviews,
    ROUND(
        (total_reviews - previous_year_reviews) * 100.0 /
        NULLIF(previous_year_reviews, 0),
        2
    ) AS review_growth_percentage
FROM review_growth
ORDER BY review_year;
SELECT
    YEAR(o.order_purchase_timestamp) AS review_year,
    COUNT(r.review_id) AS total_reviews,
    ROUND(
        AVG(
            DATEDIFF(
                r.review_answer_timestamp,
                r.review_creation_date
            )
        ),
        2
    ) AS avg_response_days,
    MIN(
        DATEDIFF(
            r.review_answer_timestamp,
            r.review_creation_date
        )
    ) AS min_response_days,
    MAX(
        DATEDIFF(
            r.review_answer_timestamp,
            r.review_creation_date
        )
    ) AS max_response_days
FROM orders o
JOIN reviews r
    ON o.order_id = r.order_id
WHERE
    r.review_answer_timestamp IS NOT NULL
    AND r.review_creation_date IS NOT NULL
GROUP BY
    YEAR(o.order_purchase_timestamp)
ORDER BY
    review_year;
SELECT
    COUNT(DISTINCT oi.order_id) AS total_orders,

    COUNT(*) AS total_items,

    ROUND(SUM(oi.price), 2) AS total_revenue,

    ROUND(
        SUM(oi.price) / COUNT(DISTINCT oi.order_id),
        2
    ) AS average_order_value,

    COUNT(DISTINCT o.customer_id) AS total_customer_records,

    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,

    COUNT(DISTINCT oi.seller_id) AS total_sellers,

    ROUND(AVG(oi.price), 2) AS average_item_price,

    ROUND(SUM(oi.freight_value), 2) AS total_freight,

    ROUND(AVG(r.review_score), 2) AS average_review_score

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN customers c
    ON o.customer_id = c.customer_id

LEFT JOIN reviews r
    ON o.order_id = r.order_id;
SELECT
    (SELECT COUNT(DISTINCT order_id)
     FROM order_items) AS total_orders,

    (SELECT COUNT(*)
     FROM order_items) AS total_items,

    (SELECT ROUND(SUM(price), 2)
     FROM order_items) AS total_revenue,

    (SELECT ROUND(
        SUM(price) / COUNT(DISTINCT order_id), 2
     )
     FROM order_items) AS average_order_value,

    (SELECT COUNT(*)
     FROM customers) AS customer_records,

    (SELECT COUNT(DISTINCT customer_unique_id)
     FROM customers) AS unique_customers,

    (SELECT COUNT(*)
     FROM sellers) AS total_sellers,

    (SELECT ROUND(AVG(price), 2)
     FROM order_items) AS average_item_price,

    (SELECT ROUND(SUM(freight_value), 2)
     FROM order_items) AS total_freight,

    (SELECT ROUND(AVG(review_score), 2)
     FROM reviews) AS average_review_score;