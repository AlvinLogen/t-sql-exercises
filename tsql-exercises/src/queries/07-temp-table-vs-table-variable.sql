--Temporary Storage Performance Comparison
--Test Performance Differences between temp tables and table variables

--Table Variable approach
DECLARE @StartTime DATETIME2 = SYSDATETIME();

DECLARE @CustomerSummary TABLE (
    CustomerID INT, 
    TotalOrders INT, 
    TotalAmount DECIMAL(15,2),
    AvgAmount DECIMAL(10,2)
);

INSERT INTO @CustomerSummary (CustomerID, TotalOrders, TotalAmount, AvgAmount)
SELECT 
    CustomerID, 
    COUNT(*) AS TotalOrders, 
    SUM(TotalAmount) AS TotalAmount,
    AVG(TotalAmount) AS AvgAmount
FROM Orders
GROUP BY CustomerID;

--Use the Table Variables
SELECT c.CustomerName, cs.*
FROM @CustomerSummary cs
INNER JOIN Customers c 
    ON cs.CustomerID = c.CustomerID
WHERE cs.TotalAmount > 1000
ORDER BY cs.TotalAmount DESC; 

DECLARE @EndTime DATETIME2 = SYSDATETIME();
PRINT 'Table Variables execution time: ' + CAST(DATEDIFF(MILLISECOND, @StartTime, @EndTime) AS VARCHAR(10)) + ' ms';
GO

--Temporary Table Approach 
SET @StartTime = SYSDATETIME();

CREATE TABLE #CustomerSummary (
    CustomerID INT, 
    TotalOrders INT, 
    TotalAmount DECIMAL(15,2),
    AvgAmount DECIMAL(10,2)
);

--Create an index on temp table for better performance
CREATE INDEX IX_TempCustomer_TotalAmount ON #CustomerSummary (TotalAmount DESC);

INSERT INTO #CustomerSummary (CustomerID, TotalOrders, TotalAmount, AvgAmount)
SELECT
    CustomerID, 
    COUNT(*) AS TotalOrders, 
    SUM(TotalAmount) AS TotalAmount,
    AVG(TotalAmount) AS AvgAmount
FROM Orders
GROUP BY CustomerID;

--Use the temp table
SELECT c.CustomerName, cs.*
FROM @CustomerSummary cs
INNER JOIN Customers c 
    ON cs.CustomerID = c.CustomerID
WHERE cs.TotalAmount > 1000
ORDER BY cs.TotalAmount DESC; 

SET @EndTime = SYSDATETIME();
PRINT 'Table Variables execution time: ' + CAST(DATEDIFF(MILLISECOND, @StartTime, @EndTime) AS VARCHAR(10)) + ' ms';
GO

DROP TABLE #CustomerSummary;
GO