-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 5: CPU and Parallelism Configuration
-- Section: Scheduler Health and Worker Threads
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scheduler health diagnostic
-- Look for overloaded schedulers and potential thread exhaustion
SELECT 
    scheduler_id,
    parent_node_id AS numa_node,
    current_tasks_count AS active_tasks,
    runnable_tasks_count AS waiting_for_cpu,
    current_workers_count AS workers_in_use,
    active_workers_count AS actively_running,
    work_queue_count AS requests_waiting_for_worker,
    CASE 
        WHEN runnable_tasks_count > 10 
        THEN '🔴 CPU pressure: ' + CAST(runnable_tasks_count AS VARCHAR) + ' tasks waiting'
        WHEN runnable_tasks_count > 3 
        THEN '🟡 Moderate CPU queue'
        ELSE '🟢 Healthy'
    END AS cpu_assessment,
    CASE 
        WHEN work_queue_count > 0 
        THEN '🔴 THREAD EXHAUSTION: Requests waiting for worker threads!'
        ELSE '🟢 Workers available'
    END AS worker_assessment
FROM sys.dm_os_schedulers
WHERE status = 'VISIBLE ONLINE'
    AND parent_node_id < 64
ORDER BY parent_node_id, scheduler_id;
