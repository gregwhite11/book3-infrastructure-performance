-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 6: Storage, TempDB, and I/O Configuration
-- Section: Configuration Scorecard: Storage & I/O
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scorecard checks for Chapter 6: Storage & I/O

-- Check: Instant File Initialization
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Storage', 'Instant File Initialization',
    instant_file_initialization_enabled,
    'Y',
    CASE WHEN instant_file_initialization_enabled = 'Y' THEN 'G' ELSE 'R' END,
    CASE WHEN instant_file_initialization_enabled = 'Y'
        THEN 'IFI enabled. Data file operations are fast.'
        ELSE 'IFI disabled. Growth, restore, and create operations are slow.'
    END,
    'Ch06'
FROM sys.dm_server_services
WHERE servicename LIKE '%SQL Server (%';

-- Check: TempDB file count
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Storage', 'TempDB Data File Count',
    CAST(COUNT(*) AS NVARCHAR(10)) + ' files',
    CASE WHEN (SELECT cpu_count FROM sys.dm_os_sys_info) <= 8
         THEN CAST((SELECT cpu_count FROM sys.dm_os_sys_info) AS NVARCHAR(10)) + ' files'
         ELSE '8 files' END,
    CASE 
        WHEN COUNT(*) = 1 THEN 'R'
        WHEN COUNT(*) < CASE WHEN (SELECT cpu_count FROM sys.dm_os_sys_info) <= 8
                             THEN (SELECT cpu_count FROM sys.dm_os_sys_info) ELSE 8 END
        THEN 'Y'
        ELSE 'G'
    END,
    CASE 
        WHEN COUNT(*) = 1 THEN 'CRITICAL: Single TempDB file. Allocation contention guaranteed on busy servers.'
        WHEN COUNT(*) < 4 THEN 'Below recommended. Add files to match core count (up to 8).'
        ELSE 'TempDB file count is appropriate.'
    END,
    'Ch06'
FROM tempdb.sys.database_files WHERE type = 0;

-- Check: TempDB file size uniformity
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Storage', 'TempDB File Size Uniformity',
    CAST(MIN(size * 8 / 1024) AS NVARCHAR(20)) + ' - ' + CAST(MAX(size * 8 / 1024) AS NVARCHAR(20)) + ' MB',
    'All files equal',
    CASE WHEN MIN(size) = MAX(size) THEN 'G' ELSE 'R' END,
    CASE WHEN MIN(size) = MAX(size)
        THEN 'All TempDB data files are equal size. Proportional fill is balanced.'
        ELSE 'TempDB files are different sizes. Proportional fill is imbalanced.'
    END,
    'Ch06'
FROM tempdb.sys.database_files WHERE type = 0;

-- Check: Data file read latency
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Storage', 'Data File Read Latency (Worst)',
    CAST(MAX(CASE WHEN num_of_reads = 0 THEN 0
                  ELSE io_stall_read_ms * 1.0 / num_of_reads END) AS NVARCHAR(20)) + ' ms',
    'Under 10 ms',
    CASE 
        WHEN MAX(CASE WHEN num_of_reads = 0 THEN 0
                      ELSE io_stall_read_ms * 1.0 / num_of_reads END) > 20 THEN 'R'
        WHEN MAX(CASE WHEN num_of_reads = 0 THEN 0
                      ELSE io_stall_read_ms * 1.0 / num_of_reads END) > 10 THEN 'Y'
        ELSE 'G'
    END,
    CASE 
        WHEN MAX(CASE WHEN num_of_reads = 0 THEN 0
                      ELSE io_stall_read_ms * 1.0 / num_of_reads END) > 20
        THEN 'Data file read latency exceeds 20ms. Storage subsystem investigation required.'
        WHEN MAX(CASE WHEN num_of_reads = 0 THEN 0
                      ELSE io_stall_read_ms * 1.0 / num_of_reads END) > 10
        THEN 'Data file read latency exceeds 10ms target. Monitor trend.'
        ELSE 'Data file read latency within targets.'
    END,
    'Ch06'
FROM sys.dm_io_virtual_file_stats(NULL, NULL) vfs
JOIN sys.master_files mf ON vfs.database_id = mf.database_id AND vfs.file_id = mf.file_id
WHERE mf.type = 0 AND mf.database_id > 4;

-- Check: Backup compression
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, RemediationSQL, ChapterRef)
SELECT 
    'Storage', 'backup compression default',
    CAST(value_in_use AS NVARCHAR(10)),
    '1',
    CASE WHEN value_in_use = 1 THEN 'G' ELSE 'Y' END,
    CASE WHEN value_in_use = 1
        THEN 'Backup compression enabled. Backups are smaller and faster.'
        ELSE 'Backup compression disabled. Backups are larger and slower than necessary.'
    END,
    CASE WHEN value_in_use = 0
        THEN 'EXEC sp_configure ''backup compression default'', 1; RECONFIGURE;'
    END,
    'Ch06'
FROM sys.configurations WHERE name = 'backup compression default';
