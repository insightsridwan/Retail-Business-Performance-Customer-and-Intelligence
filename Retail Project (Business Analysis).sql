-- =================================
-- SECTION 5: SQL Business Analysis
-- =================================

-- Analysis 01; Monthly Sales Performance
SELECT
    DATE_FORMAT(InvoiceDate, '%Y-%m') AS Sales_Month,
    SUM(
        CASE
            WHEN Quantity > 0 AND Price > 0
            THEN Quantity * Price
            ELSE 0
        END
    ) AS Positive_Sales,
    SUM(
        CASE
            WHEN Quantity < 0 AND Price > 0
            THEN Quantity * Price
            ELSE 0
        END
    ) AS Negative_Quantity_Adjustments,
    
    SUM(
        CASE
            WHEN Price < 0
            THEN Quantity * Price
            ELSE 0
        END
    ) AS Bad_Debt_Adjustments,
    
    SUM(Quantity * Price) AS Net_Line_Value
FROM online_retail_clean
GROUP BY DATE_FORMAT(InvoiceDate, '%Y-%m')
ORDER BY Sales_Month;

-- Analysis 1B; Quartely Sales Performance
SELECT
    YEAR(InvoiceDate) AS Sales_Year,
    QUARTER(InvoiceDate) AS Sales_Quarter,
    ROUND(
        SUM(
            CASE
                WHEN Quantity > 0 AND Price > 0
                THEN Quantity * Price
                ELSE 0
            END
        ), 2
    ) AS Positive_Sales_Value

FROM online_retail_clean
GROUP BY
    YEAR(InvoiceDate),
    QUARTER(InvoiceDate)
ORDER BY
    Sales_Year,
    Sales_Quarter;
    
-- Analysis 1C; Yearly Sales Performance
SELECT
    YEAR(InvoiceDate) AS Sales_Year,
    ROUND(
        SUM(
            CASE
                WHEN Quantity > 0 AND Price > 0
                THEN Quantity * Price
                ELSE 0
            END
        ), 2
    ) AS Positive_Sales_Value
FROM online_retail_clean
GROUP BY YEAR(InvoiceDate)
ORDER BY Sales_Year;

-- Analysis 2; Product Performance
SELECT
    StockCode,
    Description,
    SUM(Quantity) AS Total_Units_Sold,
    ROUND(SUM(Quantity * Price), 2) AS Total_Sales_Value,
    COUNT(DISTINCT DATE_FORMAT(InvoiceDate, '%Y-%m')) AS Active_Months
FROM online_retail_clean
WHERE Quantity > 0
  AND Price > 0
  AND StockCode IS NOT NULL
GROUP BY StockCode, Description
ORDER BY Active_Months ASC, Total_Units_Sold ASC
LIMIT 10;

-- Analysis 02A; Top Products by Revenue
SELECT
    StockCode,
    Description,
    SUM(Quantity) AS Total_Units_Sold,
    ROUND(
        SUM(Quantity * Price), 2
    ) AS Net_Product_Value
FROM online_retail_clean
WHERE
    Quantity > 0
    AND Price > 0
    AND Description IS NOT NULL
GROUP BY
    StockCode,
    Description
ORDER BY Net_Product_Value DESC
LIMIT 10;

-- Analysis 02B; Top Products by Qty Sold
SELECT
    StockCode,
    Description,
    SUM(Quantity) AS Total_Units_Sold,
    ROUND(
        SUM(Quantity * Price), 2
    ) AS Net_Product_Value
FROM online_retail_clean
WHERE
    Quantity > 0
    AND Price > 0
    AND Description IS NOT NULL
GROUP BY
    StockCode,
    Description
ORDER BY Total_Units_Sold DESC
LIMIT 10;

-- Analysis 02C; Top Products by % positive sales
WITH Product_Revenue AS (
    SELECT
        StockCode,
        Description,
        SUM(Quantity * Price) AS Product_Value

    FROM online_retail_clean

    WHERE
        Quantity > 0
        AND Price > 0
        AND Description IS NOT NULL

    GROUP BY StockCode, Description
),
Ranked_Products AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            ORDER BY Product_Value DESC
        ) AS Revenue_Rank

    FROM Product_Revenue
)
SELECT
    COUNT(*) AS Total_Products,
    SUM(
        CASE
            WHEN Revenue_Rank <= 10
            THEN Product_Value
            ELSE 0
        END
    ) AS Top_10_Product_Value,
    SUM(Product_Value) AS Total_Product_Value,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN Revenue_Rank <= 10
                THEN Product_Value
                ELSE 0
            END
        ) / SUM(Product_Value),
        2
    ) AS Top_10_Revenue_Contribution_Percent

FROM Ranked_Products;

-- Analysis 3; Customer Behaviour
SELECT
    COUNT(*) AS Identifiable_Customers,
    SUM(
        CASE
            WHEN Invoice_Count > 1 THEN 1
            ELSE 0
        END
    ) AS Repeat_Customers,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN Invoice_Count > 1 THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS Repeat_Customer_Rate
FROM (
    SELECT
        `Customer ID`,
        COUNT(DISTINCT Invoice) AS Invoice_Count
    FROM online_retail_clean
    WHERE
        `Customer ID` IS NOT NULL
        AND Invoice NOT LIKE 'C%'
        AND Quantity > 0
        AND Price > 0
    GROUP BY `Customer ID`
) AS Customer_Activity;

-- Analysis 3B; Top ten customers by sales value
WITH Customer_Sales AS (
    SELECT
        `Customer ID`,
        COUNT(DISTINCT Invoice) AS Total_Invoices,
        SUM(Quantity * Price) AS Customer_Sales
    FROM online_retail_clean
    WHERE
        `Customer ID` IS NOT NULL
        AND Invoice NOT LIKE 'C%'
        AND Quantity > 0
        AND Price > 0
    GROUP BY `Customer ID`
),

Total_Sales AS (
    SELECT
        SUM(Customer_Sales) AS Total_Customer_Sales
    FROM Customer_Sales
)
SELECT
    cs.`Customer ID`,
    cs.Total_Invoices,
    ROUND(cs.Customer_Sales, 2) AS Customer_Sales,
    ROUND(
        100 * cs.Customer_Sales / ts.Total_Customer_Sales,
        2
    ) AS Sales_Contribution_Percent
FROM Customer_Sales cs
CROSS JOIN Total_Sales ts
ORDER BY cs.Customer_Sales DESC
LIMIT 10;

-- Analysis 04; Geographic Performance
SELECT
    Country,
    COUNT(DISTINCT Invoice) AS Total_Invoices,
    ROUND(
        SUM(Quantity * Price), 2
    ) AS Sales_Value,
    COUNT(DISTINCT `Customer ID`) AS Identifiable_Customers
FROM online_retail_clean
WHERE
    Invoice NOT LIKE 'C%'
    AND Quantity > 0
    AND Price > 0
GROUP BY Country
ORDER BY Sales_Value DESC;

-- Analysis 5; Order Patterns
WITH Invoice_Summary AS (
    SELECT
        Invoice,
        SUM(Quantity * Price) AS Invoice_Value,
        COUNT(*) AS Line_Items,
        SUM(Quantity) AS Total_Units
    FROM online_retail_clean
    WHERE
        Invoice IS NOT NULL
        AND Invoice NOT LIKE 'C%'
        AND Quantity > 0
        AND Price > 0
    GROUP BY Invoice
)
SELECT
    COUNT(*) AS Total_Invoices,
    ROUND(AVG(Invoice_Value), 2) AS Average_Invoice_Value,
    ROUND(AVG(Line_Items), 2) AS Average_Line_Items_Per_Invoice,
    ROUND(AVG(Total_Units), 2) AS Average_Units_Per_Invoice
FROM Invoice_Summary;






