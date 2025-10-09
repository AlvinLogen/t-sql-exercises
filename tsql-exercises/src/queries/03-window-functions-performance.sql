-- Window Functions Performance Analysis
-- Compare ROW_NUMBER vs RANK vs DENSE RANK

--ROW_NUMBER - assigns unique sequential numbers
SELECT
    CustomerID, 
    CustomerName, 
    Country, 
    ROW_NUMBER() OVER (PARTITION BY Country ORDER BY CustomerName) as RowNum -- Create a Row Number within each pile (country) and sort alphabetically by customer name (no ties allowed)
FROM Customers
ORDER BY Country, RowNum; 

--RANK - allows  ties, skips next rank
SELECT
    o.OrderID, 
    o.CustomerID, 
    o.TotalAmount, 
    RANK() OVER (PARTITION BY o.CustomerID ORDER BY o.TotalAmount DESC) as AmountRank --Create a separate ranking for each customer and Rank by order amount, highest first (allows ties - same spot)
FROM Orders o 
ORDER BY o.CustomerID, AmountRank

--DENSE_RANK allows ties, doesn't skip ranks
SELECT
    o.OrderID, 
    o.CustomerID, 
    o.TotalAmount, 
    DENSE_RANK() OVER (PARTITION BY o.CustomerID ORDER BY o.TotalAmount DESC) as DenseRank --Create a separate ranking for each customer and Rank by order amount, highest first (allows ties - same spot)
FROM Orders o 
ORDER BY o.CustomerID, DenseRank

--Performance comparison with large datasets
--Use this pattern for timing different windows functions
DECLARE @StartTime DATETIME2, @EndTime DATETIME2;

SET @StartTime = SYSDATETIME();

--QUERY

SET @EndTime = SYSDATETIME();
PRINT 'Window function execution time: ' + CAST(DATEDIFF(MILLISECOND, @StartTime, @EndTime) AS VARCHAR(10)) + ' ms';

