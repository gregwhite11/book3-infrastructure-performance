-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 5: CPU and Parallelism Configuration
-- Section: Configuration Scorecard: CPU
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scorecard checks for Chapter 5: CPU and Parallelism

-- Check: MAXDOP configured?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, RemediationSQL, ChapterRef)
SELECT 
    'CPU', 'max degree of parallelism',
    CAST(c.value_in_use AS NVARCHAR(50)),
    'See MAXDOP recommendation query (Ch 5)',
    CASE 
        WHEN c.value_in_use = 0 THEN 'R'
        WHEN c.value_in_use > (SELECT COUNT(*) / NULLIF(COUNT(DISTINCT parent_node_id), 0)
                                FROM sys.dm_os_schedulers 
                                WHERE status = 'VISIBLE ONLINE' AND parent_node_id < 64)
        THEN 'Y'
        ELSE 'G'
    END,
    CASE 
        WHEN c.value_in_use = 0 
        THEN 'CRITICAL: MAXDOP at 0 (unlimited). Every parallel query can consume all CPUs.'
        WHEN c.value_in_use > (SELECT COUNT(*) / NULLIF(COUNT(DISTINCT parent_node_id), 0)
                                FROM sys.dm_os_schedulers 
                                WHERE status = 'VISIBLE ONLINE' AND parent_node_id < 64)
        THEN 'MAXDOP exceeds cores per NUMA node. Parallel queries cross NUMA boundaries.'
        ELSE 'MAXDOP is properly configured.'
    END,
    CASE WHEN c.value_in_use = 0 
        THEN 'EXEC sp_configure ''max degree of parallelism'', [RECOMMENDED]; RECONFIGURE;'
    END,
    'Ch05'
FROM sys.configurations c
WHERE c.name = 'max degree of parallelism';

-- Check: Cost threshold for parallelism
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, RemediationSQL, ChapterRef)
SELECT 
    'CPU', 'cost threshold for parallelism',
    CAST(value_in_use AS NVARCHAR(50)),
    '50 (OLTP) / 25 (DW)',
    CASE 
        WHEN value_in_use <= 5 THEN 'R'
        WHEN value_in_use < 25 THEN 'Y'
        ELSE 'G'
    END,
    CASE 
        WHEN value_in_use <= 5 
        THEN 'CRITICAL: At default (5). Trivial queries are going parallel unnecessarily.'
        WHEN value_in_use < 25 
        THEN 'Below recommended minimum. Many low-cost queries still going parallel.'
        ELSE 'Cost threshold is at a reasonable level.'
    END,
    CASE WHEN value_in_use <= 5 
        THEN 'EXEC sp_configure ''cost threshold for parallelism'', 50; RECONFIGURE;'
    END,
    'Ch05'
FROM sys.configurations WHERE name = 'cost threshold for parallelism';

-- Check: CXPACKET dominance
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'CPU', 'Parallel Wait Ratio',
    CAST(CAST(100.0 * w.wait_time_ms / NULLIF(t.total_wait_ms, 0) AS DECIMAL(5,1)) AS NVARCHAR(20)) + '%',
    'Under 15%',
    CASE 
        WHEN 100.0 * w.wait_time_ms / NULLIF(t.total_wait_ms, 0) > 30 THEN 'R'
        WHEN 100.0 * w.wait_time_ms / NULLIF(t.total_wait_ms, 0) > 15 THEN 'Y'
        ELSE 'G'
    END,
    CASE 
        WHEN 100.0 * w.wait_time_ms / NULLIF(t.total_wait_ms, 0) > 30
        THEN 'Parallel waits dominate. Review MAXDOP and cost threshold settings.'
        WHEN 100.0 * w.wait_time_ms / NULLIF(t.total_wait_ms, 0) > 15
        THEN 'Elevated parallel waits. Monitor and consider tuning.'
        ELSE 'Parallel waits are within normal range.'
    END,
    'Ch05'
FROM (
    SELECT SUM(wait_time_ms) AS wait_time_ms
    FROM sys.dm_os_wait_stats 
    WHERE wait_type IN ('CXPACKET', 'CXCONSUMER')
) w
CROSS JOIN (
    SELECT SUM(wait_time_ms) AS total_wait_ms
    FROM sys.dm_os_wait_stats 
    WHERE wait_type NOT IN (
        'CLR_SEMAPHORE','LAZYWRITER_SLEEP','RESOURCE_QUEUE',
        'SLEEP_TASK','SLEEP_SYSTEMTASK','SQLTRACE_BUFFER_FLUSH',
        'WAITFOR','LOGMGR_QUEUE','CHECKPOINT_QUEUE',
        'REQUEST_FOR_DEADLOCK_SEARCH','XE_TIMER_EVENT',
        'BROKER_TO_FLUSH','BROKER_TASK_STOP','CLR_MANUAL_EVENT',
        'CLR_AUTO_EVENT','DISPATCHER_QUEUE_SEMAPHORE',
        'FT_IFTS_SCHEDULER_IDLE_WAIT','XE_DISPATCHER_WAIT',
        'XE_DISPATCHER_JOIN')
) t;

-- Check: Scheduler health
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'CPU', 'Scheduler Runnable Queue',
    CAST(MAX(runnable_tasks_count) AS NVARCHAR(20)) + ' max runnable tasks',
    'Under 10',
    CASE 
        WHEN MAX(runnable_tasks_count) > 20 THEN 'R'
        WHEN MAX(runnable_tasks_count) > 10 THEN 'Y'
        ELSE 'G'
    END,
    CASE 
        WHEN MAX(runnable_tasks_count) > 20 
        THEN 'Severe CPU pressure. Tasks waiting for CPU time.'
        WHEN MAX(runnable_tasks_count) > 10 
        THEN 'Moderate CPU pressure. Review parallel query load.'
        ELSE 'Schedulers healthy. No significant CPU queuing.'
    END,
    'Ch05'
FROM sys.dm_os_schedulers
WHERE status = 'VISIBLE ONLINE' AND parent_node_id < 64;
