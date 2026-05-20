--We run this query,
--to find missing IDs and missing descriptions of the products.
SELECT
COUNT(CASE WHEN customer_id IS NULL THEN 1 END) as missing_customers,
COUNT(CASE WHEN description IS NULL THEN 1 END) as missing_descriptions,
COUNT(*) as total_rows
FROM raw_sales;


--We run this query to find negative values
SELECT 
COUNT(*) as Negative_quantity_rows
FROM raw_sales
WHERE quantity <=0;

--Now we create the clean table and filter out invalid rows
CREATE TABLE clean_sales AS
SELECT 
invoice_no,
stock_code,
description,
quantity,
--We convert invoice_date from VARCHAR to actual TIMESTAMP time-series analysis.
TO_TIMESTAMP(invoice_date,'MM/DD/YYYY HH24:MI') as invoice_date,
unit_price,
--Replace missing IDs by assigning them as 'unknown' category to avoid errors.
COALESCE(customer_id,'Unknown') as customer_id,
country,
--Calculate the total revenue per line item
(quantity * unit_price) as total_revenue
FROM raw_sales
WHERE quantity > 0
  AND unit_price > 0 
  AND description IS NOT NULL;

 --Cleaned over 11.800 rows(results of the remaining cleaned rows)
 SELECT COUNT(*) FROM clean_sales


--Data Analysis for business insights,
--with clean and cooperative data
--1.Top 5 products by total revenue
SELECT
stock_code,
description,
SUM(quantity) as total_units_sold,
SUM(total_revenue) as total_generated_revenue
FROM clean_sales
GROUP BY stock_code,description
ORDER BY total_generated_revenue DESC
LIMIT 5;

--2.Top 5 international markets by revenue (excluding UK)
SELECT
country,
SUM(total_revenue) as total_international_revenue
FROM clean_sales
WHERE country != 'United Kingdom'
GROUP BY country
ORDER BY total_international_revenue DESC
LIMIT 5;

--3.Monthly revenue trend analysis
SELECT 
TO_CHAR(invoice_date, 'Month YYYY') AS sales_month,
SUM(total_revenue) AS monthly_revenue,
COUNT(DISTINCT invoice_no) AS total_orders
FROM clean_sales
GROUP BY DATE_TRUNC('month',invoice_date),TO_CHAR(invoice_date, 'Month YYYY')
ORDER BY DATE_TRUNC('month',invoice_date) ASC;