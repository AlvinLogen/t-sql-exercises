USE TSQLPerformanceLab;
GO

IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'PerformanceLog')
BEGIN
    CREATE TABLE PerformanceLog (
        LogID int IDENTITY(1,1) PRIMARY KEY,
        QueryName nvarchar(100),
        ExecutionTime_ms int,
        LogicalReads bigint,
        PhysicalReads bigint,
        ExecutionDate datetime2 DEFAULT SYSDATETIME(),
        Notes nvarchar(500)
    );
    
    PRINT 'Table PerformanceLog created successfully';
END
ELSE
BEGIN
    PRINT 'Table PerformanceLog already exists, skipping creation.'
END