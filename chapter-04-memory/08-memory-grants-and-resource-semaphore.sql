-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 4: Memory Configuration — The Settings That Make or Break Performance
-- Section: Memory Grants and RESOURCE_SEMAPHORE
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Check for memory grant pressure right now
-- Any rows with grant_time IS NULL are WAITING for memory
SELECT 
    session_id,
    request_time,
    grant_time,
    DATEDIFF(SECOND, request_time, ISNULL(grant_time, SYSDATETIME())) AS wait_seconds,
    requested_memory_kb / 1024 AS requested_mb,
    granted_memory_kb / 1024 AS granted_mb,
    required_memory_kb / 1024 AS minimum_required_mb,
    used_memory_kb / 1024 AS actually_used_mb,
    max_used_memory_kb / 1024 AS peak_used_mb,
    CASE 
        WHEN grant_time IS NULL THEN '🔴 WAITING for memory grant'
        WHEN granted_memory_kb > 0 AND used_memory_kb * 1.0 / granted_memory_kb < 0.1
        THEN '🟡 Granted much more than needed (excessive grant)'
        ELSE '🟢 Active grant'
    END AS status
FROM sys.dm_exec_query_memory_grants
ORDER BY 
    CASE WHEN grant_time IS NULL THEN 0 ELSE 1 END,  -- Waiting first
    requested_memory_kb DESC;
