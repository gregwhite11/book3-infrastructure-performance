-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Appendix B: Dynamic Management View (DMV) Quick Reference
-- Section: sys.dm_os_wait_stats
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Top waits by wait time
SELECT TOP 20
    wait_type,
    wait_time_ms / 1000.0 / 60 AS wait_time_minutes,
    signal_wait_time_ms / 1000.0 AS signal_wait_seconds,
    waiting_tasks_count
FROM sys.dm_os_wait_stats
WHERE wait_type NOT IN (
    'SLEEP_TASK', 'BROKER_TASK_STOP', 'SQLTRACE_BUFFER_FLUSH',
    'LAZYWRITER_SLEEP', 'XE_TIMER_EVENT', 'XE_DISPATCHER_WAIT',
    'FT_IFTS_SCHEDULER_IDLE_WAIT', 'LOGMGR_QUEUE', 'CHECKPOINT_QUEUE',
    'REQUEST_FOR_DEADLOCK_SEARCH', 'CLR_AUTO_EVENT', 'DIRTY_PAGE_POLL'
)
ORDER BY wait_time_ms DESC;
