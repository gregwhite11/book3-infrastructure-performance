# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 13: PowerShell-Based Health Check Framework
# Section: The Framework Skeleton
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# SqlInfraHealthCheck Module - Framework skeleton
# Save as: SqlInfraHealthCheck.psm1

function Invoke-SqlHealthCheck {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [string[]]$ServerList,
        
        [ValidateSet('Quick','Standard','Full')]
        [string]$CheckLevel = 'Standard',
        
        [string]$OutputPath = "C:\DBA\HealthReports",
        [switch]$SendEmail,
        [string]$EmailTo
    )
    
    $timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
    $allResults = [System.Collections.Concurrent.ConcurrentBag[object]]::new()
    
    # Parallel execution across servers
    $ServerList | ForEach-Object -Parallel {
        $server = $_
        $results = $using:allResults
        
        try {
            # Run diagnostic modules
            $checks = @()
            
            # Module 1: sp_configure audit (Ch 3-7)
            $configResults = Invoke-Sqlcmd -ServerInstance $server -Query @"
                SELECT @@SERVERNAME AS ServerName, 'Memory' AS Category,
                    'max server memory' AS CheckName,
                    CAST(c.value_in_use AS NVARCHAR(50)) + ' MB' AS CurrentValue,
                    CASE WHEN c.value_in_use > 2000000 THEN 'R'
                         WHEN c.value_in_use > (i.physical_memory_kb / 1024 * 0.95) THEN 'Y'
                         ELSE 'G' END AS Grade
                FROM sys.configurations c CROSS JOIN sys.dm_os_sys_info i
                WHERE c.name = 'max server memory (MB)'
                UNION ALL
                SELECT @@SERVERNAME, 'CPU', 'MAXDOP',
                    CAST(value_in_use AS NVARCHAR(50)),
                    CASE WHEN value_in_use = 0 THEN 'R' ELSE 'G' END
                FROM sys.configurations WHERE name = 'max degree of parallelism'
                UNION ALL
                SELECT @@SERVERNAME, 'CPU', 'Cost Threshold',
                    CAST(value_in_use AS NVARCHAR(50)),
                    CASE WHEN value_in_use <= 5 THEN 'R' 
                         WHEN value_in_use < 25 THEN 'Y' ELSE 'G' END
                FROM sys.configurations WHERE name = 'cost threshold for parallelism'
                UNION ALL
                SELECT @@SERVERNAME, 'Security', 'DAC',
                    CAST(value_in_use AS NVARCHAR(50)),
                    CASE WHEN value_in_use = 1 THEN 'G' ELSE 'R' END
                FROM sys.configurations WHERE name = 'remote admin connection'
                UNION ALL
                SELECT @@SERVERNAME, 'Storage', 'TempDB Files',
                    CAST(COUNT(*) AS NVARCHAR(10)),
                    CASE WHEN COUNT(*) = 1 THEN 'R'
                         WHEN COUNT(*) < 4 THEN 'Y' ELSE 'G' END
                FROM tempdb.sys.database_files WHERE type = 0
                UNION ALL
                SELECT @@SERVERNAME, 'Memory', 'OS Available MB',
                    CAST(available_physical_memory_kb / 1024 AS NVARCHAR(50)),
                    CASE WHEN available_physical_memory_kb / 1024 < 1024 THEN 'R'
                         WHEN available_physical_memory_kb / 1024 < 4096 THEN 'Y'
                         ELSE 'G' END
                FROM sys.dm_os_sys_memory
"@
            foreach ($row in $configResults) {
                $results.Add([PSCustomObject]@{
                    Server = $row.ServerName; Category = $row.Category
                    Check = $row.CheckName; Value = $row.CurrentValue
                    Grade = $row.Grade
                })
            }
            Write-Host "✓ $server" -ForegroundColor Green
        }
        catch {
            $results.Add([PSCustomObject]@{
                Server = $server; Category = 'Connection'
                Check = 'Connectivity'; Value = $_.Exception.Message
                Grade = 'R'
            })
            Write-Host "✗ $server : $_" -ForegroundColor Red
        }
    } -ThrottleLimit 10
    
    return $allResults.ToArray()
}
