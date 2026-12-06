-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 1: The Infrastructure Performance Gap
-- Section: Quantifying the Damage
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Measure your current parallelism wait impact
SELECT 
    wait_type,
    waiting_tasks_count,
    wait_time_ms / 1000.0 AS wait_time_seconds,
    signal_wait_time_ms / 1000.0 AS signal_wait_seconds,
    wait_time_ms * 100.0 / SUM(wait_time_ms) OVER() AS pct_of_total_waits
FROM sys.dm_os_wait_stats
WHERE wait_type IN ('CXPACKET', 'CXCONSUMER', 'SOS_SCHEDULER_YIELD', 'THREADPOOL')
    AND waiting_tasks_count > 0
ORDER BY wait_time_ms DESC;
