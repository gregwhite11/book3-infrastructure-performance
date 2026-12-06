-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 11: Performance Counters and DMV Diagnostics
-- Section: The Performance Counter Dashboard
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Complete performance counter dashboard
-- Run this for an instant health snapshot
SELECT 
    counter_category,
    counter_name,
    cntr_value,
    CASE 
        WHEN counter_name = 'Page life expectancy' AND cntr_value < 300 
        THEN '🔴 Low PLE — check against YOUR baseline'
        WHEN counter_name = 'Memory Grants Pending' AND cntr_value > 0 
        THEN '🔴 Queries waiting for memory'
        WHEN counter_name = 'Processes blocked' AND cntr_value > 0 
        THEN '🟡 Active blocking detected'
        WHEN counter_name = 'Number of Deadlocks/sec' AND cntr_value > 0 
        THEN '🟡 Deadlocks have occurred'
        WHEN counter_name = 'Forwarded Records/sec' AND cntr_value > 100 
        THEN '🟡 Heap forwarding — consider clustered index'
        ELSE '🟢'
    END AS assessment
FROM (
    SELECT 'Buffer Manager' AS counter_category, counter_name, cntr_value
    FROM sys.dm_os_performance_counters
    WHERE object_name LIKE '%Buffer Manager%'
      AND counter_name IN ('Page life expectancy', 'Page reads/sec', 
                           'Page writes/sec', 'Checkpoint pages/sec')
    UNION ALL
    SELECT 'SQL Statistics', counter_name, cntr_value
    FROM sys.dm_os_performance_counters
    WHERE object_name LIKE '%SQL Statistics%'
      AND counter_name IN ('Batch Requests/sec', 'SQL Compilations/sec', 
                           'SQL Re-Compilations/sec')
    UNION ALL
    SELECT 'Memory Manager', counter_name, cntr_value
    FROM sys.dm_os_performance_counters
    WHERE object_name LIKE '%Memory Manager%'
      AND counter_name IN ('Total Server Memory (KB)', 'Target Server Memory (KB)', 
                           'Memory Grants Pending')
    UNION ALL
    SELECT 'Access Methods', counter_name, cntr_value
    FROM sys.dm_os_performance_counters
    WHERE object_name LIKE '%Access Methods%'
      AND counter_name IN ('Full Scans/sec', 'Index Searches/sec', 
                           'Forwarded Records/sec')
    UNION ALL
    SELECT 'General', counter_name, cntr_value
    FROM sys.dm_os_performance_counters
    WHERE counter_name IN ('User Connections', 'Processes blocked', 
                           'Number of Deadlocks/sec')
) counters
ORDER BY counter_category, counter_name;
