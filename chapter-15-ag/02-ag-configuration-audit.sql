-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 15: Always On Availability Groups — Infrastructure Performance
-- Section: AG Configuration Audit
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- AG-specific configuration tuning audit
SELECT 
    ag.name AS ag_name,
    ar.replica_server_name,
    ar.availability_mode_desc,
    ar.failover_mode_desc,
    ar.session_timeout AS session_timeout_sec,
    ar.primary_role_allow_connections_desc,
    ar.secondary_role_allow_connections_desc,
    CASE WHEN ar.session_timeout < 10 THEN '🟡 Low timeout — risk of false failover'
         WHEN ar.session_timeout > 30 THEN '🟡 High timeout — slow failure detection'
         ELSE '🟢 Standard' END AS timeout_assessment,
    CASE WHEN ar.secondary_role_allow_connections_desc = 'ALL'
         THEN '📌 Readable secondary active — monitor version store TempDB impact'
         ELSE '🟢 Secondary not accepting connections' END AS readable_note
FROM sys.availability_replicas ar
JOIN sys.availability_groups ag ON ar.group_id = ag.group_id
ORDER BY ag.name, ar.replica_server_name;
