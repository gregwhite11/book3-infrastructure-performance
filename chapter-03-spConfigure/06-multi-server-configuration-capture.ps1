# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 3: sp_configure — Understanding the Engine Room
# Section: Multi-Server Configuration Capture
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# Capture sp_configure from all servers and store centrally
# Run weekly from a management server via scheduled task

$Servers = Get-Content "C:\DBA\ServerList.txt"
$CentralServer = 'SQLMGMT01'
$CentralDB = 'DBAToolkit'

foreach ($Server in $Servers) {
    try {
        $config = Invoke-Sqlcmd -ServerInstance $Server -Query @"
            SELECT 
                @@SERVERNAME AS ServerName,
                SYSDATETIME() AS CaptureTime,
                name AS SettingName,
                CAST(value AS BIGINT) AS ConfiguredValue,
                CAST(value_in_use AS BIGINT) AS RunningValue,
                is_dynamic AS IsDynamic
            FROM sys.configurations
"@
        # Write to central table
        foreach ($row in $config) {
            $insert = @"
                INSERT INTO dbo.ConfigurationSnapshots_Fleet
                    (ServerName, SnapshotDate, SettingName, 
                     ConfiguredValue, RunningValue, IsDynamic)
                VALUES 
                    ('$($row.ServerName)', '$($row.CaptureTime)',
                     '$($row.SettingName)', $($row.ConfiguredValue),
                     $($row.RunningValue), $($row.IsDynamic))
"@
            Invoke-Sqlcmd -ServerInstance $CentralServer `
                          -Database $CentralDB -Query $insert
        }
        Write-Host "✓ $Server - $($config.Count) settings captured" -ForegroundColor Green
    }
    catch {
        Write-Host "✗ $Server FAILED: $_" -ForegroundColor Red
    }
}
