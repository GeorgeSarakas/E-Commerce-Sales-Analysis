# International E-Commerce Performance Analytics Dashboard
**End-to-End SQL Data Engineering & Power BI Business Intelligence Project**

## 1. About the Project
In this project, I took a big, messy dataset with over 530,000 sales rows and turned it into a clean, professional Power BI dashboard. I uploaded the raw data into a PostgreSQL database, cleaned it using SQL queries, and then connected it to Power BI to show the most important business numbers (KPIs).

### What I Discovered in the Data:
* **Total Revenue:** €10.67M
* **Total Unique Orders:** 20,000
* **Average Order Value (AOV):** €534.40 *(This shows that most customers are wholesale/B2B buyers who buy in large quantities)*
* **Best Month:** November 2011 *(The sales went over €1.5M in this month because of winter shopping and discounts)*

## 2. Tools I Used
* **Database:** PostgreSQL / pgAdmin 4
* **Dashboard & Charts:** Power BI Desktop
* **Languages:** SQL (for cleaning and searching data) and DAX (for Power BI calculations)

---

## 3. Data Cleaning with SQL (PostgreSQL)
The raw data had many mistakes. It had missing customer names, missing product descriptions, and rows with negative quantities (which means canceled orders). 

### How I Cleaned the Data:
1. **Finding Mistakes:** I wrote SQL queries to count how many rows had missing data or negative prices.
2. **Fixing the Mistakes:** I removed all rows where the quantity was 0 or less (`quantity > 0`), rows where the price was 0 or less (`unit_price > 0`), and rows with no description. In total, **I found and deleted 11,800 bad records**.
3. **Fixing Dates:** I changed the date text format into a real date format using `TO_TIMESTAMP`.
4. **Handling Missing Customers:** If a row did not have a Customer ID, I used `COALESCE` to write "Unknown" instead of leaving it blank.

### My SQL Code:
```sql
-- Check for missing values and total rows
SELECT
    COUNT(CASE WHEN customer_id IS NULL THEN 1 END) AS missing_customers,
    COUNT(CASE WHEN description IS NULL THEN 1 END) AS missing_descriptions,
    COUNT(*) AS total_rows
FROM raw_sales;

-- Check for negative quantities (canceled orders)
SELECT 
    COUNT(*) AS negative_quantity_rows
FROM raw_sales
WHERE quantity <= 0;

-- Create a new table with clean data only
CREATE TABLE clean_sales AS
SELECT 
    invoice_no,
    stock_code,
    description,
    quantity,
    -- Convert to timestamp
    TO_TIMESTAMP(invoice_date, 'MM/DD/YYYY HH24:MI') AS invoice_date,
    unit_price,
    -- Named missing identifiers as 'Unknown' to avoid NULL errors
    COALESCE(customer_id, 'Unknown') AS customer_id,
    country,
    (quantity * unit_price) AS total_revenue
FROM raw_sales
WHERE quantity > 0
  AND unit_price > 0 
  AND description IS NOT NULL;

-- Check how many clean rows we have now
SELECT COUNT(*) FROM clean_sales;

-- Find the top 5 best-selling products
SELECT
    stock_code,
    description,
    SUM(quantity) AS total_units_sold,
    SUM(total_revenue) AS total_generated_revenue
FROM clean_sales
GROUP BY stock_code, description
ORDER BY total_generated_revenue DESC
LIMIT 5;

-- Find the top 5 countries (without the UK)
SELECT
    country,
    SUM(total_revenue) AS total_international_revenue
FROM clean_sales
WHERE country != 'United Kingdom'
GROUP BY country
ORDER BY total_international_revenue DESC
LIMIT 5;

-- See sales trend month by month
SELECT 
    TO_CHAR(invoice_date, 'Month YYYY') AS sales_month,
    SUM(total_revenue) AS monthly_revenue,
    COUNT(DISTINCT invoice_no) AS total_orders
FROM clean_sales
GROUP BY DATE_TRUNC('month', invoice_date), TO_CHAR(invoice_date, 'Month YYYY')
ORDER BY DATE_TRUNC('month', invoice_date) ASC;
```
4. Semantic Data Modeling & BI Architecture (Power BI)
After cleaning the data in PostgreSQL, I imported the clean_sales table into Power BI.

Creating Business Metrics (DAX):
I created a special folder named _KPIs and wrote 3 simple formulas using DAX to calculate the business totals:
```DAX
// Total Enterprise Revenue Cumulative Formula
Total Revenue = SUM(clean_sales[total_revenue])

// Distinct Volume of Managed Operations (Unique Orders)
Total Orders = DISTINCTCOUNT(clean_sales[invoice_no])

// Average Transaction Value per Unique Order Matrix (AOV)
Average Order Value = DIVIDE([Total Revenue], [Total Orders], 0). ```

```
Time-Series Inconsistency Resolution (Temporal Sorting Fix)
Fixing the Month Sorting Bug:
Power BI normally sorts months alphabetically (April, August, December...). To fix this and show the months in the correct order, I created a new column:
  ```sales_month = FORMAT(clean_sales[invoice_date], "YYYY-MM (MMMM)"). ```

Dashboard Design & Visuals
The dashboard has a clean design and uses 3 main parts:

KPI Cards at the Top: These show the three main numbers (Total Revenue, Total Orders, and Average Order Value) instantly.

Sales Trend Line Chart: This shows sales over time. It shows that sales are low in January and February but go very high in November (over €1.5M).

Country Bar Chart: This shows which international countries bring in the most money. I used a filter to hide the United Kingdom (because it was too big) so I could see the other countries clearly. The top 3 international markets are the Netherlands, Ireland, and Germany.

6. Business Insights (What this data means for the company)
B2B Customers: The Average Order Value is very high (€534.40). This means the company sells mostly to other businesses (Wholesale/B2B) who buy in bulk, not small everyday shoppers.

Winter Peak (Q4): More than 35% of all yearly sales happen in the last two months of the year (November and December). The company needs to have more stock and better shipping ready before November.

Europe Focus: The Netherlands, Ireland, and Germany are the best countries outside the UK. The company should spend more marketing money there.



7. How to Use This Project
SQL: Run the SQL script in your PostgreSQL database to clean the raw data.

Power BI: Open the Ecom_Sales_Analysis_Dashboard.pbix file to see and click around the interactive dashboard.

## Data Source
The dataset used for this project is the publicly available **Brazilian E-Commerce Public Dataset by Olist** from Kaggle. 
It contains 100k real, anonymized orders from 2016 to 2018 in Brazil.
*(Note: Raw CSV data files are excluded from this repository due to file size limitations).*

Developed by George Sarakas

Computer Science Graduate | Data Analyst

Looking for Remote Junior Data Analyst jobs worldwide.
