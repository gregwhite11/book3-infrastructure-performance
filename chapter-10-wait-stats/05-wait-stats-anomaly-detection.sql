-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 10: Wait Statistics — Reading the Server’s Vital Signs
-- Section: Wait Stats Anomaly Detection
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Wait stats anomaly detection
-- Compares current top waits against historical baseline patterns
-- Requires baseline wait data from Chapter 2's collection system
DECLARE @IntervalMinutes INT = 60;  -- Look at the last hour

SELECT 
    current_waits.wait_type,
    current_waits.recent_wait_seconds,
    baseline.avg_wait_seconds_per_hour AS baseline_per_hour,
    CASE 
        WHEN baseline.avg_wait_seconds_per_hour = 0 THEN 999
        ELSE current_waits.recent_wait_seconds / baseline.avg_wait_seconds_per_hour
    END AS deviation_factor,
    CASE 
        WHEN baseline.avg_wait_seconds_per_hour = 0 
            AND current_waits.recent_wait_seconds > 0
        THEN '🔴 NEW: Wait type not seen in baseline'
        WHEN current_waits.recent_wait_seconds > baseline.avg_wait_seconds_per_hour * 3
        THEN '🔴 ANOMALY: 3x above baseline'
        WHEN current_waits.recent_wait_seconds > baseline.avg_wait_seconds_per_hour * 2
        THEN '🟡 ELEVATED: 2x above baseline'
        ELSE '🟢 Within normal range'
    END AS assessment
FROM (
    -- Current waits (last hour delta approximation)
    SELECT wait_type, 
           wait_time_ms / 1000 AS recent_wait_seconds
    FROM sys.dm_os_wait_stats
    WHERE waiting_tasks_count > 0
      AND wait_type NOT IN ('CLR_SEMAPHORE','LAZYWRITER_SLEEP','RESOURCE_QUEUE',
          'SLEEP_TASK','SLEEP_SYSTEMTASK','SQLTRACE_BUFFER_FLUSH','WAITFOR',
          'LOGMGR_QUEUE','CHECKPOINT_QUEUE','REQUEST_FOR_DEADLOCK_SEARCH',
          'XE_TIMER_EVENT','BROKER_TO_FLUSH','BROKER_TASK_STOP',
          'DISPATCHER_QUEUE_SEMAPHORE','FT_IFTS_SCHEDULER_IDLE_WAIT',
          'XE_DISPATCHER_WAIT','XE_DISPATCHER_JOIN','DIRTY_PAGE_POLL')
) current_waits
LEFT JOIN (
    -- Baseline averages (from Chapter 2 collection)
    SELECT WaitType AS wait_type,
           AVG(WaitTimeMs) / 1000.0 AS avg_wait_seconds_per_hour
    FROM dbo.BaselineWaitStats
    WHERE CaptureTime >= DATEADD(DAY, -14, SYSDATETIME())
    GROUP BY WaitType
) baseline ON current_waits.wait_type = baseline.wait_type
WHERE current_waits.recent_wait_seconds > 10  -- Filter noise
ORDER BY current_waits.recent_wait_seconds DESC;
