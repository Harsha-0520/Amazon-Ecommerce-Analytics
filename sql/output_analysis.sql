SELECT
    OrderStatus,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue
FROM amazon_sales
GROUP BY OrderStatus
ORDER BY Total_Orders DESC;

SELECT
    PaymentMethod,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue
FROM amazon_sales
GROUP BY PaymentMethod
ORDER BY Total_Revenue DESC;

SELECT
    Country,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue
FROM amazon_sales
GROUP BY Country
ORDER BY Total_Revenue DESC;

SELECT
    Brand,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue
FROM amazon_sales
GROUP BY Brand
ORDER BY Total_Revenue DESC;

SELECT
    ProductName,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(TotalAmount), 2) AS Total_Revenue
FROM amazon_sales
GROUP BY ProductName
ORDER BY Total_Revenue DESC
LIMIT 10;

SELECT
    CustomerID,
    CustomerName,
    ROUND(SUM(TotalAmount), 2) AS Total_Spending
FROM amazon_sales
GROUP BY CustomerID, CustomerName
ORDER BY Total_Spending DESC
LIMIT 10;

SELECT
    DATE_FORMAT(OrderDate, '%Y-%m') AS Sales_Month,
    COUNT(DISTINCT OrderID) AS Total_Orders,
    ROUND(SUM(TotalAmount), 2) AS Monthly_Revenue
FROM amazon_sales
GROUP BY DATE_FORMAT(OrderDate, '%Y-%m')
ORDER BY Sales_Month;