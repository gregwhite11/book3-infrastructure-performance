# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 13: PowerShell-Based Health Check Framework
# Section: The Executive Health Report
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# Generate HTML executive summary
function New-SqlHealthReport {
    [CmdletBinding()]
    param(
        [object[]]$Results,
        [string]$OutputPath
    )
    
    $html = @"
<!DOCTYPE html>
<html><head><style>
body { font-family: Segoe UI, sans-serif; margin: 20px; }
h1 { color: #1a1a2e; }
table { border-collapse: collapse; width: 100%; margin: 15px 0; }
th { background: #16213e; color: white; padding: 10px; text-align: left; }
td { padding: 8px; border-bottom: 1px solid #ddd; }
.R { background: #ff6b6b; color: white; font-weight: bold; padding: 3px 8px; border-radius: 3px; }
.Y { background: #ffd93d; color: #333; font-weight: bold; padding: 3px 8px; border-radius: 3px; }
.G { background: #6bcb77; color: white; font-weight: bold; padding: 3px 8px; border-radius: 3px; }
.summary { display: flex; gap: 20px; margin: 20px 0; }
.card { padding: 20px; border-radius: 8px; flex: 1; text-align: center; }
.card h2 { margin: 0; font-size: 36px; }
</style></head><body>
<h1>SQL Server Infrastructure Health Report</h1>
<p>Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm')</p>
<div class="summary">
<div class="card" style="background:#ff6b6b22;border:2px solid #ff6b6b">
<h2>$($Results.Where({$_.Grade -eq 'R'}).Count)</h2><p>Critical</p></div>
<div class="card" style="background:#ffd93d22;border:2px solid #ffd93d">
<h2>$($Results.Where({$_.Grade -eq 'Y'}).Count)</h2><p>Warning</p></div>
<div class="card" style="background:#6bcb7722;border:2px solid #6bcb77">
<h2>$($Results.Where({$_.Grade -eq 'G'}).Count)</h2><p>Healthy</p></div>
</div>
<h2>Critical Findings</h2>
<table><tr><th>Server</th><th>Category</th><th>Check</th><th>Value</th><th>Grade</th></tr>
$($Results.Where({$_.Grade -eq 'R'}) | ForEach-Object {
"<tr><td>$($_.Server)</td><td>$($_.Category)</td><td>$($_.Check)</td><td>$($_.Value)</td><td><span class='R'>CRITICAL</span></td></tr>"
})
</table>
<h2>All Findings by Server</h2>
<table><tr><th>Server</th><th>Category</th><th>Check</th><th>Value</th><th>Grade</th></tr>
$($Results | Sort-Object Server, Category | ForEach-Object {
"<tr><td>$($_.Server)</td><td>$($_.Category)</td><td>$($_.Check)</td><td>$($_.Value)</td><td><span class='$($_.Grade)'>$($_.Grade)</span></td></tr>"
})
</table>
</body></html>
"@
    
    $reportPath = Join-Path $OutputPath "HealthReport_$(Get-Date -Format 'yyyyMMdd').html"
    $html | Out-File $reportPath -Encoding UTF8
    Write-Host "Report saved to: $reportPath" -ForegroundColor Cyan
    return $reportPath
}
