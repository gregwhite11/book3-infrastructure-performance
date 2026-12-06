# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 8: Operating System Configuration for SQL Server
# Section: Antivirus Exclusions
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# Generate antivirus exclusion list for your SQL Server environment
# Run on each SQL Server and provide output to your security team

$exclusions = @()

# Get all database file paths
$files = Invoke-Sqlcmd -Query @"
    SELECT DISTINCT 
        LEFT(physical_name, LEN(physical_name) - CHARINDEX('\', REVERSE(physical_name))) AS folder_path,
        RIGHT(physical_name, CHARINDEX('.', REVERSE(physical_name))) AS extension
    FROM sys.master_files
    UNION
    SELECT DISTINCT
        LEFT(physical_name, LEN(physical_name) - CHARINDEX('\', REVERSE(physical_name))),
        RIGHT(physical_name, CHARINDEX('.', REVERSE(physical_name)))
    FROM sys.master_files
"@

# Get SQL Server install path
$installPath = (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Microsoft SQL Server\MSSQL*\Setup').SQLBinRoot

# Get backup directory
$backupDir = Invoke-Sqlcmd -Query @"
    SELECT SERVERPROPERTY('InstanceDefaultBackupPath') AS BackupPath
"@

Write-Host "=== ANTIVIRUS EXCLUSIONS ===" -ForegroundColor Cyan
Write-Host "`nFILE EXTENSIONS TO EXCLUDE:" -ForegroundColor Yellow
Write-Host "  .mdf  (Primary data files)"
Write-Host "  .ndf  (Secondary data files)"
Write-Host "  .ldf  (Transaction log files)"
Write-Host "  .bak  (Backup files)"
Write-Host "  .trn  (Transaction log backups)"
Write-Host "  .xel  (Extended Events files)"

Write-Host "`nFOLDER PATHS TO EXCLUDE:" -ForegroundColor Yellow
$files | Select-Object -Unique folder_path | ForEach-Object {
    Write-Host "  $($_.folder_path)"
}
Write-Host "  $($backupDir.BackupPath)  (Default backup directory)"
Write-Host "  $installPath  (SQL Server binaries)"

Write-Host "`nPROCESSES TO EXCLUDE:" -ForegroundColor Yellow
Write-Host "  sqlservr.exe"
Write-Host "  sqlagent.exe"
Write-Host "  sqlceip.exe"
Write-Host "  SQLPS.exe"
