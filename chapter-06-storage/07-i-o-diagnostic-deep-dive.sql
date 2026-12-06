-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 6: Storage, TempDB, and I/O Configuration
-- Section: I/O Diagnostic Deep Dive
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Complete I/O latency report by database and file type
-- This is the most important storage diagnostic query in the book
SELECT 
    DB_NAME(vfs.database_id) AS database_name,
    mf.name AS file_name,
    mf.type_desc AS file_type,
    mf.physical_name,
    vfs.num_of_reads AS total_reads,
    vfs.num_of_writes AS total_writes,
    -- Read latency
    CASE WHEN vfs.num_of_reads = 0 THEN 0
         ELSE CAST(vfs.io_stall_read_ms AS DECIMAL(12,2)) / vfs.num_of_reads
    END AS avg_read_latency_ms,
    -- Write latency
    CASE WHEN vfs.num_of_writes = 0 THEN 0
         ELSE CAST(vfs.io_stall_write_ms AS DECIMAL(12,2)) / vfs.num_of_writes
    END AS avg_write_latency_ms,
    -- Throughput
    vfs.num_of_bytes_read / 1024 / 1024 AS total_read_mb,
    vfs.num_of_bytes_written / 1024 / 1024 AS total_write_mb,
    -- Assessment
    CASE 
        WHEN mf.type = 0 AND  -- Data file
             CASE WHEN vfs.num_of_reads = 0 THEN 0
                  ELSE vfs.io_stall_read_ms * 1.0 / vfs.num_of_reads END > 20
        THEN '🔴 Read latency > 20ms'
        WHEN mf.type = 0 AND 
             CASE WHEN vfs.num_of_reads = 0 THEN 0
                  ELSE vfs.io_stall_read_ms * 1.0 / vfs.num_of_reads END > 10
        THEN '🟡 Read latency > 10ms'
        WHEN mf.type = 1 AND  -- Log file
             CASE WHEN vfs.num_of_writes = 0 THEN 0
                  ELSE vfs.io_stall_write_ms * 1.0 / vfs.num_of_writes END > 5
        THEN '🔴 Log write latency > 5ms'
        WHEN mf.type = 1 AND 
             CASE WHEN vfs.num_of_writes = 0 THEN 0
                  ELSE vfs.io_stall_write_ms * 1.0 / vfs.num_of_writes END > 3
        THEN '🟡 Log write latency > 3ms'
        ELSE '🟢 Within targets'
    END AS latency_assessment
FROM sys.dm_io_virtual_file_stats(NULL, NULL) vfs
JOIN sys.master_files mf 
    ON vfs.database_id = mf.database_id 
    AND vfs.file_id = mf.file_id
WHERE DB_NAME(vfs.database_id) IS NOT NULL
ORDER BY 
    (vfs.io_stall_read_ms + vfs.io_stall_write_ms) DESC;
