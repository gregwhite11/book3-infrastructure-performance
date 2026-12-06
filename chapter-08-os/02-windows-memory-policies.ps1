# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 8: Operating System Configuration for SQL Server
# Section: Windows Memory Policies
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# Comprehensive Windows policy audit for SQL Server
# Checks all three critical policies

$Policies = @{
    'SeManageVolumePrivilege' = 'Perform volume maintenance tasks (IFI)'
    'SeLockMemoryPrivilege'   = 'Lock pages in memory (LPIM)'
    'SeIncreaseQuotaPrivilege' = 'Adjust memory quotas for a process'
}

# Get SQL Server service account
$svcAccount = (Get-WmiObject Win32_Service -Filter "Name='MSSQLSERVER'").StartName
Write-Host "SQL Server service account: $svcAccount" -ForegroundColor Cyan

# Export current security policy
secedit /export /cfg "$env:TEMP\secpol.cfg" /quiet

$policyContent = Get-Content "$env:TEMP\secpol.cfg"

foreach ($policy in $Policies.GetEnumerator()) {
    $line = $policyContent | Where-Object { $_ -match $policy.Key }
    if ($line -match $svcAccount -or $line -match 'S-1-5-') {
        Write-Host "🟢 $($policy.Value): Assigned" -ForegroundColor Green
    } else {
        Write-Host "🔴 $($policy.Value): NOT assigned to $svcAccount" -ForegroundColor Red
    }
}

Remove-Item "$env:TEMP\secpol.cfg" -Force
