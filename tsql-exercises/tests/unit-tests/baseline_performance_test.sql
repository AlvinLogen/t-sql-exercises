--Performance Base test
--Simple Customer lookup should be < 10ms
SELECT CustomerID, CustomerName FROM Customers WHERE CustomerID = 12345;

--Complex Join should be < 100ms with proper indexes
SELECT c.CustomerName, COUNT(o.OrderID) AS OrderCount, SUM(o.TotalAmount) as TotalSpent
FROM Customers c 
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
WHERE c.Country = 'USA'
GROUP BY c.CustomerID, c.CustomerName;
