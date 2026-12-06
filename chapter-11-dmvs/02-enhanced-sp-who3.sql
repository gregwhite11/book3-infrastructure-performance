-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 11: Performance Counters and DMV Diagnostics
-- Section: Enhanced sp_who3
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

CREATE OR ALTER PROCEDURE dbo.sp_who3
    @Filter NVARCHAR(128) = NULL  -- Filter by database, login, or hostname
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        r.session_id AS spid,
        s.login_name,
        DB_NAME(r.database_id) AS database_name,
        r.status,
        r.command,
        r.wait_type,
        r.wait_time / 1000 AS wait_seconds,
        r.blocking_session_id AS blocker,
        r.cpu_time / 1000 AS cpu_seconds,
        r.logical_reads,
        r.reads AS physical_reads,
        r.writes,
        r.row_count,
        CAST(r.granted_query_memory * 8.0 / 1024 AS DECIMAL(10,1)) AS memory_grant_mb,
        r.percent_complete,
        CASE WHEN r.estimated_completion_time > 0 
             THEN CAST(r.estimated_completion_time / 60000 AS VARCHAR) + ' min remaining'
             ELSE '' END AS est_remaining,
        SUBSTRING(t.text, (r.statement_start_offset/2)+1,
            ((CASE r.statement_end_offset
                WHEN -1 THEN DATALENGTH(t.text)
                ELSE r.statement_end_offset END
                - r.statement_start_offset)/2) + 1) AS current_statement,
        s.host_name,
        s.program_name,
        s.login_time,
        r.start_time AS request_start
    FROM sys.dm_exec_requests r
    JOIN sys.dm_exec_sessions s ON r.session_id = s.session_id
    CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t
    WHERE s.is_user_process = 1
      AND (@Filter IS NULL 
           OR DB_NAME(r.database_id) LIKE '%' + @Filter + '%'
           OR s.login_name LIKE '%' + @Filter + '%'
           OR s.host_name LIKE '%' + @Filter + '%')
    ORDER BY 
        CASE WHEN r.blocking_session_id > 0 THEN 0 ELSE 1 END,  -- Blocked first
        r.cpu_time DESC;
END;
GO
