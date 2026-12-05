
-- ============================================================
-- AMAZON E-COMMERCE SALES ANALYTICS
-- FILE: Business_Analysis.sql
-- PURPOSE: Data Exploration, Business Analysis and Validation
-- DATABASE: amazon_ecommerce
-- TABLE: amazon_sales
-- ============================================================

USE amazon_ecommerce;


-- ============================================================
-- SECTION 1: BASIC DATA EXPLORATION
-- ============================================================

-- 1. Total Records
SELECT COUNT(*) AS Total_Records
FROM amazon_sales;

-- 2. Display First 10 Records
SELECT *
FROM amazon_sales
LIMIT 10;

-- 3. Display Selected Columns
SELECT
    OrderID,
    OrderDate,
    ProductName,
    Category,
    Quantity,
    TotalAmount
FROM amazon_sales
LIMIT 10;

-- 4. Delivered Orders
SELECT *
FROM amazon_sales
WHERE OrderStatus = 'Delivered'
LIMIT 10;

-- 5. Products with Unit Price Above 500
SELECT
    ProductName,
    UnitPrice
FROM amazon_sales
WHERE UnitPrice > 500
LIMIT 10;

-- 6. Orders from India
SELECT
    OrderID,
    CustomerName,
    Country,
    TotalAmount
FROM amazon_sales
WHERE Country = 'India'
LIMIT 10;

-- 7. Top 10 Orders Above 1000
SELECT
    OrderID,
    CustomerName,
    TotalAmount
FROM amazon_sales
WHERE TotalAmount > 1000
ORDER BY TotalAmount DESC
LIMIT 10;


-- ============================================================
-- SECTION 2: KEY BUSINESS METRICS
-- ============================================================

-- 8. Total Revenue
SELECT
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales;

-- 9. Total Orders
SELECT
    COUNT(DISTINCT OrderID) AS Total_Orders
FROM amazon_sales;

-- 10. Average Order Value
SELECT
    AVG(TotalAmount) AS Average_Order_Value
FROM amazon_sales;

-- 11. Overall Business Summary
SELECT
    COUNT(DISTINCT OrderID) AS Total_Orders,
    COUNT(DISTINCT CustomerID) AS Total_Customers,
    SUM(Quantity) AS Total_Quantity_Sold,
    SUM(TotalAmount) AS Total_Revenue,
    AVG(TotalAmount) AS Average_Order_Value
FROM amazon_sales;


-- ============================================================
-- SECTION 3: CATEGORY ANALYSIS
-- ============================================================

-- 12. Revenue by Category
SELECT
    Category,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY Category
ORDER BY Total_Revenue DESC;

-- 13. Category Performance
SELECT
    Category,
    COUNT(*) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY Category
ORDER BY Total_Revenue DESC;

-- 14. Highest Revenue Category
SELECT
    Category,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY Category
ORDER BY Total_Revenue DESC
LIMIT 1;

-- 15. Category Performance Classification
-- Ranking-based classification:
-- Top 2 categories: Excellent
-- Middle 2 categories: Good
-- Remaining categories: Needs Improvement

WITH Category_Ranking AS (
    SELECT
        Category,
        SUM(TotalAmount) AS Total_Revenue,
        DENSE_RANK() OVER (
            ORDER BY SUM(TotalAmount) DESC
        ) AS Revenue_Rank
    FROM amazon_sales
    GROUP BY Category
)
SELECT
    Category,
    Total_Revenue,
    Revenue_Rank,
    CASE
        WHEN Revenue_Rank <= 2 THEN 'Excellent'
        WHEN Revenue_Rank <= 4 THEN 'Good'
        ELSE 'Needs Improvement'
    END AS Performance
FROM Category_Ranking
ORDER BY Revenue_Rank;


-- ============================================================
-- SECTION 4: COUNTRY AND CITY ANALYSIS
-- ============================================================

-- 16. Revenue by Country
SELECT
    Country,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY Country
ORDER BY Total_Revenue DESC;

-- 17. Highest Revenue Country
SELECT
    Country,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY Country
ORDER BY Total_Revenue DESC
LIMIT 1;

-- 18. Top 10 Cities by Revenue
SELECT
    City,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY City
ORDER BY Total_Revenue DESC
LIMIT 10;

-- 19. Country Sales Ranking
SELECT
    Country,
    SUM(TotalAmount) AS Total_Revenue,
    DENSE_RANK() OVER (
        ORDER BY SUM(TotalAmount) DESC
    ) AS Sales_Rank
FROM amazon_sales
GROUP BY Country
ORDER BY Sales_Rank;


-- ============================================================
-- SECTION 5: PAYMENT METHOD ANALYSIS
-- ============================================================

-- 20. Transactions and Revenue by Payment Method
SELECT
    PaymentMethod,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY PaymentMethod
ORDER BY Total_Revenue DESC;

-- 21. Most Used Payment Method
SELECT
    PaymentMethod,
    COUNT(DISTINCT OrderID) AS Total_Orders
FROM amazon_sales
GROUP BY PaymentMethod
ORDER BY Total_Orders DESC
LIMIT 1;


-- ============================================================
-- SECTION 6: PRODUCT AND BRAND ANALYSIS
-- ============================================================

-- 22. Top 10 Products by Quantity Sold
SELECT
    ProductName,
    SUM(Quantity) AS Total_Quantity
FROM amazon_sales
GROUP BY ProductName
ORDER BY Total_Quantity DESC
LIMIT 10;

-- 23. Top 10 Products by Revenue
SELECT
    ProductName,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY ProductName
ORDER BY Total_Revenue DESC
LIMIT 10;

-- 24. Revenue by Brand
SELECT
    Brand,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY Brand
ORDER BY Total_Revenue DESC;

-- 25. Highest Revenue Brand
SELECT
    Brand,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY Brand
ORDER BY Total_Revenue DESC
LIMIT 1;

-- 26. Products Generating Above-Average Revenue
-- Compares each product's total revenue with
-- the average total revenue across all products.

WITH Product_Revenue AS (
    SELECT
        ProductName,
        SUM(TotalAmount) AS Product_Revenue
    FROM amazon_sales
    GROUP BY ProductName
)
SELECT
    ProductName,
    Product_Revenue
FROM Product_Revenue
WHERE Product_Revenue > (
    SELECT AVG(Product_Revenue)
    FROM Product_Revenue
)
ORDER BY Product_Revenue DESC;


-- ============================================================
-- SECTION 7: CUSTOMER ANALYSIS
-- ============================================================

-- 27. Top 10 Customers by Total Spending
SELECT
    CustomerID,
    CustomerName,
    SUM(TotalAmount) AS Total_Spending
FROM amazon_sales
GROUP BY CustomerID, CustomerName
ORDER BY Total_Spending DESC
LIMIT 10;

-- 28. Top 10 Customers by Number of Orders
SELECT
    CustomerID,
    CustomerName,
    COUNT(DISTINCT OrderID) AS Total_Orders
FROM amazon_sales
GROUP BY CustomerID, CustomerName
ORDER BY Total_Orders DESC
LIMIT 10;

-- 29. Top 10 Customers by Average Order Value
SELECT
    CustomerID,
    CustomerName,
    AVG(TotalAmount) AS Average_Order_Value
FROM amazon_sales
GROUP BY CustomerID, CustomerName
ORDER BY Average_Order_Value DESC
LIMIT 10;

-- 30. Customer Segmentation Based on Spending Quartiles
-- Top 25%: Premium
-- Next 25%: Regular
-- Remaining 50%: Basic

WITH Customer_Spending AS (
    SELECT
        CustomerID,
        CustomerName,
        SUM(TotalAmount) AS Total_Spending
    FROM amazon_sales
    GROUP BY CustomerID, CustomerName
),
Customer_Ranking AS (
    SELECT
        CustomerID,
        CustomerName,
        Total_Spending,
        NTILE(4) OVER (
            ORDER BY Total_Spending DESC
        ) AS Spending_Quartile
    FROM Customer_Spending
)
SELECT
    CustomerID,
    CustomerName,
    Total_Spending,
    Spending_Quartile,
    CASE
        WHEN Spending_Quartile = 1 THEN 'Premium'
        WHEN Spending_Quartile = 2 THEN 'Regular'
        ELSE 'Basic'
    END AS Customer_Segment
FROM Customer_Ranking
ORDER BY Total_Spending DESC;


-- ============================================================
-- SECTION 8: DATE AND MONTHLY SALES ANALYSIS
-- ============================================================

-- 31. Daily Sales
SELECT
    DATE(OrderDate) AS Order_Date,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(TotalAmount) AS Daily_Revenue
FROM amazon_sales
GROUP BY DATE(OrderDate)
ORDER BY Order_Date;

-- 32. Monthly Revenue
SELECT
    DATE_FORMAT(OrderDate, '%Y-%m') AS Sales_Month,
    SUM(TotalAmount) AS Monthly_Revenue
FROM amazon_sales
GROUP BY DATE_FORMAT(OrderDate, '%Y-%m')
ORDER BY Sales_Month;

-- 33. Monthly Orders and Revenue
SELECT
    DATE_FORMAT(OrderDate, '%Y-%m') AS Sales_Month,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(TotalAmount) AS Monthly_Revenue
FROM amazon_sales
GROUP BY DATE_FORMAT(OrderDate, '%Y-%m')
ORDER BY Sales_Month;


-- ============================================================
-- SECTION 9: ORDER STATUS ANALYSIS
-- ============================================================

-- 34. Orders by Status
SELECT
    OrderStatus,
    COUNT(DISTINCT OrderID) AS Total_Orders
FROM amazon_sales
GROUP BY OrderStatus
ORDER BY Total_Orders DESC;

-- 35. Revenue by Order Status
SELECT
    OrderStatus,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY OrderStatus
ORDER BY Total_Revenue DESC;

-- 36. Order Status Summary
SELECT
    OrderStatus,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY OrderStatus
ORDER BY Total_Orders DESC;


-- ============================================================
-- SECTION 10: SALES CATEGORY CLASSIFICATION
-- ============================================================

-- -- 37. Classify Orders by Sales Amount
-- 37. Classify Orders by Sales Amount
SELECT
    OrderID,
    TotalAmount,
    CASE
        WHEN TotalAmount >= 1500 THEN 'High'
        WHEN TotalAmount >= 750 THEN 'Medium'
        ELSE 'Low'
    END AS Sales_Category
FROM amazon_sales
LIMIT 20;

SELECT
    CASE
        WHEN TotalAmount >= 1500 THEN 'High'
        WHEN TotalAmount >= 750 THEN 'Medium'
        ELSE 'Low'
    END AS Sales_Category,
    COUNT(*) AS Total_Orders,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue
FROM amazon_sales
GROUP BY Sales_Category
ORDER BY Total_Revenue DESC;



-- ============================================================
-- SECTION 11: SQL VIEWS
-- ============================================================

-- 38. Category Sales View
CREATE OR REPLACE VIEW category_sales_view AS
SELECT
    Category,
    SUM(TotalAmount) AS Total_Revenue,
    SUM(Quantity) AS Total_Quantity
FROM amazon_sales
GROUP BY Category;

SELECT *
FROM category_sales_view
ORDER BY Total_Revenue DESC;


-- 39. Monthly Sales View
CREATE OR REPLACE VIEW monthly_sales_view AS
SELECT
    DATE_FORMAT(OrderDate, '%Y-%m') AS Sales_Month,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(TotalAmount) AS Total_Revenue
FROM amazon_sales
GROUP BY DATE_FORMAT(OrderDate, '%Y-%m');

SELECT *
FROM monthly_sales_view
ORDER BY Sales_Month;


-- 40. Top Customers View
CREATE OR REPLACE VIEW top_customers_view AS
SELECT
    CustomerID,
    CustomerName,
    SUM(TotalAmount) AS Total_Spending
FROM amazon_sales
GROUP BY CustomerID, CustomerName;

SELECT *
FROM top_customers_view
ORDER BY Total_Spending DESC
LIMIT 10;


-- 41. Verify Created Views
SHOW FULL TABLES
WHERE Table_type = 'VIEW';


-- ============================================================
-- SECTION 12: FINAL DATA VALIDATION
-- ============================================================

-- 42. Total Records
SELECT
    COUNT(*) AS Total_Records
FROM amazon_sales;

-- 43. Unique Orders
SELECT
    COUNT(DISTINCT OrderID) AS Unique_Orders
FROM amazon_sales;

-- 44. Final Revenue and Quantity Validation
SELECT
    SUM(TotalAmount) AS Total_Revenue,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity
FROM amazon_sales;

-- 45. Check Missing Values in Important Columns
SELECT
    COUNT(*) AS Total_Records,
    SUM(OrderID IS NULL) AS Missing_OrderID,
    SUM(OrderDate IS NULL) AS Missing_OrderDate,
    SUM(CustomerID IS NULL) AS Missing_CustomerID,
    SUM(ProductID IS NULL) AS Missing_ProductID,
    SUM(TotalAmount IS NULL) AS Missing_TotalAmount
FROM amazon_sales;

-- 46. Check Duplicate Orders
SELECT
    OrderID,
    COUNT(*) AS Duplicate_Count
FROM amazon_sales
GROUP BY OrderID
HAVING COUNT(*) > 1;


-- ============================================================
-- END OF BUSINESS ANALYSIS SCRIPT
-- ============================================================
SELECT
    DATE_FORMAT(OrderDate, '%Y-%m') AS Sales_Month,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    ROUND(SUM(TotalAmount), 2) AS Monthly_Revenue
FROM amazon_sales
GROUP BY DATE_FORMAT(OrderDate, '%Y-%m')
ORDER BY Sales_Month;

SELECT
    CASE
        WHEN TotalAmount >= 10000 THEN 'High'
        WHEN TotalAmount >= 5000 THEN 'Medium'
        ELSE 'Low'
    END AS Sales_Category,
    COUNT(*) AS Total_Orders,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue
FROM amazon_sales
GROUP BY Sales_Category
ORDER BY Total_Revenue DESC;

SELECT
    MIN(TotalAmount) AS Minimum_Order_Value,
    MAX(TotalAmount) AS Maximum_Order_Value,
    ROUND(AVG(TotalAmount), 2) AS Average_Order_Value
FROM amazon_sales;

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT OrderID) AS Unique_OrderIDs,
    COUNT(*) - COUNT(DISTINCT OrderID) AS Duplicate_OrderIDs
FROM amazon_sales;