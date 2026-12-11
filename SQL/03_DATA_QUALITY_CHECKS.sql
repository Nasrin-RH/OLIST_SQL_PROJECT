USE olist_ecommerce;

-- QUICK MISSING-VALUE OVERVIEW
-- Checks one representative column from each table

SELECT 'customers' AS table_name,
       SUM(customer_unique_id IS NULL) AS missing_values
FROM customers

UNION ALL

SELECT 'sellers',
       SUM(seller_zip_code_prefix IS NULL)
FROM sellers

UNION ALL

SELECT 'products',
       SUM(product_category_name IS NULL)
FROM products

UNION ALL

SELECT 'product_category_translation',
       SUM(product_category_name_english IS NULL)
FROM product_category_translation

UNION ALL

SELECT 'orders',
       SUM(order_purchase_timestamp IS NULL)
FROM orders

UNION ALL

SELECT 'order_items',
       SUM(product_id IS NULL)
FROM order_items

UNION ALL

SELECT 'order_payments',
       SUM(payment_type IS NULL)
FROM order_payments

UNION ALL

SELECT 'order_reviews',
       SUM(review_score IS NULL)
FROM order_reviews;



-- CUSTOMER
SELECT
    COUNT(CASE WHEN customer_unique_id IS NULL THEN 1 END) AS missing_unique_id,
    COUNT(CASE WHEN customer_zip_code_prefix IS NULL THEN 1 END) AS missing_zip_code,
    COUNT(CASE WHEN customer_city IS NULL THEN 1 END) AS missing_city,
    COUNT(CASE WHEN customer_state IS NULL THEN 1 END) AS missing_state
FROM customers;

-- SELLERS
SELECT
    COUNT(CASE WHEN seller_zip_code_prefix IS NULL THEN 1 END) AS missing_zip_code,
    COUNT(CASE WHEN seller_city IS NULL THEN 1 END) AS missing_city,
    COUNT(CASE WHEN seller_state IS NULL THEN 1 END) AS missing_state
FROM sellers;

-- PRODUCTS
SELECT
    COUNT(CASE WHEN product_category_name IS NULL THEN 1 END) AS missing_category,
    COUNT(CASE WHEN product_name_lenght IS NULL THEN 1 END) AS missing_name_length,
    COUNT(CASE WHEN product_description_lenght IS NULL THEN 1 END) AS missing_description_length,
    COUNT(CASE WHEN product_photos_qty IS NULL THEN 1 END) AS missing_photo_count,
    COUNT(CASE WHEN product_weight_g IS NULL THEN 1 END) AS missing_weight,
    COUNT(CASE WHEN product_length_cm IS NULL THEN 1 END) AS missing_length,
    COUNT(CASE WHEN product_height_cm IS NULL THEN 1 END) AS missing_height,
    COUNT(CASE WHEN product_width_cm IS NULL THEN 1 END) AS missing_width
FROM products;

-- PRODUCT CATEGORY TRANSLATION

SELECT
    COUNT(CASE WHEN product_category_name_english IS NULL THEN 1 END) AS missing_english_category
FROM product_category_translation;

-- ORDERS

SELECT
    COUNT(CASE WHEN order_approved_at IS NULL THEN 1 END) AS missing_approval_date,
    COUNT(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 END) AS missing_carrier_date,
    COUNT(CASE WHEN order_delivered_customer_date IS NULL THEN 1 END) AS missing_delivery_date,
    COUNT(CASE WHEN order_estimated_delivery_date IS NULL THEN 1 END) AS missing_estimated_date
FROM orders;

-- ORDER ITEMS
SELECT
    COUNT(CASE WHEN shipping_limit_date IS NULL THEN 1 END) AS missing_shipping_limit,
    COUNT(CASE WHEN price IS NULL THEN 1 END) AS missing_price,
    COUNT(CASE WHEN freight_value IS NULL THEN 1 END) AS missing_freight
FROM order_items;

-- ORDER PAYMENTS

SELECT
    COUNT(CASE WHEN payment_type IS NULL THEN 1 END) AS missing_payment_type,
    COUNT(CASE WHEN payment_installments IS NULL THEN 1 END) AS missing_installments,
    COUNT(CASE WHEN payment_value IS NULL THEN 1 END) AS missing_payment_value
FROM order_payments;

-- ORDER REVIEWS

SELECT
    COUNT(CASE WHEN review_score IS NULL THEN 1 END) AS missing_review_score,
    COUNT(CASE WHEN review_comment_title IS NULL THEN 1 END) AS missing_review_title,
    COUNT(CASE WHEN review_comment_message IS NULL THEN 1 END) AS missing_review_message,
    COUNT(CASE WHEN review_creation_date IS NULL THEN 1 END) AS missing_creation_date,
    COUNT(CASE WHEN review_answer_timestamp IS NULL THEN 1 END) AS missing_answer_date
FROM order_reviews;

/*
DATA QUALITY FINDINGS: MISSING VALUES

- Customer and seller tables contain no missing values
  in the checked columns.
- 610 products have missing category and descriptive attributes
  (name length, description length and photo count).
- Two products have missing values in each of the checked
  physical attribute columns (weight and dimensions).
- Orders contain missing approval and delivery timestamps.
- Missing review titles and messages are common;
  review scores are complete.
- Order items and payment records have no missing values
  in the checked columns.

Missing values were investigated and retained.
No records were deleted or modified.
*/

-- MISSING ORDER DATES

SELECT
    order_status,
    COUNT(*) AS total_orders,
    COUNT(CASE WHEN order_approved_at IS NULL THEN 1 END) AS missing_approval_date,
    COUNT(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 END) AS missing_carrier_date,
    COUNT(CASE WHEN order_delivered_customer_date IS NULL THEN 1 END) AS missing_delivery_date
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

SELECT
    order_id,
    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM orders
WHERE order_status = 'delivered'
  AND (
      order_approved_at IS NULL
      OR order_delivered_carrier_date IS NULL
      OR order_delivered_customer_date IS NULL
  );
  
  /*
Finding:
23 delivered orders contain 24 missing date values.

Missing approval dates: 14
Missing carrier dates: 2
Missing customer delivery dates: 8

These records are retained without modification.
The missing timestamps are documented as data-quality limitations.
*/

-- DUPLICATE RECORDS CHECKING

SELECT
    review_id,
    COUNT(*) AS occurrence_count
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC;

SELECT
    review_id,
    COUNT(*) AS occurrence_count,
    COUNT(DISTINCT order_id) AS different_orders,
    COUNT(DISTINCT review_score) AS different_scores
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC;


SELECT
    review_record_id,
    review_id,
    order_id,
    review_score,
    review_comment_title,
    review_comment_message,
    review_creation_date,
    review_answer_timestamp
FROM order_reviews
WHERE review_id = '08528f70f579f0c830189efc523d2182'
ORDER BY order_id;

/*
Finding:
789 review IDs are repeated across multiple orders.
Each repeated review ID is associated with different order IDs
and has the same review score.

764 review IDs occurred twice.
25 review IDs occurred three times.

A sample review ID was inspected. Its three records contain
identical review content and timestamps but belong to three
different orders.

These records are retained because they represent separate
order-review records. No rows were deleted.
*/


SELECT
    review_id,
    order_id,
    COUNT(*) AS occurrence_count
FROM order_reviews
GROUP BY review_id, order_id
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC;

-- No review_id occurs more than once within the same order_id.