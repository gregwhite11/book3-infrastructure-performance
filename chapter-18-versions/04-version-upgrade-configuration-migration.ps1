# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 18: SQL Server 2016 Through 2022 — Version-Specific Configuration
# Section: Version Upgrade Configuration Migration
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# Pre-upgrade configuration capture
# Run this BEFORE upgrading to preserve current state
param([string]$ServerInstance, [string]$OutputPath = "C:\DBA\UpgradeCapture")

$timestamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$outputFile = Join-Path $OutputPath "${ServerInstance}_PreUpgrade_${timestamp}.json"

$capture = @{
    Server = $ServerInstance
    CaptureTime = Get-Date
    Version = (Invoke-Sqlcmd -ServerInstance $ServerInstance -Query "SELECT @@VERSION AS ver").ver
    SpConfigure = Invoke-Sqlcmd -ServerInstance $ServerInstance -Query @"
        SELECT name, value_in_use FROM sys.configurations ORDER BY name
"@
    DatabaseSettings = Invoke-Sqlcmd -ServerInstance $ServerInstance -Query @"
        SELECT name, compatibility_level, is_auto_create_stats_on, 
               is_auto_update_stats_on, is_query_store_on, recovery_model_desc
        FROM sys.databases WHERE database_id > 4
"@
    TraceFlags = Invoke-Sqlcmd -ServerInstance $ServerInstance -Query "DBCC TRACESTATUS(-1)"
}

$capture | ConvertTo-Json -Depth 5 | Out-File $outputFile -Encoding UTF8
Write-Host "Pre-upgrade capture saved to: $outputFile"
