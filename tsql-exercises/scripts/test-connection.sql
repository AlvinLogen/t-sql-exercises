--Test Connection and Gather Server Information
SELECT
    @@SERVERNAME AS ServerName, 
    @@VERSION AS SQLServerVersion,
    DB_NAME() AS CurrentDatabase, 
    SYSTEM_USER AS ConnectedUser, 
    SYSDATETIME() AS CurrentTime;

--Check Available Databases
SELECT NAME AS DatabaseName, database_id AS DatabaseID, create_date
FROM sys.databases
WHERE NAME NOT IN ('master', 'tempdb', 'model', 'msdb')
ORDER BY create_date DESC; 

SELECT COUNT(*) AS TotalTables FROM INFORMATION_SCHEMA.TABLES;