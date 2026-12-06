-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 12: The Systematic Troubleshooting Framework
-- Section: Blocking Path (LCK_M_* dominant)
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Deep dive: Blocking chains
-- Find the head blocker and the full chain
WITH BlockingChain AS (
    SELECT session_id, blocking_session_id, wait_type, wait_time,
        database_id, sql_handle, 0 AS level
    FROM sys.dm_exec_requests
    WHERE blocking_session_id = 0 
      AND session_id IN (SELECT blocking_session_id FROM sys.dm_exec_requests WHERE blocking_session_id > 0)
    UNION ALL
    SELECT r.session_id, r.blocking_session_id, r.wait_type, r.wait_time,
        r.database_id, r.sql_handle, bc.level + 1
    FROM sys.dm_exec_requests r
    JOIN BlockingChain bc ON r.blocking_session_id = bc.session_id
    WHERE r.blocking_session_id > 0
)
SELECT 
    REPLICATE('  ', level) + CAST(session_id AS VARCHAR) AS chain,
    blocking_session_id AS blocked_by,
    wait_type, wait_time / 1000 AS wait_sec,
    DB_NAME(database_id) AS db,
    SUBSTRING(t.text, 1, 200) AS query_text
FROM BlockingChain
CROSS APPLY sys.dm_exec_sql_text(sql_handle) t
ORDER BY level, wait_time DESC;
