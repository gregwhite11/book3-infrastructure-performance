-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 4: Memory Configuration — The Settings That Make or Break Performance
-- Section: Memory Grants and RESOURCE_SEMAPHORE
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Historical memory grant waits from wait stats
-- High RESOURCE_SEMAPHORE waits = chronic memory grant contention
SELECT 
    wait_type,
    waiting_tasks_count AS total_waits,
    wait_time_ms / 1000 AS total_wait_seconds,
    wait_time_ms / NULLIF(waiting_tasks_count, 0) AS avg_wait_ms,
    CASE 
        WHEN wait_time_ms / NULLIF(waiting_tasks_count, 0) > 5000
        THEN '🔴 Severe: Avg wait > 5 seconds'
        WHEN wait_time_ms / NULLIF(waiting_tasks_count, 0) > 1000
        THEN '🟡 Moderate: Avg wait > 1 second'
        WHEN waiting_tasks_count > 0
        THEN '🟢 Present but manageable'
        ELSE '🟢 No waits'
    END AS assessment
FROM sys.dm_os_wait_stats
WHERE wait_type IN ('RESOURCE_SEMAPHORE', 'RESOURCE_SEMAPHORE_QUERY_COMPILE')
ORDER BY wait_time_ms DESC;
