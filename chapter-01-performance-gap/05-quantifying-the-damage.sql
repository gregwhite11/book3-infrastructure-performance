-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 1: The Infrastructure Performance Gap
-- Section: Quantifying the Damage
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Check for TempDB allocation contention right now
SELECT 
    session_id,
    wait_type,
    wait_duration_ms,
    resource_description,
    CASE 
        WHEN resource_description LIKE '2:%:1' THEN 'PFS page contention'
        WHEN resource_description LIKE '2:%:3' THEN 'SGAM page contention'
        WHEN resource_description LIKE '2:%:6' THEN 'DCM page contention'
        ELSE 'Other allocation page'
    END AS contention_type
FROM sys.dm_os_waiting_tasks
WHERE wait_type LIKE 'PAGELATCH%'
    AND resource_description LIKE '2:%'
ORDER BY wait_duration_ms DESC;
