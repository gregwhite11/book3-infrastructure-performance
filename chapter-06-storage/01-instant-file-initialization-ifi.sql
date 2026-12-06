-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 6: Storage, TempDB, and I/O Configuration
-- Section: Instant File Initialization (IFI)
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Check if Instant File Initialization is enabled
-- instant_file_initialization_enabled column available in SQL Server 2016+
SELECT 
    servicename,
    instant_file_initialization_enabled,
    CASE 
        WHEN instant_file_initialization_enabled = 'Y' 
        THEN '🟢 IFI enabled. File operations are fast.'
        ELSE '🔴 IFI disabled. Growth events, restores, and creates pay a heavy penalty.'
    END AS assessment
FROM sys.dm_server_services
WHERE servicename LIKE '%SQL Server%'
  AND servicename NOT LIKE '%Agent%';
