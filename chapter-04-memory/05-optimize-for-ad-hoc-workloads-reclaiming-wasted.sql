-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 4: Memory Configuration — The Settings That Make or Break Performance
-- Section: optimize for ad hoc workloads — Reclaiming Wasted Memory
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Check current setting and estimate savings
SELECT 
    (SELECT value_in_use FROM sys.configurations 
     WHERE name = 'optimize for ad hoc workloads') AS current_setting,
    COUNT(*) AS total_adhoc_plans,
    SUM(CASE WHEN usecounts = 1 THEN 1 ELSE 0 END) AS single_use_plans,
    SUM(CASE WHEN usecounts = 1 THEN CAST(size_in_bytes AS BIGINT) ELSE 0 END) 
        / 1024 / 1024 AS estimated_savings_mb,
    CASE 
        WHEN (SELECT value_in_use FROM sys.configurations 
              WHERE name = 'optimize for ad hoc workloads') = 0
             AND SUM(CASE WHEN usecounts = 1 THEN CAST(size_in_bytes AS BIGINT) ELSE 0 END) 
                 / 1024 / 1024 > 100
        THEN '🔴 Enable immediately — ' 
             + CAST(SUM(CASE WHEN usecounts = 1 THEN CAST(size_in_bytes AS BIGINT) ELSE 0 END) 
                    / 1024 / 1024 AS NVARCHAR(20)) + ' MB wasted'
        WHEN (SELECT value_in_use FROM sys.configurations 
              WHERE name = 'optimize for ad hoc workloads') = 0
        THEN '🟡 Recommend enabling — low risk, reclaims memory'
        ELSE '🟢 Already enabled'
    END AS recommendation
FROM sys.dm_exec_cached_plans
WHERE objtype = 'Adhoc';
