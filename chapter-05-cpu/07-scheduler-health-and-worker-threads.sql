-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 5: CPU and Parallelism Configuration
-- Section: Scheduler Health and Worker Threads
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Worker thread usage vs maximum
-- If current usage approaches max, you're at risk of thread exhaustion
SELECT 
    max_workers_count,
    (SELECT COUNT(*) FROM sys.dm_os_workers WHERE state = 'RUNNING') AS running_workers,
    (SELECT COUNT(*) FROM sys.dm_os_workers WHERE state = 'SUSPENDED') AS suspended_workers,
    (SELECT COUNT(*) FROM sys.dm_os_workers) AS total_workers,
    CAST(100.0 * (SELECT COUNT(*) FROM sys.dm_os_workers) / max_workers_count 
         AS DECIMAL(5,1)) AS utilization_pct,
    CASE 
        WHEN CAST(100.0 * (SELECT COUNT(*) FROM sys.dm_os_workers) / max_workers_count 
             AS DECIMAL(5,1)) > 90
        THEN '🔴 CRITICAL: Over 90% worker thread utilization'
        WHEN CAST(100.0 * (SELECT COUNT(*) FROM sys.dm_os_workers) / max_workers_count 
             AS DECIMAL(5,1)) > 70
        THEN '🟡 WARNING: Over 70% utilization'
        ELSE '🟢 Healthy headroom'
    END AS assessment
FROM sys.dm_os_sys_info;
