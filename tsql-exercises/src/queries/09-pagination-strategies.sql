-- Pagination Strategy Performance Comparison
--OFFSET/FETCH vs ROW_NUMBER Performance


-- Method 1: OFFSET/FETCH (SQL Server 2012+)
DECLARE @PageSize INT = 20;
DECLARE @PageNumber INT = 5;
DECLARE @StartTime DATETIME2 = SYSDATETIME();

SELECT
    c.CustomerID,
    c.CustomerName,
    c.City,
    c.Country,
    c.CreatedDate
FROM Customers c 
ORDER BY c.CreatedDate DESC, c.CustomerID
OFFSET (@PageNumber -1) * @PageSize ROWS
FETCH NEXT @PageSize ROWS ONLY;

DECLARE @EndTime DATETIME = SYSDATETIME();
PRINT 'OFFSET/FETCH execution time: ' + CAST(DATEDIFF(MILLISECOND, @StartTime, @EndTime) AS VARCHAR(10)) + ' ms';
GO

-- Method 2: ROW_NUMBER() with CTE
SET @StartTime = SYSDATETIME();

WITH PaginatedCustomers AS (
    SELECT
        c.CustomerID,
        c.CustomerName,
        c.City,
        c.Country,
        c.CreatedDate,
        ROW_NUMBER() OVER (ORDER BY c.CreatedDate DESC, c.CustomerID) AS RowNum
    FROM Customers c 
)
SELECT
    CustomerID,
    CustomerName,
    City,
    Country,
    CreatedDate
FROM PaginatedCustomers
WHERE RowNum BETWEEN ((@PageNumber -1) * @PageSize + 1) AND (@PageNumber * @PageSize);

SET @EndTime = SYSDATETIME();
PRINT 'OFFSET/FETCH execution time: ' + CAST(DATEDIFF(MILLISECOND, @StartTime, @EndTime) AS VARCHAR(10)) + ' ms';
GO

-- Method 3: Cursor-based pagination (for very large datasets)
-- This is more complex but can be more efficient for specific scenarios
SET @StartTime = SYSDATETIME();

-- Using a "cursor" approach with last seen values
DECLARE @LastSeenDate DATETIME2;
DECLARE @LastSeenID INT;

-- Simulate getting the last values from previous page
SELECT TOP 1
    @LastSeenDate = CreatedDate,
    @LastSeenID = CustomerID
FROM Customers
ORDER BY CreateDate DESC, CustomerID
OFFSET ((@PageNumber -1) * @PageSize -1) ROWS
FETCH NEXT 1 ROWS ONLY;

-- Get next page using cursor values
SELECT TOP (@PageSize)
    CustomerID, 
    CustomerName,
    City, 
    Country, 
    CreatedDate
FROM Customers
WHERE CreatedDate <= @LastSeenDate
   AND (CreatedDate < @LastSeenDate OR CustomerID < @LastSeenID)
ORDER BY CreatedDate DESC, CustomerID DESC;

SET @EndTime = SYSDATETIME();
PRINT 'OFFSET/FETCH execution time: ' + CAST(DATEDIFF(MILLISECOND, @StartTime, @EndTime) AS VARCHAR(10)) + ' ms';
GO