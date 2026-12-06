-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 4: Memory Configuration — The Settings That Make or Break Performance
-- Section: Configuration Scorecard: Memory
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scorecard checks for Chapter 4: Memory Configuration

-- Check: max server memory configured?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, RemediationSQL, ChapterRef)
SELECT 
    'Memory', 'max server memory configured',
    CAST(c.value_in_use AS NVARCHAR(50)) + ' MB',
    'Calculated per Table 4.1',
    CASE 
        WHEN c.value_in_use > 2000000 THEN 'R'
        WHEN c.value_in_use > (i.physical_memory_kb / 1024 * 0.95) THEN 'Y'
        ELSE 'G'
    END,
    CASE 
        WHEN c.value_in_use > 2000000 
        THEN 'CRITICAL: max server memory at default. SQL Server can consume all RAM.'
        WHEN c.value_in_use > (i.physical_memory_kb / 1024 * 0.95)
        THEN 'max server memory is set but very high (>95% of RAM). Review OS available memory.'
        ELSE 'max server memory is properly configured.'
    END,
    CASE WHEN c.value_in_use > 2000000 
        THEN 'EXEC sp_configure ''max server memory (MB)'', [CALCULATE_VALUE]; RECONFIGURE;'
    END,
    'Ch04'
FROM sys.configurations c
CROSS JOIN sys.dm_os_sys_info i
WHERE c.name = 'max server memory (MB)';

-- Check: OS memory pressure?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Memory', 'OS Available Memory',
    CAST(available_physical_memory_kb / 1024 AS NVARCHAR(50)) + ' MB',
    '4096+ MB',
    CASE 
        WHEN available_physical_memory_kb / 1024 < 1024 THEN 'R'
        WHEN available_physical_memory_kb / 1024 < 4096 THEN 'Y'
        ELSE 'G'
    END,
    CASE 
        WHEN available_physical_memory_kb / 1024 < 1024 
        THEN 'CRITICAL: OS has less than 1 GB free. Paging likely. Lower max server memory.'
        WHEN available_physical_memory_kb / 1024 < 4096 
        THEN 'OS memory is low. Monitor for paging. Consider lowering max server memory.'
        ELSE 'OS has adequate free memory.'
    END,
    'Ch04'
FROM sys.dm_os_sys_memory;

-- Check: optimize for ad hoc workloads
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, RemediationSQL, ChapterRef)
SELECT 
    'Memory', 'optimize for ad hoc workloads',
    CAST(value_in_use AS NVARCHAR(10)),
    '1',
    CASE WHEN value_in_use = 1 THEN 'G' ELSE 'Y' END,
    CASE WHEN value_in_use = 1 
        THEN 'Enabled. Plan cache waste minimized.'
        ELSE 'Disabled. Single-use plans may be wasting plan cache memory.'
    END,
    CASE WHEN value_in_use = 0 
        THEN 'EXEC sp_configure ''optimize for ad hoc workloads'', 1; RECONFIGURE;'
    END,
    'Ch04'
FROM sys.configurations WHERE name = 'optimize for ad hoc workloads';

-- Check: Lock Pages in Memory
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Memory', 'Lock Pages in Memory',
    sql_memory_model_desc,
    'LOCK_PAGES',
    CASE 
        WHEN sql_memory_model_desc IN ('LOCK_PAGES', 'LARGE_PAGES') THEN 'G'
        ELSE 'Y'
    END,
    CASE 
        WHEN sql_memory_model_desc IN ('LOCK_PAGES', 'LARGE_PAGES')
        THEN 'LPIM enabled. Buffer pool protected from OS paging.'
        ELSE 'LPIM not enabled. OS can page SQL Server memory under pressure. Enable on dedicated SQL Servers.'
    END,
    'Ch04'
FROM sys.dm_os_sys_info;

-- Check: Memory Grants Pending
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Memory', 'Memory Grants Pending',
    CAST(cntr_value AS NVARCHAR(50)),
    '0',
    CASE 
        WHEN cntr_value > 0 THEN 'R'
        ELSE 'G'
    END,
    CASE 
        WHEN cntr_value > 0 
        THEN 'CRITICAL: ' + CAST(cntr_value AS NVARCHAR(10)) + ' queries waiting for memory grants RIGHT NOW.'
        ELSE 'No queries waiting for memory grants.'
    END,
    'Ch04'
FROM sys.dm_os_performance_counters
WHERE counter_name = 'Memory Grants Pending';
