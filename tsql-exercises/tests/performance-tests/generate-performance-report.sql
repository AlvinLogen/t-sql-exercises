--Performance Analysis Report Generator
SELECT
    QueryName, 
    AVG(ExecutionTime_ms) AS AvgExecutionTime_ms,
    MIN(ExecutionTime_ms) AS MinExcutionTime_ms, 
    MAX(ExecutionTime_ms) AS MaxExecutionTime_ms,
    COUNT(*) AS TestRuns, 
    CASE 
        WHEN AVG(ExecutionTime_ms) < 10 THEN 'Excellent'
        WHEN AVG(ExecutionTime_ms) < 50 THEN 'Good'
        WHEN AVG(ExecutionTime_ms) < 200 THEN 'Acceptable'
        ELSE 'Needs Optimization'
    END AS PerformanceRating
FROM PerformanceLog
WHERE QueryName LIKE 'TEST_%'
GROUP BY QueryName
ORDER BY AvgExecutionTime_ms DESC;


--Performance comparison between optimized vs non-optmized
SELECT
    SUBSTRING(QueryName, 1, CHARINDEX('_', QueryName + '_0', 7) -1) AS TestCategory, 
       SUM(CASE WHEN QueryName LIKE '%_OPT' THEN 0 ELSE ExecutionTime_ms END) as UnoptimizedTime_ms,
       SUM(CASE WHEN QueryName LIKE '%_OPT' THEN ExecutionTime_ms ELSE 0 END) as OptimizedTime_ms,
       CASE 
           WHEN SUM(CASE WHEN QueryName LIKE '%_OPT' THEN ExecutionTime_ms ELSE 0 END) > 0
           THEN CAST((SUM(CASE WHEN QueryName LIKE '%_OPT' THEN 0 ELSE ExecutionTime_ms END) * 100.0 / 
                     SUM(CASE WHEN QueryName LIKE '%_OPT' THEN ExecutionTime_ms ELSE 0 END)) - 100 AS DECIMAL(10,1))
           ELSE NULL
       END as PerformanceImprovement_Percent
FROM PerformanceLog
WHERE QueryName LIKE 'TEST_%'
GROUP BY SUBSTRING(QueryName, 1, CHARINDEX('_', QueryName+ '_', 7) -1)
ORDER BY PerformanceImprovement_Percent DESC;