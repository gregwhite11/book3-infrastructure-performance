# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 20: Putting It All Together — The Complete Server Assessment
# Section: The Master Assessment Script
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# Complete server assessment — orchestrates all diagnostic modules
function Invoke-CompleteSqlAssessment {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string]$ServerInstance,
        [string]$OutputPath = "C:\DBA\Assessments"
    )
    
    $timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $serverClean = $ServerInstance -replace '\\', '_'
    
    Write-Host "Starting assessment of $ServerInstance" -ForegroundColor Cyan
    $allFindings = @()
    
    # Phase 3-6: All diagnostic queries in one comprehensive execution
    $diagnosticQuery = @"
-- SECTION 1: Server Identity
SELECT 'Identity' AS Section, 'Server' AS Metric, @@SERVERNAME AS Value
UNION ALL SELECT 'Identity', 'Version', CAST(SERVERPROPERTY('ProductVersion') AS NVARCHAR(50))
UNION ALL SELECT 'Identity', 'Edition', CAST(SERVERPROPERTY('Edition') AS NVARCHAR(100))
UNION ALL SELECT 'Identity', 'Platform', 
    (SELECT virtual_machine_type_desc FROM sys.dm_os_sys_info)
UNION ALL SELECT 'Identity', 'CPUs', 
    CAST((SELECT cpu_count FROM sys.dm_os_sys_info) AS NVARCHAR(10))
UNION ALL SELECT 'Identity', 'RAM_GB', 
    CAST((SELECT physical_memory_kb/1024/1024 FROM sys.dm_os_sys_info) AS NVARCHAR(10));

-- SECTION 2: Critical Configuration Checks
SELECT 'Config' AS Section, 'max server memory' AS Metric,
    CAST(value_in_use AS NVARCHAR(50)) + CASE WHEN value_in_use > 2000000 
    THEN ' [🔴 DEFAULT - UNCONFIGURED]' ELSE ' [🟢]' END AS Value
FROM sys.configurations WHERE name = 'max server memory (MB)'
UNION ALL
SELECT 'Config', 'MAXDOP',
    CAST(value_in_use AS NVARCHAR(50)) + CASE WHEN value_in_use = 0 
    THEN ' [🔴 UNLIMITED]' ELSE ' [🟢]' END
FROM sys.configurations WHERE name = 'max degree of parallelism'
UNION ALL
SELECT 'Config', 'Cost Threshold',
    CAST(value_in_use AS NVARCHAR(50)) + CASE WHEN value_in_use <= 5 
    THEN ' [🔴 DEFAULT]' ELSE ' [🟢]' END
FROM sys.configurations WHERE name = 'cost threshold for parallelism'
UNION ALL
SELECT 'Config', 'Optimize Ad Hoc',
    CAST(value_in_use AS NVARCHAR(50)) + CASE WHEN value_in_use = 0 
    THEN ' [🟡 DISABLED]' ELSE ' [🟢]' END
FROM sys.configurations WHERE name = 'optimize for ad hoc workloads'
UNION ALL
SELECT 'Config', 'DAC',
    CAST(value_in_use AS NVARCHAR(50)) + CASE WHEN value_in_use = 0 
    THEN ' [🔴 DISABLED]' ELSE ' [🟢]' END
FROM sys.configurations WHERE name = 'remote admin connection'
UNION ALL
SELECT 'Config', 'Backup Compression',
    CAST(value_in_use AS NVARCHAR(50)) + CASE WHEN value_in_use = 0 
    THEN ' [🟡 DISABLED]' ELSE ' [🟢]' END
FROM sys.configurations WHERE name = 'backup compression default'
UNION ALL
SELECT 'Config', 'Blocked Process Threshold',
    CAST(value_in_use AS NVARCHAR(50)) + CASE WHEN value_in_use = 0 
    THEN ' [🔴 DISABLED]' ELSE ' [🟢]' END
FROM sys.configurations WHERE name = 'blocked process threshold (s)';

-- SECTION 3: Memory Health
SELECT 'Memory' AS Section, 'OS Available MB' AS Metric,
    CAST(available_physical_memory_kb/1024 AS NVARCHAR(50)) + 
    CASE WHEN available_physical_memory_kb/1024 < 1024 THEN ' [🔴]'
         WHEN available_physical_memory_kb/1024 < 4096 THEN ' [🟡]'
         ELSE ' [🟢]' END
FROM sys.dm_os_sys_memory
UNION ALL
SELECT 'Memory', 'PLE', CAST(cntr_value AS NVARCHAR(50))
FROM sys.dm_os_performance_counters 
WHERE counter_name = 'Page life expectancy' AND object_name LIKE '%Buffer Manager%'
UNION ALL
SELECT 'Memory', 'Memory Grants Pending', 
    CAST(cntr_value AS NVARCHAR(50)) + CASE WHEN cntr_value > 0 THEN ' [🔴]' ELSE ' [🟢]' END
FROM sys.dm_os_performance_counters WHERE counter_name = 'Memory Grants Pending';

-- SECTION 4: TempDB
SELECT 'TempDB' AS Section, 'Data Files' AS Metric,
    CAST(COUNT(*) AS NVARCHAR(10)) + 
    CASE WHEN COUNT(*) = 1 THEN ' [🔴 SINGLE FILE]'
         WHEN COUNT(*) < 4 THEN ' [🟡]' ELSE ' [🟢]' END
FROM tempdb.sys.database_files WHERE type = 0;

-- SECTION 5: Top 5 Waits
SELECT TOP 5 'Waits' AS Section, wait_type AS Metric,
    CAST(wait_time_ms/1000 AS NVARCHAR(50)) + ' sec (' + 
    CAST(CAST(wait_time_ms * 100.0 / NULLIF(SUM(wait_time_ms) OVER(), 0) AS INT) AS NVARCHAR(5)) + '%)' AS Value
FROM sys.dm_os_wait_stats
WHERE wait_type NOT IN ('CLR_SEMAPHORE','LAZYWRITER_SLEEP','RESOURCE_QUEUE',
    'SLEEP_TASK','SLEEP_SYSTEMTASK','SQLTRACE_BUFFER_FLUSH','WAITFOR',
    'LOGMGR_QUEUE','CHECKPOINT_QUEUE','REQUEST_FOR_DEADLOCK_SEARCH',
    'XE_TIMER_EVENT','BROKER_TO_FLUSH','BROKER_TASK_STOP',
    'DISPATCHER_QUEUE_SEMAPHORE','FT_IFTS_SCHEDULER_IDLE_WAIT',
    'XE_DISPATCHER_WAIT','XE_DISPATCHER_JOIN','DIRTY_PAGE_POLL')
AND waiting_tasks_count > 0
ORDER BY wait_time_ms DESC;

-- SECTION 6: Database Compatibility
SELECT 'Database' AS Section, name AS Metric,
    'Compat ' + CAST(compatibility_level AS NVARCHAR(5)) + 
    CASE WHEN compatibility_level < 130 THEN ' [🔴 PRE-2016]'
         WHEN compatibility_level < (SELECT CASE CAST(SERVERPROPERTY('ProductMajorVersion') AS INT)
              WHEN 13 THEN 130 WHEN 14 THEN 140 WHEN 15 THEN 150 WHEN 16 THEN 160 ELSE 130 END)
         THEN ' [🟡 BELOW SERVER]' ELSE ' [🟢]' END +
    ' | QS: ' + CASE WHEN is_query_store_on = 1 THEN 'ON' ELSE 'OFF' END
FROM sys.databases WHERE database_id > 4;
"@
    
    try {
        $results = Invoke-Sqlcmd -ServerInstance $ServerInstance -Query $diagnosticQuery
        
        # Count findings by severity
        $critical = ($results | Where-Object { $_.Value -match '🔴' }).Count
        $warning = ($results | Where-Object { $_.Value -match '🟡' }).Count
        $healthy = ($results | Where-Object { $_.Value -match '🟢' }).Count
        
        Write-Host "`n=== Assessment Summary for $ServerInstance ===" -ForegroundColor Cyan
        Write-Host "🔴 Critical: $critical" -ForegroundColor Red
        Write-Host "🟡 Warning:  $warning" -ForegroundColor Yellow
        Write-Host "🟢 Healthy:  $healthy" -ForegroundColor Green
        
        # Export to JSON
        $assessment = @{
            Server = $ServerInstance
            Timestamp = Get-Date
            Summary = @{ Critical = $critical; Warning = $warning; Healthy = $healthy }
            Findings = $results
        }
        
        $jsonPath = Join-Path $OutputPath "${serverClean}_Assessment_${timestamp}.json"
        $assessment | ConvertTo-Json -Depth 5 | Out-File $jsonPath -Encoding UTF8
        Write-Host "`nFull report saved: $jsonPath" -ForegroundColor Cyan
        
        return $assessment
    }
    catch {
        Write-Host "Failed to assess $ServerInstance : $_" -ForegroundColor Red
    }
}
