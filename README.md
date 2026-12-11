# Olist E-Commerce Sales & Customer Analysis Using MySQL

## Project Overview

This project analyses the Olist Brazilian e-commerce dataset using MySQL to explore sales performance, product categories, customer purchasing behaviour, payment preferences, delivery performance, customer reviews and seller performance.

The objective is to transform raw e-commerce data into meaningful business insights through SQL queries, data quality checks and reusable database views.

## Tools & Technologies

* MySQL 8.0
* MySQL Workbench
* SQL

## Dataset

The project uses the Brazilian E-Commerce Public Dataset by Olist, obtained from Kaggle.

Source: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

* Original datasets: 9 CSV files.
* Datasets included in this repository: 8 CSV files.
* Geolocation dataset: Excluded because it was not required for this analysis.
* Total records imported: 650,759 across 8 database tables.

The eight CSV files used in this project are included in the DATASETS folder.

## Project Structure

```text

OLIST_SQL_PROJECT/
│
├── DATASETS/
│   └── 8 CSV files used in the analysis
│
└── SQL/
|   ├── 01_CREATE_TABLES.SQL
|   ├── 02_IMPORT_DATA.SQL
|   ├── 03_DATA_QUALITY_CHECKS.SQL
|   ├── 04_ANALYSIS_QUERIES.SQL
|   └── 05_VIEWS.SQL
|___ .gitattributes
|
|___README.md

```
## Database Tables

The database contains 8 tables:

| Table Name | Records |
|---|---:|
| customers | 99,441 |
| sellers | 3,095 |
| products | 32,951 |
| product_category_translation | 71 |
| orders | 99,441 |
| order_items | 112,650 |
| order_payments | 103,886 |
| order_reviews | 99,224 |
| *Total* | *650,759* |

## SQL Analysis Performed

The project includes the following analysis:

1. Overall business performance
2. Monthly sales trends
3. Product category revenue
4. Top-performing products
5. Top customers by revenue
6. Payment method analysis
7. Delivery performance
8. Customer review analysis
9. Seller performance
10. Monthly order volume trends

## Key Business Findings

### 1. Overall Business Performance

* Total orders: 99,441.
* Delivered orders: 96,478.
* Canceled orders: 625.
* Unavailable orders: 609.
* Total delivered product revenue: R$13,221,498.11.
* Average delivered product revenue per order: R$137.04.

### 2. Monthly Sales Trends

* November 2017 recorded the highest monthly revenue at R$987,765.37.
* Revenue generally increased throughout 2017.
* Revenue declined during the later months of the available 2018 data, with some monthly fluctuations.

### 3. Product Category Performance

The highest-revenue categories were:


| Rank | Product Category | Revenue (R$) |
|---:|---|---:|
| 1 | Health & Beauty | 1,233,131.72 |
| 2 | Watches & Gifts | 1,166,176.98 |
| 3 | Bed, Bath & Table | 1,023,434.76 |

### 4. Product Performance

* The highest-revenue product generated R$63,560 in revenue.
* Another product recorded the highest order-item count, with 520 order items.

### 5. Customer Analysis

* The highest-spending customer generated R$13,440 in revenue.
* Most customers in the top 10 revenue ranking placed only one order.

### 6. Payment Preferences

* Credit cards were the most widely used payment method.
* Boleto was the second-largest payment method by payment value.

### 7. Delivery Performance

* Average delivery time was 12.50 days.
* Orders were delivered an average of 11.88 days before their estimated delivery dates.

### 8. Customer Reviews

* Five-star reviews were the most common.
* The review distribution was generally positive, although 1-star reviews were also notable.

### 9. Seller Performance

* The highest-revenue seller generated R$226,987.93 across 1,124 orders.
* Another seller recorded the highest order volume, with 1,772 orders.

## Data Quality Checks

Data quality checks were performed to identify missing values, repeated review IDs and incomplete order date information.

### Key observations included:

* 610 products had missing category and descriptive attributes.
* Some product physical attributes contained missing values.
* Repeated review IDs were identified across different orders.
* Some delivered orders had missing delivery-related timestamps.

Records were retained rather than arbitrarily deleted. Data limitations were documented for interpretation.

## SQL Concepts Demonstrated

* Database and table creation
* Primary and foreign keys
* Data import using LOAD DATA INFILE
* Data quality checks
* INNER JOIN and LEFT JOIN
* Aggregate functions
* GROUP BY and ORDER BY
* Subqueries
* Date and string functions
* Conditional expressions
* Views using CREATE OR REPLACE VIEW

## Reusable SQL Views

Three views were created:

* VW_MONTHLY_SALES
* VW_CATEGORY_REVENUE
* VW_SELLER_PERFORMANCE

These views provide reusable summaries of monthly sales, category revenue and seller performance.

## Notes and Limitations

* Revenue calculations in the sales and category analyses use product prices and exclude freight charges.
* The analysis focuses on delivered orders where specified.
* The geolocation dataset was not included.
* Missing and incomplete source data may affect some analytical results.
* The dataset represents historical transactions and should not be interpreted as current business performance.

## Conclusion

This project demonstrates the use of MySQL to organise, validate and analyse a relational e-commerce dataset. It translates raw transaction data into business insights that can support sales monitoring, product performance evaluation, customer analysis and operational decision-making.
