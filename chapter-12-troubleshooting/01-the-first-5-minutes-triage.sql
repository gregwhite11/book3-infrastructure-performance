-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 12: The Systematic Troubleshooting Framework
-- Section: The First 5 Minutes: Triage
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- THE FIRST 5 MINUTES: Complete triage in a single script
-- Run this the moment someone says "the server is slow"

PRINT '=== 1. SERVER RESPONSIVENESS ==='
SELECT @@SERVERNAME AS server, SYSDATETIME() AS current_time,
    (SELECT sqlserver_start_time FROM sys.dm_os_sys_info) AS last_restart;

PRINT '=== 2. CPU UTILIZATION ==='
SELECT TOP 1
    record.value('(./Record/SchedulerMonitorEvent/SystemHealth/ProcessUtilization)[1]', 'int') AS sql_cpu_pct,
    100 - record.value('(./Record/SchedulerMonitorEvent/SystemHealth/SystemIdle)[1]', 'int') AS total_cpu_pct,
    CASE WHEN 100 - record.value('(./Record/SchedulerMonitorEvent/SystemHealth/SystemIdle)[1]', 'int') > 85
         THEN '🔴 HIGH CPU' ELSE '🟢 CPU OK' END AS cpu_status
FROM (SELECT CAST(record AS XML) AS record FROM sys.dm_os_ring_buffers
      WHERE ring_buffer_type = 'RING_BUFFER_SCHEDULER_MONITOR') x
ORDER BY record.value('(./Record/@id)[1]', 'int') DESC;

PRINT '=== 3. MEMORY PRESSURE ==='
SELECT 
    available_physical_memory_kb / 1024 AS os_available_mb,
    system_memory_state_desc,
    (SELECT cntr_value FROM sys.dm_os_performance_counters 
     WHERE object_name LIKE '%Buffer Manager%' AND counter_name = 'Page life expectancy') AS ple,
    (SELECT cntr_value FROM sys.dm_os_performance_counters 
     WHERE counter_name = 'Memory Grants Pending') AS grants_pending,
    CASE WHEN available_physical_memory_kb / 1024 < 1024 THEN '🔴 OS MEMORY CRITICAL'
         WHEN (SELECT cntr_value FROM sys.dm_os_performance_counters 
               WHERE counter_name = 'Memory Grants Pending') > 0 THEN '🔴 QUERIES WAITING FOR MEMORY'
         ELSE '🟢 Memory OK' END AS memory_status
FROM sys.dm_os_sys_memory;

PRINT '=== 4. TOP WAITS (RIGHT NOW) ==='
SELECT TOP 5 wait_type, waiting_tasks_count, wait_time_ms / 1000 AS wait_sec,
    wait_time_ms * 100.0 / SUM(wait_time_ms) OVER() AS pct
FROM sys.dm_os_wait_stats
WHERE wait_type NOT IN ('CLR_SEMAPHORE','LAZYWRITER_SLEEP','RESOURCE_QUEUE','SLEEP_TASK',
    'SLEEP_SYSTEMTASK','SQLTRACE_BUFFER_FLUSH','WAITFOR','LOGMGR_QUEUE','CHECKPOINT_QUEUE',
    'REQUEST_FOR_DEADLOCK_SEARCH','XE_TIMER_EVENT','BROKER_TO_FLUSH','BROKER_TASK_STOP',
    'DISPATCHER_QUEUE_SEMAPHORE','FT_IFTS_SCHEDULER_IDLE_WAIT','XE_DISPATCHER_WAIT',
    'XE_DISPATCHER_JOIN','DIRTY_PAGE_POLL')
AND waiting_tasks_count > 0
ORDER BY wait_time_ms DESC;

PRINT '=== 5. ACTIVE BLOCKING ==='
SELECT r.session_id AS blocked, r.blocking_session_id AS blocker,
    r.wait_type, r.wait_time / 1000 AS wait_sec,
    DB_NAME(r.database_id) AS db,
    SUBSTRING(t.text, 1, 200) AS blocked_query
FROM sys.dm_exec_requests r
CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t
WHERE r.blocking_session_id > 0
ORDER BY r.wait_time DESC;

PRINT '=== 6. SCHEDULER HEALTH ==='
SELECT 
    MAX(runnable_tasks_count) AS max_runnable,
    MAX(work_queue_count) AS max_work_queue,
    CASE WHEN MAX(work_queue_count) > 0 THEN '🔴 THREAD EXHAUSTION'
         WHEN MAX(runnable_tasks_count) > 10 THEN '🟡 CPU PRESSURE'
         ELSE '🟢 Schedulers OK' END AS scheduler_status
FROM sys.dm_os_schedulers
WHERE status = 'VISIBLE ONLINE' AND parent_node_id < 64;
