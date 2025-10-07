USE TSQLPerformanceLab;
GO

IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Products')
BEGIN
    CREATE TABLE Products (
        ProductID int IDENTITY(1,1) PRIMARY KEY,
        ProductName nvarchar(100) NOT NULL,
        Category nvarchar(50),
        UnitPrice decimal(10,2),
        UnitsInStock int DEFAULT 0,

        INDEX IX_Products_Category (Category),
        INDEX IX_Products_UnitPrice (UnitPrice)
    );
    
    PRINT 'Table Products created successfully';
END
ELSE
BEGIN
    PRINT 'Table Products already exists, skipping creation.'
END