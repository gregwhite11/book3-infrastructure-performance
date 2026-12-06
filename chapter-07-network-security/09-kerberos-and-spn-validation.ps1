# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 7: Network, Security, and Miscellaneous sp_configure Settings
# Section: Kerberos and SPN Validation
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# Validate SPNs for SQL Server service accounts
# Run from a domain-joined machine with RSAT tools

$Servers = @('SQLPROD01', 'SQLPROD02', 'SQLPROD03')

foreach ($Server in $Servers) {
    Write-Host "`n=== $Server ===" -ForegroundColor Cyan
    
    # Check SQL Server authentication type
    $authType = Invoke-Sqlcmd -ServerInstance $Server -Query @"
        SELECT 
            auth_scheme, net_transport, local_tcp_port
        FROM sys.dm_exec_connections 
        WHERE session_id = @@SPID
"@
    
    Write-Host "Auth: $($authType.auth_scheme) | Transport: $($authType.net_transport) | Port: $($authType.local_tcp_port)"
    
    if ($authType.auth_scheme -eq 'NTLM') {
        Write-Host "⚠️  NTLM detected — SPN may be missing or misconfigured" -ForegroundColor Yellow
    } else {
        Write-Host "✓ Kerberos active" -ForegroundColor Green
    }
    
    # List registered SPNs
    $serviceAccount = Invoke-Sqlcmd -ServerInstance $Server -Query @"
        SELECT service_account FROM sys.dm_server_services 
        WHERE servicename LIKE '%SQL Server (%'
"@
    Write-Host "Service account: $($serviceAccount.service_account)"
    
    # Check for SPNs (requires Active Directory module)
    try {
        $spns = setspn -L $serviceAccount.service_account 2>$null
        if ($spns) {
            $spns | Where-Object { $_ -like '*MSSQLSvc*' } | ForEach-Object {
                Write-Host "  SPN: $_" -ForegroundColor Gray
            }
        }
    } catch {
        Write-Host "  Unable to query SPNs (requires AD tools)" -ForegroundColor Yellow
    }
}
