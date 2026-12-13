-- TXON Task 02: SQL Data Extraction & Aggregation
-- Database: SQLite. Import retail_sales_raw.csv as table retail_sales.

-- 1. Basic inspection
SELECT * FROM retail_sales LIMIT 10;
SELECT COUNT(*) AS row_count FROM retail_sales;
SELECT Region, COUNT(*) AS line_items
FROM retail_sales GROUP BY Region ORDER BY line_items DESC;

-- 2. Filter and sort
SELECT Order_ID, Order_Date, Region, Category, Sales, Profit
FROM retail_sales
WHERE Sales > 500
ORDER BY Sales DESC
LIMIT 20;

-- 3. Aggregations
SELECT Category, ROUND(SUM(Sales),2) AS total_sales,
       ROUND(SUM(Profit),2) AS total_profit,
       ROUND(AVG(Sales),2) AS avg_line_sales,
       COUNT(*) AS line_items
FROM retail_sales
GROUP BY Category
ORDER BY total_sales DESC;

-- 4. HAVING
SELECT Region, ROUND(SUM(Sales),2) AS total_sales
FROM retail_sales
GROUP BY Region
HAVING SUM(Sales) > 10000
ORDER BY total_sales DESC;

-- 5. Monthly sales trend (SQLite)
SELECT strftime('%Y-%m', Order_Date) AS order_month,
       ROUND(SUM(Sales),2) AS monthly_sales
FROM retail_sales
GROUP BY order_month
ORDER BY order_month;

-- 6. Create a customer dimension
DROP TABLE IF EXISTS customers;

CREATE TABLE customers AS
SELECT
    TRIM(Customer_Name) AS Customer_Name
FROM retail_sales
WHERE Customer_Name IS NOT NULL
  AND TRIM(Customer_Name) <> ''
GROUP BY TRIM(Customer_Name);


-- 7. Create an order summary
DROP TABLE IF EXISTS orders;

CREATE TABLE orders AS
SELECT
    Order_ID,
    MIN(Order_Date) AS Order_Date,
    TRIM(Customer_Name) AS Customer_Name,
    SUM(Sales) AS Order_Sales,
    SUM(Profit) AS Order_Profit
FROM retail_sales
GROUP BY Order_ID, TRIM(Customer_Name);


-- 8. INNER JOIN: Top customers by spend
SELECT
    c.Customer_Name,
    COUNT(DISTINCT o.Order_ID) AS total_orders,
    ROUND(SUM(o.Order_Sales), 2) AS total_spend
FROM customers c
INNER JOIN orders o
    ON c.Customer_Name = o.Customer_Name
GROUP BY c.Customer_Name
ORDER BY total_spend DESC
LIMIT 10;


-- 9. LEFT JOIN: Keep every customer
SELECT
    c.Customer_Name,
    COUNT(DISTINCT o.Order_ID) AS total_orders,
    COALESCE(ROUND(SUM(o.Order_Sales), 2), 0) AS total_spend
FROM customers c
LEFT JOIN orders o
    ON c.Customer_Name = o.Customer_Name
GROUP BY c.Customer_Name
ORDER BY total_spend DESC;

-- 10. Data quality checks
SELECT COUNT(*) AS null_sales_rows FROM retail_sales WHERE Sales IS NULL;
SELECT COUNT(*) AS blank_customer_names
FROM retail_sales WHERE TRIM(Customer_Name) = '';
