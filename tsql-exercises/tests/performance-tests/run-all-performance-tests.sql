-- Master Performance Test Runner
-- This script runs all exercises and captures results

PRINT 'Starting T-SQL Performance Lab Test Suite...';
PRINT 'Test started at: ' + CAST(SYSDATETIME() AS VARCHAR(50));

--Clear previous test results
DELETE FROM PerformanceLog WHERE QueryName LIKE 'TEST_%';

--Test 1: SARGable Queries
PRINT 'Running Test1: SARGable vs Non-SARGable Queries..';
EXEC sp_ExecuteAndLog 'TEST_01_SARGABLE', 'SELECT COUNT(*) Customers WHERE YEAR(CreatedDate) = 2024';
EXEC sp_ExecuteAndLog 'TEST_01_SARGABLE_OPT', 'SELECT COUNT(*) Customers WHERE YEAR(CreatedDate) >= ''2024-01-01'' AND CreatedDate < ''2025-01-01''';

--Test 2: Index Impact
PRINT 'Runing Test 2: Index Impact Analysis...';

--Drop Index if Exists
IF EXISTS (SELECT 1 FROM sys.indexes WHERE NAME = 'IX_Test_Country_CreatedDate')
    DROP INDEX IX_Test_Country_CreatedDate ON Customers;

-- Create Index
CREATE INDEX IX_Test_Country_CreatedDate ON Customers (Country, CreatedDate);

EXEC sp_ExecuteAndLog 'TEST_02_WITH_INDEX', 'SELECT COUNT(*) FROM Customers WHERE Country = ''USA'' AND CreatedDate >= DATEADD(YEAR, -1, SYSDATETIME())';

PRINT 'Performance test suite completed.';
PRINT 'Review results in PerformanceLog table.';
GO

--Helper procedure
CREATE OR ALTER PROCEDURE sp_ExecuteAndLog
    @TestName NVARCHAR(100),
    @SQLToExecute NVARCHAR(MAX)
AS
BEGIN
    DECLARE @StartTime DATETIME2 = SYSDATETIME();
    DECLARE @EndTime DATETIME2;
    DECLARE @ElapsedMs INT;

    --Execute the SQL
    EXEC sp_executesql @SQLToExecute;

    SET @EndTime = SYSDATETIME();
    SET @ElapsedMs = DATEDIFF(MILLISECOND, @StartTime, @EndTime);

    --Log the Results
    INSERT INTO PerformanceLog (QueryName, ExecutionTime_ms, Notes)
    VALUES(@TestName, @ElapsedMs, @SQLToExecute);

    PRINT @TestName + ': ' + CAST(@ElapsedMs AS VARCHAR(10)) + ' ms';
END;
GO