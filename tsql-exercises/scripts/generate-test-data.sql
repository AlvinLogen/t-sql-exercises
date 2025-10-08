--Generate 50,000 customers with realistic distribution
DECLARE @i INT = 1;
DECLARE @Countries TABLE (Country NVARCHAR(50), Weight INT);

INSERT INTO @Countries VALUES
    ('USA', 40),('UK', 15), ('Canada', 12), ('Germany', 10),
    ('France', 8), ('Australia', 5), ('Japan', 5), ('Others', 5);

WHILE @i <= 50000
BEGIN
    INSERT INTO Customers (CustomerName, Email, City, Country, CreatedDate, IsActive)
    VALUES (
        'Customer' + CAST(@i AS NVARCHAR(10)),
        'Customer' + CAST(@i AS NVARCHAR(10)) + '@example.com',
        'City' + CAST((@i % 100) + 1 AS NVARCHAR(10)),
        CASE (@i % 100)
            WHEN 0 THEN 'USA' WHEN 1 THEN 'UK' WHEN 2 THEN 'Canada'
            WHEN 3 THEN 'Germany' WHEN 4 THEN 'France'
            ELSE 'USA'
        END, 
        DATEADD(DAY, -(@i %  730), SYSDATETIME()), -- 2 years worth of data
        CASE WHEN @i % 20 = 0 THEN 0 ELSE 1 END -- 5% inactive customers
    );
    SET @i = @i + 1;
END


--Generate 200,000 orders with seasonal patterns
SET @i = 1;
DECLARE @CustomerCount INT = (SELECT COUNT(*) FROM Customers);

WHILE @i <= 200000
BEGIN
    INSERT INTO Orders (CustomerID, OrderDate, TotalAmount, OrderStatus)
    VALUES (
        (SELECT TOP 1 CustomerID FROM Customers ORDER BY NEWID()), --Random Customer Primary Key
        DATEADD(DAY, -(@i % 365), SYSDATETIME()), --1 years worth of orders
        CAST((RAND() * 1000 + 10) AS DECIMAL(15,2)), 
        CASE (@i % 10)
            WHEN 0 THEN 'Cancelled'
            WHEN 1 THEN 'Pending'
            ELSE 'Completed'
        END
    );
    SET @i = @i + 1;
END

-- Generate 500,000 order items (2 -3 items per order average)
INSERT INTO OrderItems (OrderID, ProductName, Quantity, UnitPrice)
SELECT 
    o.OrderID, 
    'Product' + CAST(ABS(CHECKSUM(NEWID()) % 1000) + 1 AS NVARCHAR(10)),
    (ABS(CHECKSUM(NEWID())) % 5) + 1, -- 1 to 5 units
    CAST((RAND(CHECKSUM(NEWID())) * 100 + 5) AS DECIMAL(10,2))
FROM Orders o
CROSS JOIN (VALUES(1), (2), (3)) AS Items(ItemNum)
WHERE (ABS(CHECKSUM(CAST(o.OrderID AS VARCHAR) + CAST(Items.ItemNum AS VARCHAR))) % 100) < 75; --75% of having this item number

--Generate products master data
INSERT INTO Products (ProductName, Category, UnitPrice, UnitsInStock)
SELECT DISTINCT
    ProductName, 
    CASE (ABS(CHECKSUM(ProductName)) % 5)
        WHEN 0 THEN 'Electronics'
        WHEN 1 THEN 'Clothing'
        WHEN 2 THEN 'Books'
        WHEN 3 THEN 'Home'
        ELSE 'Sports'
    END, 
    AVG(UnitPrice),
    (ABS(CHECKSUM(NEWID())) % 1000 ) + 10
FROM OrderItems
GROUP BY ProductName;