CREATE PROCEDURE sp_GetCustomerOrders
    @Country NVARCHAR(50) = NULL,
    @MinAmount DECIMAL(10,2) = 0
AS
BEGIN
    SET NOCOUNT ON;

    --This can suffer from parameter sniffing
    SELECT 
        c.CustomerName, 
        c.City, 
        o.OrderDate, 
        o.TotalAmount
    FROM Customers c 
    INNER JOIN Orders o 
        ON c.CustomerID = o.CustomerID
    WHERE (@Country IS NULL OR c.Country = @Country)
      AND o.TotalAmount >= @MinAmount
    ORDER BY o.TotalAmount DESC;
END;

--Test with Different Parameters to see plan reuse issues
EXEC sp_GetCustomerOrders @Country = 'USA', @MinAmount = 100; --High Selectivity
EXEC sp_GetCustomerOrders @Country = 'UK', @MinAmount = 10; --Different Selectivity
GO

--Optimized version with paramter sniffing protection 
CREATE OR ALTER PROCEDURE sp_GetCustomerOrders
    @Country NVARCHAR(50) = NULL,
    @MinAmount DECIMAL(10,2) = 0
WITH RECOMPILE --Forces recompilation eeach time
AS
BEGIN
    SET NOCOUNT ON;

    --Use Local Variables to avoid parameter sniffing
    DECLARE @LocalCountry NVARCHAR(50) = @Country;
    DECLARE @LocalMinAmount DECIMAL(10,2) = @MinAmount;

       SELECT 
        c.CustomerName, 
        c.City, 
        o.OrderDate, 
        o.TotalAmount
    FROM Customers c 
    INNER JOIN Orders o 
        ON c.CustomerID = o.CustomerID
    WHERE (@LocalCountry IS NULL OR c.Country = @LocalCountry)
      AND o.TotalAmount >= @LocalMinAmount
    ORDER BY o.TotalAmount DESC;

END; 
GO