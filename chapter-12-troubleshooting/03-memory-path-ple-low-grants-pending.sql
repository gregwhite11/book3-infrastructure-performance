-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 12: The Systematic Troubleshooting Framework
-- Section: Memory Path (PLE low, grants pending)
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Deep dive: Memory pressure
-- Who's consuming memory? Who's waiting for grants?
SELECT TOP 10 type, SUM(pages_kb) / 1024 AS allocated_mb
FROM sys.dm_os_memory_clerks GROUP BY type ORDER BY SUM(pages_kb) DESC;

SELECT session_id, requested_memory_kb / 1024 AS requested_mb,
    granted_memory_kb / 1024 AS granted_mb, used_memory_kb / 1024 AS used_mb,
    CASE WHEN grant_time IS NULL THEN '🔴 WAITING' ELSE 'Active' END AS status
FROM sys.dm_exec_query_memory_grants
ORDER BY CASE WHEN grant_time IS NULL THEN 0 ELSE 1 END, requested_memory_kb DESC;
