-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 10: Wait Statistics — Reading the Server’s Vital Signs
-- Section: Lock Waits Deep Dive
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Lock wait analysis with real-time blocking chain
-- When LCK_M_* waits are high, this shows who's blocking whom
SELECT 
    r.session_id AS blocked_session,
    r.blocking_session_id AS blocker_session,
    r.wait_type,
    r.wait_time / 1000 AS wait_seconds,
    DB_NAME(r.database_id) AS database_name,
    -- Blocked query
    SUBSTRING(t.text, (r.statement_start_offset/2)+1,
        ((CASE r.statement_end_offset
            WHEN -1 THEN DATALENGTH(t.text)
            ELSE r.statement_end_offset END
            - r.statement_start_offset)/2) + 1) AS blocked_query,
    -- Blocker query
    (SELECT SUBSTRING(bt.text, 1, 200) 
     FROM sys.dm_exec_connections bc
     CROSS APPLY sys.dm_exec_sql_text(bc.most_recent_sql_handle) bt
     WHERE bc.session_id = r.blocking_session_id) AS blocker_query,
    -- Blocker status
    (SELECT status FROM sys.dm_exec_sessions 
     WHERE session_id = r.blocking_session_id) AS blocker_status
FROM sys.dm_exec_requests r
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t
WHERE r.blocking_session_id > 0
ORDER BY r.wait_time DESC;
