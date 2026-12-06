-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 8: Operating System Configuration for SQL Server
-- Section: Configuration Scorecard: OS Configuration
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scorecard checks for Chapter 8: OS Configuration

-- Check: Power plan
-- (Requires xp_cmdshell or PowerShell — use result from earlier audit)
-- Placeholder check using CPU frequency indicator
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'OS', 'Power Plan Assessment',
    CASE WHEN cpu_count > 0 THEN 'Verify via powercfg /getactivescheme' END,
    'High Performance',
    'Y',  -- Yellow until verified externally
    'Power plan must be verified at the OS level. Run powercfg /getactivescheme and confirm High Performance.',
    'Ch08';

-- Check: VM memory pressure (detects ballooning)
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'OS', 'VM Memory Pressure',
    CASE WHEN process_physical_memory_low = 1 THEN 'Under pressure' ELSE 'Stable' END,
    'Stable (no pressure)',
    CASE WHEN process_physical_memory_low = 1 THEN 'R' ELSE 'G' END,
    CASE WHEN process_physical_memory_low = 1 
        THEN 'OS is signaling memory pressure to SQL Server. Possible VM ballooning or insufficient max server memory.'
        ELSE 'No OS-level memory pressure detected.'
    END,
    'Ch08'
FROM sys.dm_os_process_memory;

-- Check: Virtual machine type
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'OS', 'Platform Type',
    virtual_machine_type_desc,
    'N/A (informational)',
    CASE WHEN virtual_machine_type_desc = 'NONE' THEN 'G' ELSE 'Y' END,
    CASE WHEN virtual_machine_type_desc = 'NONE' 
        THEN 'Physical server. No VM overhead.'
        ELSE 'Virtual machine. Verify VM checklist: memory reservation, vCPU ratio, vNUMA, storage provisioning.'
    END,
    'Ch08'
FROM sys.dm_os_sys_info;
