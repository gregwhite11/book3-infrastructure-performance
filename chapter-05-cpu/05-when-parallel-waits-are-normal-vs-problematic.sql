-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 5: CPU and Parallelism Configuration
-- Section: When Parallel Waits Are Normal vs Problematic
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Parallel wait analysis with context
-- Are parallel waits from productive parallelism or from waste?
SELECT 
    wait_type,
    waiting_tasks_count,
    wait_time_ms / 1000 AS wait_time_seconds,
    wait_time_ms / NULLIF(waiting_tasks_count, 0) AS avg_wait_ms_per_task,
    CASE 
        WHEN wait_type = 'CXPACKET' AND wait_time_ms / NULLIF(waiting_tasks_count, 0) > 500
        THEN '🔴 Long avg waits — likely skewed parallelism or bad MAXDOP'
        WHEN wait_type = 'CXPACKET' AND waiting_tasks_count > 1000000
        THEN '🟡 Very high count — likely too many small queries going parallel (raise cost threshold)'
        WHEN wait_type = 'CXCONSUMER'
        THEN '📌 CXCONSUMER = producer is slow. Check the parallel operation itself.'
        ELSE '🟢 Present but review in context of total waits'
    END AS interpretation
FROM sys.dm_os_wait_stats
WHERE wait_type IN ('CXPACKET', 'CXCONSUMER', 'EXECSYNC')
AND waiting_tasks_count > 0
ORDER BY wait_time_ms DESC;
