--Impact Analysis
--Test Query Performance BEFORE Index Creation
DROP INDEX IF EXISTS IX_Customers_Country_CreatedDate ON Customers;
DROP INDEX IF EXISTS IX_Orders_CustomerID ON Orders;

DECLARE @StartTime DATETIME2 = SYSDATETIME();

SELECT c.CustomerID, c.City, c.Country, COUNT(o.OrderID) as OrderCount
FROM Customers c  
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
WHERE c.Country = 'USA'
  AND c.CreatedDate >= DATEADD(YEAR, -1, SYSDATETIME())
GROUP BY c.CustomerID, c.City, c.Country
ORDER BY OrderCount DESC;

DECLARE @EndTime DATETIME2 = SYSDATETIME();
PRINT 'Execution time WITHOUT index: ' + CAST(DATEDIFF(MILLISECOND, @StartTime, @EndTime) AS VARCHAR(10)) + ' ms';


CREATE INDEX IX_Customers_Country_CreatedDate ON Customers (Country, CreatedDate) INCLUDE (CustomerName, City);
CREATE INDEX IX_Orders_CustomerID ON Orders (CustomerID);

-- Test the SAME query after index creation
SET @StartTime = SYSDATETIME();

SELECT c.CustomerID, c.City, c.Country, COUNT(o.OrderID) as OrderCount
FROM Customers c  
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
WHERE c.Country = 'USA'
  AND c.CreatedDate >= DATEADD(YEAR, -1, SYSDATETIME())
GROUP BY c.CustomerID, c.City, c.Country
ORDER BY OrderCount DESC;

SET @EndTime = SYSDATETIME();
PRINT 'Execution time WITH index: ' + CAST(DATEDIFF(MILLISECOND, @StartTime, @EndTime) AS VARCHAR(10)) + ' ms';