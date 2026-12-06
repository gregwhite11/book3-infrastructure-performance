-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 10: Wait Statistics — Reading the Server’s Vital Signs
-- Section: Configuration Scorecard: Wait Stats Health
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scorecard checks for Chapter 10: Wait Statistics

-- Check: Dominant I/O waits
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Waits', 'I/O Wait Dominance',
    CAST(CAST(100.0 * SUM(CASE WHEN wait_type IN ('PAGEIOLATCH_SH','PAGEIOLATCH_EX','WRITELOG') 
         THEN wait_time_ms ELSE 0 END) / NULLIF(SUM(wait_time_ms), 0) AS DECIMAL(5,1)) AS NVARCHAR(20)) + '%',
    'Under 30%',
    CASE WHEN 100.0 * SUM(CASE WHEN wait_type IN ('PAGEIOLATCH_SH','PAGEIOLATCH_EX','WRITELOG') 
              THEN wait_time_ms ELSE 0 END) / NULLIF(SUM(wait_time_ms), 0) > 40 THEN 'R'
         WHEN 100.0 * SUM(CASE WHEN wait_type IN ('PAGEIOLATCH_SH','PAGEIOLATCH_EX','WRITELOG') 
              THEN wait_time_ms ELSE 0 END) / NULLIF(SUM(wait_time_ms), 0) > 30 THEN 'Y'
         ELSE 'G' END,
    'I/O waits as percentage of total meaningful waits. High values indicate storage bottleneck.',
    'Ch10'
FROM sys.dm_os_wait_stats
WHERE wait_type NOT IN ('CLR_SEMAPHORE','LAZYWRITER_SLEEP','RESOURCE_QUEUE','SLEEP_TASK',
    'SLEEP_SYSTEMTASK','SQLTRACE_BUFFER_FLUSH','WAITFOR','LOGMGR_QUEUE','CHECKPOINT_QUEUE',
    'REQUEST_FOR_DEADLOCK_SEARCH','XE_TIMER_EVENT','BROKER_TO_FLUSH','BROKER_TASK_STOP',
    'DISPATCHER_QUEUE_SEMAPHORE','FT_IFTS_SCHEDULER_IDLE_WAIT','XE_DISPATCHER_WAIT','XE_DISPATCHER_JOIN')
AND waiting_tasks_count > 0;

-- Check: Signal wait ratio (CPU pressure indicator)
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Waits', 'Signal Wait Ratio',
    CAST(CAST(100.0 * SUM(signal_wait_time_ms) / NULLIF(SUM(wait_time_ms), 0) AS DECIMAL(5,1)) AS NVARCHAR(20)) + '%',
    'Under 15%',
    CASE WHEN 100.0 * SUM(signal_wait_time_ms) / NULLIF(SUM(wait_time_ms), 0) > 25 THEN 'R'
         WHEN 100.0 * SUM(signal_wait_time_ms) / NULLIF(SUM(wait_time_ms), 0) > 15 THEN 'Y'
         ELSE 'G' END,
    'High signal waits indicate CPU pressure — threads wait for CPU after resource is available.',
    'Ch10'
FROM sys.dm_os_wait_stats
WHERE waiting_tasks_count > 0;
