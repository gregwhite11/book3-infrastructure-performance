-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 6: Storage, TempDB, and I/O Configuration
-- Section: Backup Compression
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Check backup compression and compare sizes
SELECT 
    (SELECT value_in_use FROM sys.configurations 
     WHERE name = 'backup compression default') AS compression_default,
    bs.database_name,
    bs.type AS backup_type,
    bs.backup_size / 1024 / 1024 AS uncompressed_mb,
    bs.compressed_backup_size / 1024 / 1024 AS compressed_mb,
    CAST(100.0 * (1 - (bs.compressed_backup_size * 1.0 / NULLIF(bs.backup_size, 0))) 
         AS DECIMAL(5,1)) AS compression_pct,
    DATEDIFF(SECOND, bs.backup_start_date, bs.backup_finish_date) AS duration_seconds
FROM msdb.dbo.backupset bs
WHERE bs.backup_finish_date >= DATEADD(DAY, -7, GETDATE())
ORDER BY bs.backup_finish_date DESC;
