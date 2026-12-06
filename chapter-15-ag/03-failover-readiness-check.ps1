# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 15: Always On Availability Groups — Infrastructure Performance
# Section: Failover Readiness Check
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# AG failover readiness check
param([string]$AGName)

$query = @"
SELECT 
    ag.name, ar.replica_server_name,
    drs.synchronization_state_desc,
    drs.is_failover_ready,
    SUM(drs.log_send_queue_size) AS total_send_queue_kb,
    SUM(drs.redo_queue_size) AS total_redo_queue_kb
FROM sys.dm_hadr_database_replica_states drs
JOIN sys.availability_replicas ar ON drs.replica_id = ar.replica_id
JOIN sys.availability_groups ag ON ar.group_id = ag.group_id
WHERE ag.name = '$AGName'
GROUP BY ag.name, ar.replica_server_name, 
    drs.synchronization_state_desc, drs.is_failover_ready
"@

$results = Invoke-Sqlcmd -Query $query
$results | ForEach-Object {
    $status = if ($_.is_failover_ready -and $_.total_redo_queue_kb -lt 50000) { '✓ READY' } 
              else { '✗ NOT READY' }
    Write-Host "$($_.replica_server_name): $status (Send: $([math]::Round($_.total_send_queue_kb/1024))MB, Redo: $([math]::Round($_.total_redo_queue_kb/1024))MB)"
}
