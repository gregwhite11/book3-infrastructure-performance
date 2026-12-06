-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 6: Storage, TempDB, and I/O Configuration
-- Section: The Allocation Contention Problem
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Detect TempDB allocation contention RIGHT NOW
-- PAGELATCH_UP waits on database_id 2 (TempDB) are the signature
SELECT 
    session_id,
    wait_type,
    wait_duration_ms,
    resource_description,
    CASE 
        WHEN resource_description LIKE '2:1:1' THEN '🔴 PFS page 1 contention'
        WHEN resource_description LIKE '2:1:3' THEN '🔴 SGAM page contention'
        WHEN resource_description LIKE '2:1:6' THEN '🔴 DCM page contention'
        WHEN resource_description LIKE '2:%:1' THEN '🟡 PFS page contention'
        WHEN resource_description LIKE '2:%:3' THEN '🟡 SGAM page contention'
        ELSE 'Other TempDB latch wait'
    END AS contention_type
FROM sys.dm_os_waiting_tasks
WHERE wait_type LIKE 'PAGELATCH%'
  AND resource_description LIKE '2:%'
ORDER BY wait_duration_ms DESC;
