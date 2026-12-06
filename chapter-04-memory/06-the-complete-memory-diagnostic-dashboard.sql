-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 4: Memory Configuration — The Settings That Make or Break Performance
-- Section: The Complete Memory Diagnostic Dashboard
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Memory diagnostic dashboard — run this when investigating memory issues
-- Section 1: OS-level memory state
SELECT 'OS Memory' AS section,
    total_physical_memory_kb / 1024 AS total_ram_mb,
    available_physical_memory_kb / 1024 AS available_mb,
    total_page_file_kb / 1024 AS total_page_file_mb,
    available_page_file_kb / 1024 AS available_page_file_mb,
    system_memory_state_desc AS os_memory_state
FROM sys.dm_os_sys_memory;

-- Section 2: SQL Server process memory
SELECT 'SQL Process' AS section,
    physical_memory_in_use_kb / 1024 AS sql_physical_mb,
    virtual_address_space_committed_kb / 1024 AS virtual_committed_mb,
    memory_utilization_percentage AS sql_mem_utilization_pct,
    process_physical_memory_low AS under_os_pressure,
    process_virtual_memory_low AS under_virtual_pressure
FROM sys.dm_os_process_memory;

-- Section 3: Top memory clerks (where is the memory?)
SELECT TOP 10 'Memory Clerks' AS section,
    type AS clerk_type,
    SUM(pages_kb) / 1024 AS allocated_mb,
    CAST(100.0 * SUM(pages_kb) / (SELECT SUM(pages_kb) FROM sys.dm_os_memory_clerks) 
         AS DECIMAL(5,1)) AS pct_of_total
FROM sys.dm_os_memory_clerks
GROUP BY type
ORDER BY SUM(pages_kb) DESC;

-- Section 4: Buffer pool contents (what databases are in memory?)
SELECT TOP 10 'Buffer Pool' AS section,
    CASE database_id
        WHEN 32767 THEN 'ResourceDB'
        ELSE DB_NAME(database_id)
    END AS database_name,
    COUNT(*) * 8 / 1024 AS cached_mb,
    CAST(100.0 * COUNT(*) / (SELECT COUNT(*) FROM sys.dm_os_buffer_descriptors) 
         AS DECIMAL(5,1)) AS pct_of_buffer_pool
FROM sys.dm_os_buffer_descriptors
GROUP BY database_id
ORDER BY COUNT(*) DESC;

-- Section 5: Key memory performance counters
SELECT 'Performance Counters' AS section, counter_name, cntr_value
FROM sys.dm_os_performance_counters
WHERE counter_name IN (
    'Page life expectancy',
    'Memory Grants Pending',
    'Target Server Memory (KB)',
    'Total Server Memory (KB)',
    'Database Cache Memory (KB)',
    'Stolen Server Memory (KB)',
    'Free Memory (KB)'
)
AND (object_name LIKE '%Buffer Manager%' OR object_name LIKE '%Memory Manager%');
