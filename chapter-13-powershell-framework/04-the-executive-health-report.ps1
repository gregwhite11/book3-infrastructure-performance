# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 13: PowerShell-Based Health Check Framework
# Section: The Executive Health Report
# As printed in the book. Read it and test it on a non-production server before you rely on it.

$servers = @('SQLPROD01','SQLPROD02','SQLPROD03')
$results = Invoke-SqlHealthCheck -ServerList $servers -CheckLevel Standard
$report = New-SqlHealthReport -Results $results -OutputPath "C:\DBA\Reports"
Start-Process $report  # Opens in browser
