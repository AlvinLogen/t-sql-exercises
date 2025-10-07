USE TSQLPerformanceLab;
GO

IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'Customers')
BEGIN
    CREATE TABLE Customers (
        CustomerID int IDENTITY(1,1) PRIMARY KEY,
        CustomerName nvarchar(100) NOT NULL,
        Email nvarchar(255) UNIQUE,
        City nvarchar(50),
        Country nvarchar(50),
        CreatedDate datetime2 DEFAULT SYSDATETIME(),
        IsActive bit DEFAULT 1,

        INDEX IX_Customers_Country_City(Country, City),
        INDEX IX_Customers_CreatedDate (CreatedDate)
    );
    
    PRINT 'Table Customers created successfully';
END
ELSE
BEGIN
    PRINT 'Table Customers already exists, skipping creation.'
END