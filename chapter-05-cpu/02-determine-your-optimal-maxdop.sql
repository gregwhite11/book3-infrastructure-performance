-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 5: CPU and Parallelism Configuration
-- Section: Determine Your Optimal MAXDOP
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Analyze your hardware and recommend MAXDOP
SELECT 
    cpu_count AS logical_processors,
    hyperthread_ratio,
    cpu_count / hyperthread_ratio AS physical_cores,
    -- NUMA configuration
    (SELECT COUNT(DISTINCT parent_node_id) 
     FROM sys.dm_os_schedulers 
     WHERE status = 'VISIBLE ONLINE' AND parent_node_id < 64) AS numa_nodes,
    -- Cores per NUMA node
    (SELECT COUNT(*) 
     FROM sys.dm_os_schedulers 
     WHERE status = 'VISIBLE ONLINE' AND parent_node_id < 64) /
    NULLIF((SELECT COUNT(DISTINCT parent_node_id) 
            FROM sys.dm_os_schedulers 
            WHERE status = 'VISIBLE ONLINE' AND parent_node_id < 64), 0) 
        AS cores_per_numa,
    -- Current setting
    (SELECT CAST(value_in_use AS INT) FROM sys.configurations 
     WHERE name = 'max degree of parallelism') AS current_maxdop,
    -- Recommendation
    CASE 
        WHEN (SELECT CAST(value_in_use AS INT) FROM sys.configurations 
              WHERE name = 'max degree of parallelism') = 0
        THEN '🔴 MAXDOP at 0 (unlimited) — set to recommended value below'
        ELSE '🟢 MAXDOP is configured'
    END AS assessment,
    -- Recommended value (Microsoft guidelines)
    CASE 
        WHEN (SELECT COUNT(DISTINCT parent_node_id) 
              FROM sys.dm_os_schedulers 
              WHERE status = 'VISIBLE ONLINE' AND parent_node_id < 64) = 1
        THEN -- Single NUMA node
            CASE 
                WHEN cpu_count <= 8 THEN cpu_count
                ELSE 8
            END
        ELSE -- Multiple NUMA nodes
            CASE 
                WHEN cpu_count / NULLIF((SELECT COUNT(DISTINCT parent_node_id) 
                     FROM sys.dm_os_schedulers 
                     WHERE status = 'VISIBLE ONLINE' AND parent_node_id < 64), 0) <= 16
                THEN cpu_count / NULLIF((SELECT COUNT(DISTINCT parent_node_id) 
                     FROM sys.dm_os_schedulers 
                     WHERE status = 'VISIBLE ONLINE' AND parent_node_id < 64), 0)
                ELSE cpu_count / NULLIF((SELECT COUNT(DISTINCT parent_node_id) 
                     FROM sys.dm_os_schedulers 
                     WHERE status = 'VISIBLE ONLINE' AND parent_node_id < 64), 0) / 2
            END
    END AS recommended_maxdop
FROM sys.dm_os_sys_info;
