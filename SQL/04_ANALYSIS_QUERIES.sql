USE olist_ecommerce;
/*
---------------------------
 OVERALL BUSINESS PERFORMANCE
-----------------------------
*/

-- OVERALL ORDER STATUS

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- TOTAL REVENUE FROM DELIVERED ORDERS

SELECT
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';


-- AVERAGE ORDER VALUE 
SELECT
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2)
        AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered';

/*

Key Findings:
- Total orders: 99,441
- Delivered orders: 96,478
- Cancelled orders: 625
- Unavailable orders: 609
- Delivered product revenue: R$13,221,498.11
- Average revenue per delivered order: R$137.04 (excluding freight).

*/


/*
----------------------------------------
MONTHLY SALES PERFORMANCE
----------------------------------------
*/

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    ROUND(SUM(oi.price), 2) AS monthly_revenue
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY sales_month
ORDER BY sales_month;

/*

Business Findings:
- Monthly revenue generally increased throughout 2017.
- November 2017 recorded the highest monthly revenue in 2017.
- May 2018 recorded the highest monthly revenue in the available 2018 data.
- Revenue declined between May and August 2018.
- Early months have limited data and should be interpreted cautiously.
- Monthly figures are grouped by purchase month and include delivered orders only.

*/

/*
----------------------------------------
PRODUCT PERFORMANCE
----------------------------------------
*/

-- REVENUE BY PRODUCT

SELECT
    COALESCE(t.product_category_name_english, 'Unknown') AS category,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_translation t
    ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY total_revenue DESC;


/*
Business Findings:
- Health & Beauty generated the highest product revenue.
- Watches & Gifts ranked second.
- Bed, Bath & Table ranked third.
- The top five categories were the strongest revenue contributors.
- Products with missing or untranslated category information generated R$175,967.21.
*/

-- TOP 10 PRODUCTS BY REVENUE

SELECT
    oi.product_id,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(*) AS items_sold
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.product_id
ORDER BY total_revenue DESC
LIMIT 10;

/*
Business Findings:
- The top revenue-generating product earned R$63,560.00.
- The highest-revenue product accounted for 194 order items.
- Another product recorded the highest sales volume at 520 units.
- Revenue and sales volume do not always rank products equally.
*/

-- TOP 10 CUSTOMERS BY REVENUE


SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_unique_id
ORDER BY total_revenue DESC
LIMIT 10;

/*
Business Findings:
- The highest-revenue customer generated R$13,440.00.
- This customer placed one delivered order.
- The second-highest customer generated R$7,388.00 across two orders.
- Most customers in the top 10 generated their revenue from a single order.
*/

/*
------------------------------------------
PAYMENT METHOD ANALYSIS
------------------------------------------
*/

SELECT
    op.payment_type,
    COUNT(DISTINCT op.order_id) AS total_orders,
    ROUND(SUM(op.payment_value), 2) AS total_payment
FROM order_payments op
JOIN orders o
    ON op.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY op.payment_type
ORDER BY total_payment DESC;

/*
Business Findings:
- Credit cards were the most widely used payment method.
- Credit card payments generated R$12,101,094.88.
- Boleto ranked second with R$2,769,932.58.
- Vouchers and debit cards contributed smaller payment values.
- An order may contain multiple payment records or payment methods.
*/

/*
---------------------------------------
DELIVERY PERFORMANCE
----------------------------------------
*/

-- AVERAGE DELIVERY TIME

SELECT
    ROUND(
        AVG(DATEDIFF(
            order_delivered_customer_date,
            order_purchase_timestamp
        )), 2
    ) AS average_delivery_days
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;
  
/*
Business Findings:
- Average delivery time was 12.50 days.
- Delivery time is calculated from purchase date to customer delivery date.
- Only delivered orders with recorded delivery dates were included.
*/

-- ACTUAL VS ESTIMATED DELIVERY

SELECT
    ROUND(
        AVG(DATEDIFF(
            order_estimated_delivery_date,
            order_delivered_customer_date
        )), 2
    ) AS average_days_early
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL;
  
  /*
Business Findings:
- Orders were delivered an average of 11.88 days before the estimated delivery date.
- This indicates that actual delivery was generally faster than the estimated timeframe.
*/

/*
-----------------------------------------
CUSTOMER REVIEW ANALYSIS
------------------------------------------
*/

-- CUSTOMER REVIEW SCORE DISTRIBUTION

SELECT
    review_score,
    COUNT(*) AS total_reviews
FROM order_reviews
GROUP BY review_score
ORDER BY review_score DESC;

/*
Business Findings:
- 5-star reviews were the most common, with 57,328 reviews.
- 4-star reviews ranked second, with 19,142 reviews.
- 1-star reviews (11,424) exceeded 2-star reviews (3,151).
- Overall review scores were generally positive, although negative
  reviews indicate opportunities to improve customer experience.
*/

/*
----------------------------------
SELLER PERFORMANCE
---------------------------------
*/

-- TOP 10 SELLERS BY REVENUE


SELECT
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id
ORDER BY total_revenue DESC
LIMIT 10;

/*
Business Findings:
- The top seller generated R$226,987.93 in delivered product revenue.
- The highest-revenue seller fulfilled 1,124 orders.
- Another seller recorded the highest order count at 1,772 orders.
- Seller revenue and order volume do not always rank sellers equally.
*/

/*
--------------------------------
MONTHLY ORDER VOLUME
--------------------------------
*/
SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(*) AS total_orders
FROM orders
WHERE order_status = 'delivered'
GROUP BY order_month
ORDER BY order_month;

/*
Business Findings:
- Monthly order volume generally increased throughout 2017.
- November 2017 recorded the highest volume with 7,289 delivered orders.
- Order volume remained relatively high during the first half of 2018.
- A decline occurred between March and June 2018.
- Early 2016 contains very limited data and should be interpreted cautiously.
- Monthly figures are grouped by purchase month and include delivered orders only.
*/
