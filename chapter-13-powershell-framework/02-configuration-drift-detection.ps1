# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 13: PowerShell-Based Health Check Framework
# Section: Configuration Drift Detection
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# Compare all servers against a gold standard
function Compare-SqlConfiguration {
    [CmdletBinding()]
    param(
        [string[]]$ServerList,
        [hashtable]$GoldStandard
    )
    
    # Default gold standard if not provided
    if (-not $GoldStandard) {
        $GoldStandard = @{
            'max degree of parallelism' = @{ Value = 4; Operator = 'eq' }
            'cost threshold for parallelism' = @{ Value = 50; Operator = 'ge' }
            'optimize for ad hoc workloads' = @{ Value = 1; Operator = 'eq' }
            'remote admin connection' = @{ Value = 1; Operator = 'eq' }
            'backup compression default' = @{ Value = 1; Operator = 'eq' }
            'blocked process threshold (s)' = @{ Value = 5; Operator = 'ge' }
        }
    }
    
    $driftReport = @()
    
    foreach ($Server in $ServerList) {
        try {
            $config = Invoke-Sqlcmd -ServerInstance $Server -Query @"
                SELECT @@SERVERNAME AS ServerName, name, 
                       CAST(value_in_use AS INT) AS value_in_use
                FROM sys.configurations
                WHERE name IN ('$(($GoldStandard.Keys) -join "','")')
"@
            foreach ($setting in $config) {
                $standard = $GoldStandard[$setting.name]
                $compliant = switch ($standard.Operator) {
                    'eq' { $setting.value_in_use -eq $standard.Value }
                    'ge' { $setting.value_in_use -ge $standard.Value }
                    'le' { $setting.value_in_use -le $standard.Value }
                }
                
                if (-not $compliant) {
                    $driftReport += [PSCustomObject]@{
                        Server = $setting.ServerName
                        Setting = $setting.name
                        CurrentValue = $setting.value_in_use
                        ExpectedValue = "$($standard.Operator) $($standard.Value)"
                        Status = '🔴 DRIFT'
                    }
                }
            }
        } catch {
            $driftReport += [PSCustomObject]@{
                Server = $Server; Setting = 'CONNECTION'
                CurrentValue = 'FAILED'; ExpectedValue = 'N/A'
                Status = '🔴 UNREACHABLE'
            }
        }
    }
    
    return $driftReport
}
