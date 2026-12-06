-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 4: Memory Configuration — The Settings That Make or Break Performance
-- Section: optimize for ad hoc workloads — Reclaiming Wasted Memory
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Measure your plan cache waste right now
-- How much memory is consumed by plans that have only been used once?
SELECT 
    objtype AS plan_type,
    COUNT(*) AS plan_count,
    SUM(CAST(size_in_bytes AS BIGINT)) / 1024 / 1024 AS total_mb,
    SUM(CASE WHEN usecounts = 1 THEN CAST(size_in_bytes AS BIGINT) ELSE 0 END) 
        / 1024 / 1024 AS single_use_mb,
    CAST(100.0 * SUM(CASE WHEN usecounts = 1 THEN CAST(size_in_bytes AS BIGINT) ELSE 0 END) 
        / NULLIF(SUM(CAST(size_in_bytes AS BIGINT)), 0) AS DECIMAL(5,1)) AS single_use_pct
FROM sys.dm_exec_cached_plans
GROUP BY objtype
ORDER BY total_mb DESC;
