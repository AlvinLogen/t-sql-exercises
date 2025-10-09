/*
SARGable = Search ARGument able
It means a query condition can be used efficiently by the SQL Server query optimizer to:

- Use indexes effectively
- Limit the number of rows examined
- Create efficient execution plans
*/

-- SARGable vs Non-SARGable Query Performance Analysis
-- Turn on execution plan and IO statistics
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

DECLARE @StartTime DATETIME2, @EndTime DATETIME2;

-- Non SARGable example (avoid these patterns)
SET @StartTime = SYSDATETIME();
SELECT CustomerID, CustomerName, CreatedDate
FROM Customers
WHERE YEAR(CreatedDate) = 2024; --Function on column = non-SARGable
SET @EndTime = SYSDATETIME();
PRINT 'Non-SARGable (YEAR function): ' + CAST(DATEDIFF(MILLISECOND, @StartTime, @EndTime) AS VARCHAR(10)) + ' ms';

SET @StartTime = SYSDATETIME();
SELECT CustomerID, CustomerName, Email
FROM Customers
WHERE UPPER(CustomerName) LIKE 'JOHN%'; --Function on column = non-SARGable
SET @EndTime = SYSDATETIME();
PRINT 'Non-SARGable (UPPER function): ' + CAST(DATEDIFF(MILLISECOND, @StartTime, @EndTime) AS VARCHAR(10)) + ' ms';

-- SARGable alternatives (use these instead)
SET @StartTime = SYSDATETIME();
SELECT CustomerID, CustomerName, CreatedDate
FROM Customers
WHERE CreatedDate >= '2024-01-01'
  AND CreatedDate < '2025-01-01'; -- Range comparison = SARGable
  SET @EndTime = SYSDATETIME();
PRINT 'Non-SARGable (YEAR function): ' + CAST(DATEDIFF(MILLISECOND, @StartTime, @EndTime) AS VARCHAR(10)) + ' ms';

SET @StartTime = SYSDATETIME();
SELECT CustomerID, CustomerName, Email
FROM Customers
WHERE CustomerName LIKE 'John%'; --Direct comparison = SARGable
SET @EndTime = SYSDATETIME();
PRINT 'Non-SARGable (LIKE function): ' + CAST(DATEDIFF(MILLISECOND, @StartTime, @EndTime) AS VARCHAR(10)) + ' ms';

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO