/*
PROJECT: Retail Business Performance & Customer Intelligence
TOOL: MySQL
OBJECTIVE:
To analyse historical retail transactions,
identify sales trends, customer behaviour,
product performance and geographic contribution.
*/

-- Turning on the global variables for Data importation 
SHOW GLOBAL VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

-- =========================================
-- SECTION 01: DATABASE SETUP
-- =========================================
USE hearth_home;

CREATE TABLE online_retail_2009_2010 (
    Invoice VARCHAR(20),
    StockCode VARCHAR(50),
    Description TEXT,
    Quantity VARCHAR(20),
    InvoiceDate VARCHAR(30),
    Price VARCHAR(30),
    `Customer ID` VARCHAR(20),
    Country VARCHAR(100)
);

CREATE TABLE online_retail_2010_2011 (
    Invoice VARCHAR(20),
    StockCode VARCHAR(50),
    Description TEXT,
    Quantity VARCHAR(20),
    InvoiceDate VARCHAR(30),
    Price VARCHAR(30),
    `Customer ID` VARCHAR(20),
    Country VARCHAR(100)
);

LOAD DATA LOCAL INFILE "C:/Users/user/Downloads/2026 Portfolio Project/Online Retail 2009-2010 (import).csv"
INTO TABLE online_retail_2009_2010
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE "C:/Users/user/Downloads/2026 Portfolio Project/Online Retail 2010-2011 (import).csv"
INTO TABLE online_retail_2010_2011
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

select * from online_retail_2009_2010;
select * from online_retail_2010_2011;


-- =========================================
-- SECTION 02: DATA UNDERSTANDING
-- =========================================
-- Check the number of records in the first dataset
SELECT COUNT(*) AS Total_Records_2009_2010
FROM online_retail_2009_2010;

-- Check the number of records in the second dataset
SELECT COUNT(*) AS Total_Records_2010_2011
FROM online_retail_2010_2011;

-- Check the first 10 records
SELECT *
FROM online_retail_2009_2010
LIMIT 10;

DESCRIBE online_retail_2009_2010;
DESCRIBE online_retail_2010_2011;

-- =========================================
-- SECTION 03: DATA QUALITY ASSESSMENT
-- =========================================
SELECT
    COUNT(*) AS Total_Rows,
    SUM(Invoice IS NULL OR Invoice = '') AS Missing_Invoice,
    SUM(StockCode IS NULL OR StockCode = '') AS Missing_StockCode,
    SUM(Description IS NULL OR Description = '') AS Missing_Description,
    SUM(Quantity IS NULL OR Quantity = '') AS Missing_Quantity,
    SUM(InvoiceDate IS NULL OR InvoiceDate = '') AS Missing_InvoiceDate,
    SUM(Price IS NULL OR Price = '') AS Missing_Price,
    SUM(`Customer ID` IS NULL OR `Customer ID` = '') AS Missing_Customer_ID,
    SUM(Country IS NULL OR Country = '') AS Missing_Country
FROM online_retail_2009_2010;

SELECT
    COUNT(*) AS Total_Rows,
    SUM(Invoice IS NULL OR Invoice = '') AS Missing_Invoice,
    SUM(StockCode IS NULL OR StockCode = '') AS Missing_StockCode,
    SUM(Description IS NULL OR Description = '') AS Missing_Description,
    SUM(Quantity IS NULL OR Quantity = '') AS Missing_Quantity,
    SUM(InvoiceDate IS NULL OR InvoiceDate = '') AS Missing_InvoiceDate,
    SUM(Price IS NULL OR Price = '') AS Missing_Price,
    SUM(`Customer ID` IS NULL OR `Customer ID` = '') AS Missing_Customer_ID,
    SUM(Country IS NULL OR Country = '') AS Missing_Country
FROM online_retail_2010_2011;

-- CHECKING FOR DUPLICATES

-- =============
-- 2009 TO 2010
-- =============
SELECT
    COUNT(*) AS Duplicate_Groups,
    SUM(Duplicate_Count - 1) AS Extra_Duplicate_Rows
FROM (
    SELECT
        Invoice,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        Price,
        `Customer ID`,
        Country,
        COUNT(*) AS Duplicate_Count
    FROM online_retail_2009_2010
    GROUP BY
        Invoice,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        Price,
        `Customer ID`,
        Country
    HAVING COUNT(*) > 1
) AS Duplicates;

-- =============
-- 2010 TO 2011
-- =============
SELECT
    COUNT(*) AS Duplicate_Groups,
    SUM(Duplicate_Count - 1) AS Extra_Duplicate_Rows
FROM (
    SELECT
        Invoice,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        Price,
        `Customer ID`,
        Country,
        COUNT(*) AS Duplicate_Count
    FROM online_retail_2010_2011
    GROUP BY
        Invoice,
        StockCode,
        Description,
        Quantity,
        InvoiceDate,
        Price,
        `Customer ID`,
        Country
    HAVING COUNT(*) > 1
) AS Duplicates;

-- =============
-- 2009 TO 2010
-- Inspecting the quantity
-- =============
SELECT
    COUNT(*) AS Total_Rows,
    SUM(Invoice LIKE 'C%') AS Cancellation_Rows,
    SUM(CAST(Quantity AS SIGNED) < 0) AS Negative_Quantity_Rows,
    SUM(CAST(Quantity AS SIGNED) = 0) AS Zero_Quantity_Rows,
    SUM(CAST(Quantity AS SIGNED) > 0) AS Positive_Quantity_Rows
FROM online_retail_2009_2010;

-- =============
-- 2010 TO 2011
-- =============
SELECT
    COUNT(*) AS Total_Rows,
    SUM(Invoice LIKE 'C%') AS Cancellation_Rows,
    SUM(CAST(Quantity AS SIGNED) < 0) AS Negative_Quantity_Rows,
    SUM(CAST(Quantity AS SIGNED) = 0) AS Zero_Quantity_Rows,
    SUM(CAST(Quantity AS SIGNED) > 0) AS Positive_Quantity_Rows
FROM online_retail_2010_2011;

-- =============
-- 2009 TO 2010
-- Inspecting the prices
-- =============
SELECT
    COUNT(*) AS Total_Rows,
    SUM(CAST(Price AS DECIMAL(10,2)) < 0)
        AS Negative_Price_Rows,
    SUM(CAST(Price AS DECIMAL(10,2)) = 0)
        AS Zero_Price_Rows,
    SUM(CAST(Price AS DECIMAL(10,2)) > 0)
        AS Positive_Price_Rows
FROM online_retail_2009_2010;

-- Negative Prices 
SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    `Customer ID`,
    Country
FROM online_retail_2009_2010
WHERE CAST(Price AS DECIMAL(10,2)) < 0;

-- Zero price records
SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    `Customer ID`,
    Country
FROM online_retail_2009_2010
WHERE CAST(Price AS DECIMAL(10,2)) = 0
LIMIT 20;

-- =============
-- 2010 TO 2011
-- =============
SELECT
    COUNT(*) AS Total_Rows,
    SUM(CAST(Price AS DECIMAL(10,2)) < 0)
        AS Negative_Price_Rows,
    SUM(CAST(Price AS DECIMAL(10,2)) = 0)
        AS Zero_Price_Rows,
    SUM(CAST(Price AS DECIMAL(10,2)) > 0)
        AS Positive_Price_Rows
FROM online_retail_2010_2011;

-- Negative Prices 
SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    `Customer ID`,
    Country
FROM online_retail_2010_2011
WHERE CAST(Price AS DECIMAL(10,2)) < 0;

-- Zero price records
SELECT
    Invoice,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Price,
    `Customer ID`,
    Country
FROM online_retail_2010_2011
WHERE CAST(Price AS DECIMAL(10,2)) = 0
LIMIT 20;


SELECT
    COUNT(*) AS Zero_Price_Rows,
    SUM(
        `Customer ID` IS NULL
        OR `Customer ID` = ''
    ) AS Missing_Customer_ID,
    SUM(
        Description IS NULL
        OR Description = ''
    ) AS Missing_Description,
    SUM(
        Invoice LIKE 'C%'
    ) AS Cancellation_Rows
FROM online_retail_2009_2010
WHERE CAST(Price AS DECIMAL(10,2)) = 0;

SELECT
    COUNT(*) AS Zero_Price_Rows,
    SUM(
        `Customer ID` IS NULL
        OR `Customer ID` = ''
    ) AS Missing_Customer_ID,
    SUM(
        Description IS NULL
        OR Description = ''
    ) AS Missing_Description,
    SUM(
        Invoice LIKE 'C%'
    ) AS Cancellation_Rows
FROM online_retail_2010_2011
WHERE CAST(Price AS DECIMAL(10,2)) = 0;

-- =============
-- DATE VALIDATION 
-- =============
-- 2009/10
SELECT
    InvoiceDate,
    STR_TO_DATE(InvoiceDate, '%d/%m/%Y %H:%i') AS Converted_Date
FROM online_retail_2009_2010
LIMIT 20;

-- Checking Date Range
SELECT
    MIN(STR_TO_DATE(InvoiceDate, '%d/%m/%Y %H:%i'))
        AS Earliest_Transaction,
    MAX(STR_TO_DATE(InvoiceDate, '%d/%m/%Y %H:%i'))
        AS Latest_Transaction
FROM online_retail_2009_2010;

-- Checking for dates that couldn't be converted
SELECT
    COUNT(*) AS Invalid_Date_Rows
FROM online_retail_2009_2010
WHERE InvoiceDate IS NOT NULL
  AND InvoiceDate != ''
  AND STR_TO_DATE(InvoiceDate, '%d/%m/%Y %H:%i') IS NULL;

-- 2010/2011
SELECT
    InvoiceDate,
    STR_TO_DATE(InvoiceDate, '%d/%m/%Y %H:%i') AS Converted_Date
FROM online_retail_2009_2010
LIMIT 20;

-- Checking Date Range
SELECT
    MIN(STR_TO_DATE(InvoiceDate, '%d/%m/%Y %H:%i'))
        AS Earliest_Transaction,
    MAX(STR_TO_DATE(InvoiceDate, '%d/%m/%Y %H:%i'))
        AS Latest_Transaction
FROM online_retail_2010_2011;

-- Checking for dates that couldn't be converted
SELECT
    COUNT(*) AS Invalid_Date_Rows
FROM online_retail_2010_2011
WHERE InvoiceDate IS NOT NULL
  AND InvoiceDate != ''
  AND STR_TO_DATE(InvoiceDate, '%d/%m/%Y %H:%i') IS NULL;
--
SELECT
    InvoiceDate,
    STR_TO_DATE(InvoiceDate, '%d/%m/%Y %H:%i') AS Converted_Date
FROM online_retail_2010_2011
WHERE STR_TO_DATE(InvoiceDate, '%d/%m/%Y %H:%i') IS NULL
LIMIT 20;


-- =============================================
-- SECTION 04: DATA CLEANING AND TRANSFORMATION
-- =============================================
CREATE TABLE online_retail_combined AS

SELECT *
FROM online_retail_2009_2010

UNION ALL

SELECT *
FROM online_retail_2010_2011;

-- Verify 
SELECT
    COUNT(*) AS Total_Combined_Rows
FROM online_retail_combined;

-- Check the table structure 
DESCRIBE online_retail_combined;

-- Checking Conversion Readiness
SELECT
    COUNT(*) AS Total_Rows,
    SUM(
        Quantity IS NOT NULL
        AND Quantity != ''
        AND Quantity REGEXP '^-?[0-9]+$'
    ) AS Valid_Quantity_Values,
    SUM(
        Price IS NOT NULL
        AND Price != ''
        AND Price REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
    ) AS Valid_Price_Values,
    SUM(
        `Customer ID` IS NOT NULL
        AND `Customer ID` != ''
        AND `Customer ID` REGEXP '^[0-9]+$'
    ) AS Valid_Customer_IDs
FROM online_retail_combined;

-- CREATING A CLEAN TABLE
CREATE TABLE online_retail_clean AS
SELECT
    TRIM(Invoice) AS Invoice,
    TRIM(StockCode) AS StockCode,
    NULLIF(TRIM(Description), '') AS Description,
    CAST(Quantity AS SIGNED) AS Quantity,
    STR_TO_DATE(
        InvoiceDate,
        '%d/%m/%Y %H:%i'
    ) AS InvoiceDate,
    CAST(Price AS DECIMAL(10,2)) AS Price,
    CAST(
        NULLIF(TRIM(`Customer ID`), '')
        AS UNSIGNED
    ) AS `Customer ID`,
    TRIM(Country) AS Country
FROM online_retail_combined;

-- Verify 
SELECT COUNT(*) AS Clean_Table_Rows
FROM online_retail_clean;

-- Inspect the structure 
DESCRIBE online_retail_clean;
SELECT COUNT(*) AS Total_Rows
FROM online_retail_clean;

-- Validate actual values
SELECT
    COUNT(*) AS Total_Rows,
    SUM(Quantity IS NULL) AS Missing_Quantity,
    SUM(Price IS NULL) AS Missing_Price,
    SUM(InvoiceDate IS NULL) AS Missing_InvoiceDate,
    SUM(`Customer ID` IS NULL) AS Missing_Customer_ID,
    SUM(Description IS NULL) AS Missing_Description
FROM online_retail_clean;

-- Checking Financial records
-- =======
-- A
-- =======
SELECT
    COUNT(*) AS Total_Rows,
    SUM(Quantity * Price) AS Total_Line_Value,
    SUM(
        CASE
		WHEN Quantity < 0 THEN 1
		ELSE 0
        END
    ) AS Negative_Quantity_Rows,
    SUM(
        CASE
            WHEN Price < 0 THEN 1
            ELSE 0
        END
) AS Negative_Price_Rows
FROM online_retail_clean;

-- =======
-- B
-- =======
SELECT
    SUM(
        CASE
            WHEN Quantity > 0 AND Price > 0
            THEN Quantity * Price
            ELSE 0
        END
    ) AS Positive_Sales_Value,
    SUM(
        CASE
            WHEN Quantity < 0 AND Price > 0
            THEN Quantity * Price
            ELSE 0
        END
    ) AS Negative_Quantity_Value,
    
    SUM(
        CASE
            WHEN Price < 0
            THEN Quantity * Price
            ELSE 0
        END
        ) AS Negative_Price_Value
        FROM online_retail_clean;
        
        
        









        
        