--JOIN Algorithm Performance Analysis
--Force different join algorithms to compare performance

--Enable actual execution plans to see join algorithms
SET STATISTICS IO ON;
SET SHOWPLAN_ALL OFF;
GO

--Nested Loop Join (good for small datasets with indexes)
SELECT c.CustomerName, o.OrderDate, o.TotalAmount 
FROM Customers c 
INNER JOIN Orders o 
    ON c.CustomerID = o.CustomerID
WHERE c.Country = 'USA'
OPTION (LOOP JOIN);

--Hash Join (good for large datasets, one small and one large)
SELECT c.CustomerName, o.OrderDate, o.TotalAmount 
FROM Customers c 
INNER JOIN Orders o 
    ON c.CustomerID = o.CustomerID
WHERE c.Country = 'USA'
OPTION (HASH JOIN);

--Merge Join (good when both inputs are sorted)
SELECT c.CustomerName, o.OrderDate, o.TotalAmount 
FROM Customers c 
INNER JOIN Orders o 
    ON c.CustomerID = o.CustomerID
WHERE c.Country = 'USA'
OPTION (MERGE JOIN);

-- Let SQL Server Choose the best algorithm (recommended)
SELECT c.CustomerName, o.OrderDate, o.TotalAmount 
FROM Customers c 
INNER JOIN Orders o 
    ON c.CustomerID = o.CustomerID
WHERE c.Country = 'USA';

--Complex mutli-table join analysis
SELECT c.CustomerName, c.Country, o.OrderDate, oi.ProductName, oi.Quantity, oi.UnitPrice, (oi.Quantity * oi.UnitPrice) AS LintTotal
FROM Customers c 
INNER JOIN Orders o 
    ON c.CustomerID = o.CustomerID
INNER JOIN OrderItems oi 
    ON o.OrderID = OI.OrderID
WHERE c.CreateDate >= DATEADD(YEAR, -1, SYSDATETIME())
  AND o.TotalAmount > 500
ORDER BY c.Country, o.OrderDate DESC;