--Complex Aggregation Performance Optimization
--Monthly Sales Summary with Multiple Aggregation Levels

SELECT
    YEAR(o.OrderDate) AS SalesYear,
    MONTH(o.OrderDate) AS SalesMonth,
    c.Country,
    COUNT(DISTINCT o.OrderID) AS TotalOrders,
    COUNT(DISTINCT o.CustomerID) AS UniqueCustomers,
    SUM(oi.Quantity * oi.UnitPrice) AS TotalRevenue,
    AVG(oi.Quantity * oi.UnitPrice) AS AvgOrderValue,
    MAX(oi.Quantity * oi.UnitPrice) AS LargestOrder,
    MIN(oi.Quantity * oi.UnitPrice) AS SmallestOrder
FROM Orders o 
INNER JOIN Customers c ON o.CustomerID = o.CustomerID
INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
WHERE o.OrderDate >= DATEADD(YEAR, -2, SYSDATETIME())
GROUP BY 
    YEAR(o.OrderDate),
    MONTH(o.OrderDate),
    c.Country
HAVING COUNT(DISTINCT o.OrderID) >= 10 --Only Countries with significant Volumes
ORDER BY
    SalesYear DESC, SalesMonth DESC, TotalRevenue DESC;
GO

--Performance Optimization with pre-aggregated calculations
--Create a view or materialized view for frequently accessed aggregations
CREATE VIEW vw_MonthlySalesSummary AS 
SELECT
    YEAR(o.OrderDate) AS SalesYear, 
    MONTH(o.OrderDate) AS SalesMonth, 
    DATEFROMPARTS(YEAR(o.OrderDate), MONTH(o.OrderDate), 1) AS MonthStart,
    c.Country,
    COUNT(DISTINCT o.OrderID) AS TotalOrders, 
    SUM(oi.Quantity * oi.UnitPrice) AS TotalRevenue
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
GROUP BY
    YEAR(o.OrderDate),
    MONTH(o.OrderDate),
    c.Country;
GO