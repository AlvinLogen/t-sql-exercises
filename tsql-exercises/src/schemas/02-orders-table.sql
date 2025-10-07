USE TSQLPerformanceLab;
GO

IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Orders')
BEGIN
    CREATE TABLE Orders (
        OrderID int IDENTITY(1,1) PRIMARY KEY, 
        CustomerID int NOT NULL,
        OrderDate datetime2 DEFAULT SYSDATETIME(),
        TotalAmount decimal(15,2) NOT NULL,
        OrderStatus nvarchar(20) DEFAULT 'Pending',

        FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),

        INDEX IX_Orders_CustomerID (CustomerID),
        INDEX IX_Orders_OrderDate (OrderDate),
        INDEX IX_Orders_TotalAmount (TotalAmount)
    );
    
    PRINT 'Table Orders created successfully';
END
ELSE
BEGIN
    PRINT 'Table Orders already exists, skipping creation.'
END