-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 10: Wait Statistics — Reading the Server’s Vital Signs
-- Section: Wait Stats Delta Analysis
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Wait stats snapshot framework
-- Step 1: Capture "before" snapshot into a temp table
IF OBJECT_ID('tempdb..#WaitsBefore') IS NOT NULL DROP TABLE #WaitsBefore;

SELECT wait_type, waiting_tasks_count, wait_time_ms, signal_wait_time_ms
INTO #WaitsBefore
FROM sys.dm_os_wait_stats
WHERE waiting_tasks_count > 0;

-- Step 2: Wait for your measurement interval
WAITFOR DELAY '00:05:00';  -- 5 minutes (adjust as needed)

-- Step 3: Calculate delta
SELECT TOP 15
    a.wait_type,
    (a.waiting_tasks_count - b.waiting_tasks_count) AS delta_tasks,
    (a.wait_time_ms - b.wait_time_ms) / 1000 AS delta_wait_seconds,
    CASE WHEN (a.waiting_tasks_count - b.waiting_tasks_count) = 0 THEN 0
         ELSE (a.wait_time_ms - b.wait_time_ms) / (a.waiting_tasks_count - b.waiting_tasks_count)
    END AS avg_wait_ms_per_task,
    CAST(100.0 * (a.wait_time_ms - b.wait_time_ms) / 
         NULLIF(SUM(a.wait_time_ms - b.wait_time_ms) OVER(), 0) AS DECIMAL(5,1)) AS pct_of_delta
FROM sys.dm_os_wait_stats a
JOIN #WaitsBefore b ON a.wait_type = b.wait_type
WHERE (a.wait_time_ms - b.wait_time_ms) > 0
  AND a.wait_type NOT IN (
    'CLR_SEMAPHORE','LAZYWRITER_SLEEP','RESOURCE_QUEUE','SLEEP_TASK',
    'SLEEP_SYSTEMTASK','SQLTRACE_BUFFER_FLUSH','WAITFOR','LOGMGR_QUEUE',
    'CHECKPOINT_QUEUE','REQUEST_FOR_DEADLOCK_SEARCH','XE_TIMER_EVENT',
    'BROKER_TO_FLUSH','BROKER_TASK_STOP','CLR_MANUAL_EVENT','CLR_AUTO_EVENT',
    'DISPATCHER_QUEUE_SEMAPHORE','FT_IFTS_SCHEDULER_IDLE_WAIT',
    'XE_DISPATCHER_WAIT','XE_DISPATCHER_JOIN','DIRTY_PAGE_POLL',
    'HADR_FILESTREAM_IOMGR_IOCOMPLETION','SP_SERVER_DIAGNOSTICS_SLEEP',
    'QDS_PERSIST_TASK_MAIN_LOOP_SLEEP','QDS_ASYNC_QUEUE',
    'QDS_CLEANUP_STALE_QUERIES_TASK_MAIN_LOOP_SLEEP','WAIT_XTP_CKPT_CLOSE')
ORDER BY (a.wait_time_ms - b.wait_time_ms) DESC;
