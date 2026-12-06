# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 8: Operating System Configuration for SQL Server
# Section: The Power Management Checklist
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# Audit power plan across multiple servers
$Servers = Get-Content "C:\DBA\ServerList.txt"

foreach ($Server in $Servers) {
    $plan = Invoke-Command -ComputerName $Server -ScriptBlock {
        $active = powercfg /getactivescheme
        $planName = ($active -split '\(')[1] -replace '\)', ''
        [PSCustomObject]@{
            Server = $env:COMPUTERNAME
            PowerPlan = $planName.Trim()
            Status = if ($planName -match 'High Performance') { '🟢 OK' } 
                     else { '🔴 NOT High Performance' }
        }
    }
    $plan | Format-Table -AutoSize
}
