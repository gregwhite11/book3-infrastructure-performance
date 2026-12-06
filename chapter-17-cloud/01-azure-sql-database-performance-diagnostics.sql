-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 17: Azure SQL and Cloud Configuration
-- Section: Azure SQL Database Performance Diagnostics
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Azure SQL Database performance diagnostics
-- What's available in Azure SQL DB vs on-premises

-- Wait stats: AVAILABLE (most wait types)
SELECT TOP 10 wait_type, waiting_tasks_count, wait_time_ms / 1000 AS wait_sec
FROM sys.dm_os_wait_stats
WHERE wait_type NOT IN ('CLR_SEMAPHORE','LAZYWRITER_SLEEP','RESOURCE_QUEUE',
    'SLEEP_TASK','SLEEP_SYSTEMTASK','BROKER_TO_FLUSH','BROKER_TASK_STOP',
    'DISPATCHER_QUEUE_SEMAPHORE','XE_DISPATCHER_WAIT','XE_TIMER_EVENT')
AND waiting_tasks_count > 0
ORDER BY wait_time_ms DESC;

-- Resource stats: AZURE-SPECIFIC (replaces OS-level counters)
SELECT TOP 10
    end_time,
    avg_cpu_percent,
    avg_data_io_percent,
    avg_log_write_percent,
    avg_memory_usage_percent,
    max_worker_percent,
    max_session_percent,
    CASE 
        WHEN avg_cpu_percent > 80 THEN '🔴 CPU throttling likely'
        WHEN avg_data_io_percent > 80 THEN '🔴 I/O throttling likely'
        WHEN avg_log_write_percent > 80 THEN '🔴 Log write throttling likely'
        ELSE '🟢 Within limits'
    END AS assessment
FROM sys.dm_db_resource_stats
ORDER BY end_time DESC;

-- Query Store: AVAILABLE and critical in cloud
-- (Your primary performance diagnostic tool in Azure SQL DB)
SELECT TOP 10
    qt.query_sql_text,
    rs.avg_duration / 1000 AS avg_duration_ms,
    rs.avg_cpu_time / 1000 AS avg_cpu_ms,
    rs.avg_logical_io_reads,
    rs.count_executions
FROM sys.query_store_runtime_stats rs
JOIN sys.query_store_plan p ON rs.plan_id = p.plan_id
JOIN sys.query_store_query q ON p.query_id = q.query_id
JOIN sys.query_store_query_text qt ON q.query_text_id = qt.query_text_id
JOIN sys.query_store_runtime_stats_interval rsi ON rs.runtime_stats_interval_id = rsi.runtime_stats_interval_id
WHERE rsi.start_time >= DATEADD(HOUR, -24, GETUTCDATE())
ORDER BY rs.avg_duration DESC;
