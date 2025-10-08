USE TSQLPerformanceLab;
GO

IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'OrderItems')
BEGIN
    CREATE TABLE OrderItems (
        OrderItemID int IDENTITY(1,1) PRIMARY KEY,
        OrderID int NOT NULL,
        ProductName nvarchar(100) NOT NULL,
        Quantity int NOT NULL,
        UnitPrice decimal(10,2) NOT NULL,

        FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),

        INDEX IX_OrderItems_OrderID (OrderID),
        INDEX IX_OrderItems_ProductName (ProductName)
    );
    
    PRINT 'Table OrderItems created successfully';
END
ELSE
BEGIN
    PRINT 'Table OrderItems already exists, skipping creation.'
END