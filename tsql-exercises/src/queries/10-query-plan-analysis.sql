-- Comprehensive Execution Plan Analysis
-- This script demonstrates how to read and interpret execution plans

-- Enable execution plans and detailed statistics
SET SHOWPLAN_ALL OFF;  -- We want actual plans, not estimated
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SET STATISTICS PROFILE ON;

-- Query 1: Index Seek vs Index Scan demonstration
-- This should show Index Seek (efficient)
SELECT CustomerID, CustomerName, Email
FROM Customers 
WHERE CustomerID = 12345;  -- Direct key lookup

-- This should show Index Scan (less efficient)
SELECT CustomerID, CustomerName, Email  
FROM Customers
WHERE CustomerName LIKE '%Smith%';  -- Wildcard search

-- Query 2: Demonstrate Key Lookup operations
-- Missing covering index will cause Key Lookups
SELECT 
    CustomerID, 
    CustomerName, 
    Email, 
    City, 
    Country,
    CreatedDate
FROM Customers 
WHERE Country = 'USA'
ORDER BY CreatedDate DESC;

-- Create covering index to eliminate Key Lookups
CREATE INDEX IX_Customers_Country_Covering 
ON Customers (Country, CreatedDate DESC) 
INCLUDE (CustomerName, Email, City);

-- Run the same query again - should eliminate Key Lookups
SELECT 
    CustomerID, 
    CustomerName, 
    Email, 
    City, 
    Country,
    CreatedDate
FROM Customers 
WHERE Country = 'USA'
ORDER BY CreatedDate DESC;

-- Query 3: Demonstrate Sort operations
-- This will show expensive Sort operation
SELECT 
    c.CustomerName,
    COUNT(o.OrderID) as OrderCount,
    SUM(o.TotalAmount) as TotalSpent
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.CustomerName
ORDER BY SUM(o.TotalAmount) DESC;  -- Expensive sort

-- Query 4: Hash Match operations
-- Large table joins will show Hash Match
SELECT 
    c.CustomerName,
    o.OrderDate,
    oi.ProductName,
    oi.Quantity * oi.UnitPrice as LineTotal
FROM Customers c
INNER JOIN Orders o ON c.CustomerID = o.CustomerID
INNER JOIN OrderItems oi ON o.OrderID = oi.OrderID
WHERE o.OrderDate >= DATEADD(MONTH, -6, SYSDATETIME());

-- Analysis queries to understand plan performance
-- Query to find expensive operations
SELECT 
    creation_time,
    last_execution_time,
    execution_count,
    total_worker_time / 1000 as total_cpu_ms,
    total_elapsed_time / 1000 as total_duration_ms,
    total_logical_reads,
    total_physical_reads,
    SUBSTRING(st.text, (qs.statement_start_offset/2)+1, 
        ((CASE qs.statement_end_offset 
            WHEN -1 THEN DATALENGTH(st.text)
            ELSE qs.statement_end_offset 
        END - qs.statement_start_offset)/2) + 1) AS statement_text
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) st
WHERE st.dbid = DB_ID()
ORDER BY total_worker_time DESC;

-- Find missing indexes
SELECT 
    mig.index_group_handle, 
    mid.index_handle,
    CONVERT(decimal(28,1), migs.avg_total_user_cost * migs.avg_user_impact * (migs.user_seeks + migs.user_scans)) AS improvement_measure,
    'CREATE INDEX [IX_' + OBJECT_NAME(mid.object_id) + '_' + REPLACE(REPLACE(REPLACE(ISNULL(mid.equality_columns,''), ', ', '_'), '[', ''), ']', '') + 
    CASE WHEN mid.inequality_columns IS NOT NULL THEN '_' + REPLACE(REPLACE(REPLACE(mid.inequality_columns, ', ', '_'), '[', ''), ']', '') ELSE '' END + ']' +
    ' ON ' + mid.statement + ' (' + ISNULL(mid.equality_columns,'') +
    CASE WHEN mid.equality_columns IS NOT NULL AND mid.inequality_columns IS NOT NULL THEN ',' ELSE '' END +
    ISNULL(mid.inequality_columns, '') + ')' +
    ISNULL(' INCLUDE (' + mid.included_columns + ')', '') AS create_index_statement,
    migs.*, 
    mid.database_id, 
    mid.[object_id]
FROM sys.dm_db_missing_index_groups mig
INNER JOIN sys.dm_db_missing_index_group_stats migs ON migs.group_handle = mig.index_group_handle
INNER JOIN sys.dm_db_missing_index_details mid ON mig.index_handle = mid.index_handle
WHERE migs.avg_total_user_cost * migs.avg_user_impact * (migs.user_seeks + migs.user_scans) > 10
ORDER BY migs.avg_total_user_cost * migs.avg_user_impact * (migs.user_seeks + migs.user_scans) DESC;

-- Cleanup
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
SET STATISTICS PROFILE OFF;