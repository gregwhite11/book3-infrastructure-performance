-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 15: Always On Availability Groups — Infrastructure Performance
-- Section: AG Health and Latency Monitoring
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- AG health dashboard — run on the primary replica
SELECT 
    ag.name AS ag_name,
    ar.replica_server_name,
    ar.availability_mode_desc AS sync_mode,
    drs.synchronization_state_desc AS sync_state,
    drs.synchronization_health_desc AS health,
    DB_NAME(drs.database_id) AS database_name,
    -- Queue metrics
    drs.log_send_queue_size AS send_queue_kb,
    drs.redo_queue_size AS redo_queue_kb,
    drs.log_send_rate AS send_rate_kb_sec,
    drs.redo_rate AS redo_rate_kb_sec,
    -- Latency estimates
    CASE WHEN drs.log_send_rate > 0 
         THEN drs.log_send_queue_size / drs.log_send_rate 
         ELSE 0 END AS est_send_catchup_sec,
    CASE WHEN drs.redo_rate > 0 
         THEN drs.redo_queue_size / drs.redo_rate 
         ELSE 0 END AS est_redo_catchup_sec,
    -- Assessment
    CASE 
        WHEN drs.synchronization_state_desc = 'NOT SYNCHRONIZING' THEN '🔴 NOT SYNCHRONIZING'
        WHEN drs.log_send_queue_size > 500000 THEN '🔴 Send queue > 500 MB'
        WHEN drs.redo_queue_size > 500000 THEN '🔴 Redo queue > 500 MB'
        WHEN drs.log_send_queue_size > 100000 THEN '🟡 Send queue > 100 MB'
        WHEN drs.redo_queue_size > 100000 THEN '🟡 Redo queue > 100 MB'
        ELSE '🟢 Healthy'
    END AS assessment
FROM sys.dm_hadr_database_replica_states drs
JOIN sys.availability_replicas ar ON drs.replica_id = ar.replica_id
JOIN sys.availability_groups ag ON ar.group_id = ag.group_id
ORDER BY ag.name, ar.replica_server_name, DB_NAME(drs.database_id);
