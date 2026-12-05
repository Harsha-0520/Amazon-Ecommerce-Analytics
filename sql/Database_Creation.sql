
-- =====================================================
-- AMAZON E-COMMERCE ANALYTICS
-- FILE: Database_Creation.sql
-- PURPOSE: Database and Table Creation
-- =====================================================

-- 1. Create Database
CREATE DATABASE IF NOT EXISTS amazon_ecommerce;

-- 2. Select Database
USE amazon_ecommerce;

-- 3. Create Main Sales Table
CREATE TABLE IF NOT EXISTS amazon_sales (
    OrderID VARCHAR(50),
    OrderDate DATETIME,
    OrderStatus VARCHAR(50),
    SellerID VARCHAR(50),
    CustomerID VARCHAR(50),
    CustomerName VARCHAR(100),
    City VARCHAR(100),
    State VARCHAR(100),
    Country VARCHAR(100),
    ProductID VARCHAR(50),
    ProductName VARCHAR(255),
    Category VARCHAR(100),
    Brand VARCHAR(100),
    Quantity INT,
    UnitPrice DECIMAL(12,2),
    Discount DECIMAL(10,2),
    Tax DECIMAL(12,2),
    ShippingCost DECIMAL(12,2),
    TotalAmount DECIMAL(14,2),
    PaymentMethod VARCHAR(50)
);

-- 4. Verify Database
SHOW DATABASES;

-- 5. Verify Tables
SHOW TABLES;

-- 6. Inspect Table Structure
DESCRIBE amazon_sales;
