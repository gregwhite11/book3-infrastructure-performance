-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 4: Memory Configuration — The Settings That Make or Break Performance
-- Section: Lock Pages in Memory (LPIM)
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Check if Lock Pages in Memory is enabled
SELECT 
    sql_memory_model_desc AS memory_model,
    CASE sql_memory_model_desc
        WHEN 'CONVENTIONAL' THEN '🟡 LPIM not enabled — OS can page SQL Server memory'
        WHEN 'LOCK_PAGES' THEN '🟢 LPIM enabled — buffer pool is protected'
        WHEN 'LARGE_PAGES' THEN '🟢 Large Pages enabled (includes LPIM protection)'
        ELSE 'Unknown: ' + sql_memory_model_desc
    END AS assessment
FROM sys.dm_os_sys_info;
