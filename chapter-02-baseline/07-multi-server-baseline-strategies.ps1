# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 2: Establishing Your Baseline
# Section: Multi-Server Baseline Strategies
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# Collect baselines from multiple servers in parallel
# Requires: SqlServer PowerShell module
# Install: Install-Module SqlServer

$Servers = @(
    'SQLPROD01', 'SQLPROD02', 'SQLPROD03',
    'SQLPROD04', 'SQLPROD05', 'SQLPROD06'
    # Add your servers here
)

$CentralServer = 'SQLMGMT01'
$CentralDB = 'DBAToolkit'

$Servers | ForEach-Object -Parallel {
    $server = $_
    try {
        # Execute the baseline capture and return results
        $metrics = Invoke-Sqlcmd -ServerInstance $server -Query @"
            SELECT 
                @@SERVERNAME AS ServerName,
                SYSDATETIME() AS CaptureTime,
                (SELECT cntr_value FROM sys.dm_os_performance_counters 
                 WHERE counter_name = 'Batch Requests/sec') AS BatchRequestsSec,
                (SELECT cntr_value FROM sys.dm_os_performance_counters 
                 WHERE counter_name = 'User Connections') AS UserConnections,
                (SELECT cntr_value FROM sys.dm_os_performance_counters 
                 WHERE object_name LIKE '%Buffer Manager%' 
                   AND counter_name = 'Page life expectancy') AS PLE,
                (SELECT available_physical_memory_kb / 1024 
                 FROM sys.dm_os_sys_memory) AS AvailableMemoryMB
"@
        
        # Write to central server
        $insertQuery = @"
            INSERT INTO dbo.BaselineMetrics_Fleet 
                (ServerName, CaptureTime, BatchRequestsSec, 
                 UserConnections, PageLifeExpectancy, AvailableMemoryMB)
            VALUES 
                ('$($metrics.ServerName)', '$($metrics.CaptureTime)', 
                 $($metrics.BatchRequestsSec), $($metrics.UserConnections),
                 $($metrics.PLE), $($metrics.AvailableMemoryMB))
"@
        Invoke-Sqlcmd -ServerInstance $using:CentralServer `
                      -Database $using:CentralDB `
                      -Query $insertQuery
        
        Write-Host "✓ $server collected" -ForegroundColor Green
    }
    catch {
        Write-Host "✗ $server FAILED: $_" -ForegroundColor Red
    }
} -ThrottleLimit 10
