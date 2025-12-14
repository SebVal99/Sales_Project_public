-- Query 1: Preview the first 10 rows of the raw transactions table to inspect its structure and data
SELECT * FROM `nomadic-line-476012-t4.data_raw.transactions_raw` 
LIMIT 10

-- Query 2: Create a new schema/database for processed data if it doesn't already exist
CREATE SCHEMA `nomadic-line-476012-t4.data_processed`;

-- Query 3: Create a cleaned transactions table by filtering out records with missing CustomerID or invalid quantities/prices
CREATE OR REPLACE TABLE `nomadic-line-476012-t4.data_processed.transactions_cleaned` AS
SELECT *
FROM `nomadic-line-476012-t4.data_raw.transactions_raw`
WHERE CustomerID IS NOT NULL
  AND Quantity > 0
  AND UnitPrice > 0;

-- Query 4: Add a TotalPrice column to each transaction by multiplying Quantity and UnitPrice
CREATE OR REPLACE TABLE `nomadic-line-476012-t4.data_processed.transactions_with_total` AS
SELECT *,
       Quantity * UnitPrice AS TotalPrice
FROM `nomadic-line-476012-t4.data_processed.transactions_cleaned`;

-- Query 5: Aggregate transaction data by customer to calculate total orders, total revenue, and average order value
CREATE OR REPLACE TABLE `nomadic-line-476012-t4.data_processed.revenue_per_customer` AS
SELECT 
    CustomerID,
    COUNT(DISTINCT InvoiceNo) AS TotalOrders,
    SUM(TotalPrice) AS TotalRevenue,
    AVG(TotalPrice) AS AvgOrderValue
FROM `nomadic-line-476012-t4.data_processed.transactions_with_total`
GROUP BY CustomerID;

