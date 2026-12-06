-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Appendix C: Wait Type Reference Guide
-- Section: Complete Wait Type Query
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Comprehensive wait statistics query (see Chapter 10 for full version)
SELECT TOP 20
    wait_type,
    wait_time_ms / 1000.0 / 60 AS wait_minutes,
    (wait_time_ms - signal_wait_time_ms) / 1000.0 / 60 AS resource_wait_minutes,
    signal_wait_time_ms / 1000.0 / 60 AS signal_wait_minutes,
    waiting_tasks_count,
    wait_time_ms * 100.0 / SUM(wait_time_ms) OVER() AS percentage
FROM sys.dm_os_wait_stats
WHERE wait_type NOT IN (/* benign waits list */)
ORDER BY wait_time_ms DESC;
