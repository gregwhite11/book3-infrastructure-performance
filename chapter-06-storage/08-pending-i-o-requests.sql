-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 6: Storage, TempDB, and I/O Configuration
-- Section: Pending I/O Requests
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Real-time pending I/O monitoring
-- Any rows here represent I/O operations waiting for storage
SELECT 
    DB_NAME(mf.database_id) AS database_name,
    mf.name AS file_name,
    mf.physical_name,
    pio.io_type,
    pio.io_pending_ms_ticks AS pending_ms,
    CASE 
        WHEN pio.io_pending_ms_ticks > 1000 THEN '🔴 I/O pending > 1 second'
        WHEN pio.io_pending_ms_ticks > 100 THEN '🟡 I/O pending > 100ms'
        ELSE '🟢 Normal queue'
    END AS assessment
FROM sys.dm_io_pending_io_requests pio
JOIN sys.dm_io_virtual_file_stats(NULL, NULL) vfs
    ON pio.io_handle = vfs.file_handle
JOIN sys.master_files mf
    ON vfs.database_id = mf.database_id
    AND vfs.file_id = mf.file_id
ORDER BY pio.io_pending_ms_ticks DESC;
