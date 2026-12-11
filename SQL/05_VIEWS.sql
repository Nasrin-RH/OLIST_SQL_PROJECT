USE olist_ecommerce;

/*
--------------------------------------------
 1. MONTHLY SALES VIEW
--------------------------------------------
*/


CREATE OR REPLACE VIEW vw_monthly_sales AS
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.price) AS total_revenue,
    ROUND(AVG(order_totals.order_revenue), 2) AS average_order_value
FROM orders o
JOIN order_items oi
    ON o.order_id = oi.order_id
JOIN (
    SELECT
        order_id,
        SUM(price) AS order_revenue
    FROM order_items
    GROUP BY order_id
) order_totals
    ON o.order_id = order_totals.order_id
WHERE o.order_status = 'delivered'
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m');

/*
---------------------------------------------
 2. PRODUCT CATEGORY REVENUE VIEW
---------------------------------------------
*/
CREATE OR REPLACE VIEW vw_category_revenue AS
SELECT
    COALESCE(
        pct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS product_category,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_order_items,
    SUM(oi.price) AS total_revenue
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN product_category_translation pct
    ON p.product_category_name = pct.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY
    COALESCE(
        pct.product_category_name_english,
        p.product_category_name,
        'Unknown'
    );

/*
-------------------------------------------
3. SELLER PERFORMANCE VIEW
--------------------------------------------
*/
CREATE OR REPLACE VIEW vw_seller_performance AS
SELECT
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(*) AS total_order_items,
    SUM(oi.price) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS average_item_price
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id;

/*
--------------------------------------------
VIEW VERIFICATION
--------------------------------------------
*/
SHOW FULL TABLES
WHERE Table_type = 'VIEW';

SELECT * FROM vw_monthly_sales
ORDER BY sales_month;

SELECT * FROM vw_category_revenue
ORDER BY total_revenue DESC
LIMIT 10;

SELECT * FROM vw_seller_performance
ORDER BY total_revenue DESC
LIMIT 10;


/*
-----------------------------------------
KEY FINDINGS FROM VIEWS
-----------------------------------------

1. MONTHLY SALES
- November 2017 recorded the highest monthly revenue
  at R$987,765.37.
- Revenue generally increased throughout 2017.
- Revenue declined from May to June 2018,
  recovered in July, and declined again in August.

2. PRODUCT CATEGORY REVENUE
- Health & Beauty generated the highest revenue
  at R$1,233,131.72.
- Watches & Gifts ranked second, followed by
  Bed, Bath & Table.

3. SELLER PERFORMANCE
- Seller 4869f7a5dfa277a7dca6462dcf3b52b2
  generated the highest revenue at R$226,987.93 across 1,124 orders.
- Seller 4a3ca9315b744ce9f8e9374361493884
  recorded the highest order volume with 1,772 orders.

Note:
- Revenue calculations include product prices only
  and exclude freight charges.
- All three views analyse delivered orders only.

*/