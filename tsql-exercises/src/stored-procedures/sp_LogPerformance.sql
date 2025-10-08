CREATE OR ALTER PROCEDURE sp_LogPerformance
    @QueryName NVARCHAR(100),
    @StartTime DATETIME2, 
    @Notes NVARCHAR(500) = NULL
AS
BEGIN
    DECLARE @EndTime DATETIME2 = SYSDATETIME();
    DECLARE @ElapsedMs INT = DATEDIFF(MILLISECOND, @StartTime, @EndTime);

    INSERT INTO PerformanceLog (QueryName, ExecutionTime_ms, Notes)
    VALUES (@QueryName, @ElapsedMs, @Notes);

    PRINT 'Query: ' + @QueryName + ' - Execution Time: ' + CAST(@ElapsedMs AS VARCHAR(10)) + ' ms';
END; 