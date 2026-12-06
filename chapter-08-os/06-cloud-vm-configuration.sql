-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 8: Operating System Configuration for SQL Server
-- Section: Cloud VM Configuration
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Cloud-aware configuration check
-- Detects Azure/AWS and provides relevant recommendations
SELECT 
    CASE 
        WHEN SERVERPROPERTY('EngineEdition') = 8 THEN 'Azure SQL Managed Instance'
        WHEN @@VERSION LIKE '%Azure%' THEN 'Azure SQL Database'
        WHEN (SELECT virtual_machine_type_desc FROM sys.dm_os_sys_info) = 'HYPERVISOR'
        THEN 'VM (Cloud or On-Premises)'
        ELSE 'Physical or Unknown'
    END AS platform,
    (SELECT cpu_count FROM sys.dm_os_sys_info) AS vcpus,
    (SELECT physical_memory_kb / 1024 / 1024 FROM sys.dm_os_sys_info) AS ram_gb,
    -- Check if max server memory is appropriate for cloud VM size
    (SELECT value_in_use FROM sys.configurations 
     WHERE name = 'max server memory (MB)') AS max_mem_mb,
    -- I/O latency snapshot for cloud storage assessment
    (SELECT MAX(CASE WHEN num_of_reads = 0 THEN 0 
                     ELSE io_stall_read_ms * 1.0 / num_of_reads END)
     FROM sys.dm_io_virtual_file_stats(NULL, NULL) vfs
     JOIN sys.master_files mf ON vfs.database_id = mf.database_id 
       AND vfs.file_id = mf.file_id
     WHERE mf.type = 0 AND mf.database_id > 4) AS worst_data_read_latency_ms;
