-- T-SQL Performance Lab Cleanup Script
-- =============================================================================
-- Data cleanup only (truncate tables, keep structure)
-- =============================================================================

USE TSQLPerformanceLab;
GO

TRUNCATE TABLE OrderItems;
TRUNCATE TABLE Orders;
TRUNCATE TABLE Customers;
TRUNCATE TABLE Products;
DELETE FROM PerformanceLog;

PRINT 'All data cleared, structure preserved'; 