IF NOT EXISTS (SELECT 1 FROM sys.databases WHERE NAME = 'TSQLPerformanceLab')
BEGIN
    CREATE DATABASE TSQLPerformanceLab;
    PRINT 'Database TSQLPerformanceLab creates succesfully';
END
ELSE
BEGIN
    PRINT 'Database TSQLPerformanceLab already exists, skipping creation';
END


