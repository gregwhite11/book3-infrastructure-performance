-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 11: Performance Counters and DMV Diagnostics
-- Section: Top Resource Consumers
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Top 20 queries by total CPU, I/O, Duration, and Execution Count
-- Four perspectives on which queries are consuming the most resources
SELECT TOP 20
    SUBSTRING(t.text, (qs.statement_start_offset/2)+1,
        ((CASE qs.statement_end_offset
            WHEN -1 THEN DATALENGTH(t.text)
            ELSE qs.statement_end_offset END
            - qs.statement_start_offset)/2) + 1) AS query_text,
    qs.execution_count,
    qs.total_worker_time / 1000 AS total_cpu_ms,
    qs.total_worker_time / NULLIF(qs.execution_count, 0) / 1000 AS avg_cpu_ms,
    qs.total_logical_reads AS total_reads,
    qs.total_logical_reads / NULLIF(qs.execution_count, 0) AS avg_reads,
    qs.total_elapsed_time / 1000 AS total_duration_ms,
    qs.total_elapsed_time / NULLIF(qs.execution_count, 0) / 1000 AS avg_duration_ms,
    qs.total_rows,
    DB_NAME(t.dbid) AS database_name,
    qs.creation_time AS plan_created,
    qs.last_execution_time
FROM sys.dm_exec_query_stats qs
CROSS APPLY sys.dm_exec_sql_text(qs.sql_handle) t
ORDER BY qs.total_worker_time DESC;  -- Change to: total_logical_reads, total_elapsed_time, execution_count
