--CTE vs SubQuery Performance Comparison
--Using Common Table Expressions (CTE)

WITH CustomerOrderStats AS (
    SELECT
        CustomerID, 
        COUNT(*) AS OrderCount,
        SUM(TotalAmount) AS TotalSpent, 
        AVG(TotalAmount) AS AvgorderValue
    FROM Orders 
    GROUP BY CustomerID
),
HighValuedCustomers AS (
    SELECT CustomerID
    FROM CustomerOrderStats
    WHERE TotalSpent > 1000
      AND OrderCount >= 5
)
SELECT
    c.CustomerName,
    c.Email, 
    cos.OrderCount,
    cos.TotalSpent,
    cos.AvgorderValue
FROM Customers c 
INNER JOIN CustomerOrderStats cos ON c.CustomerID = cos.CustomerID
INNER JOIN HighValuedCustomers hvc ON c.CustomerID = hvc.CustomerID
ORDER BY cos.TotalSpent DESC;


--Equivalent using Subqueries
SELECT
    c.CustomerName,
    c.Email, 
    sub.OrderCount,
    sub.TotalSpent,
    sub.AvgorderValue
FROM Customers c 
INNER JOIN (
    SELECT
        CustomerID, 
        COUNT(*) AS OrderCount, 
        SUM(TotalAmount) AS TotalSpent,
        AVG(TotalAmount) AS AvgorderValue
    FROM Orders
    GROUP BY CustomerID
    HAVING SUM(TotalAmount) > 1000
       AND COUNT(*) >= 5
) sub ON c.CustomerID = sub.CustomerID
ORDER BY sub.TotalSpent DESC;