# SQL Server Infrastructure Performance Optimization (Greg White)
# Chapter 8: Operating System Configuration for SQL Server
# Section: NTFS Allocation Unit Size
# As printed in the book. Read it and test it on a non-production server before you rely on it.

# Audit allocation unit sizes on all volumes
Get-WmiObject -Class Win32_Volume -Filter "DriveType=3" | 
    Where-Object { $_.DriveLetter -ne $null } | 
    Select-Object @{N='Drive'; E={$_.DriveLetter}},
                  @{N='Label'; E={$_.Label}},
                  @{N='FileSystem'; E={$_.FileSystem}},
                  @{N='BlockSize_KB'; E={$_.BlockSize / 1024}},
                  @{N='Capacity_GB'; E={[math]::Round($_.Capacity / 1GB, 1)}},
                  @{N='FreeSpace_GB'; E={[math]::Round($_.FreeSpace / 1GB, 1)}},
                  @{N='Assessment'; E={
                      if ($_.BlockSize -eq 65536) { '🟢 64K — optimal for SQL Server' }
                      elseif ($_.BlockSize -eq 4096) { '🟡 4K default — not optimal for data/log volumes' }
                      else { "📌 $($_.BlockSize / 1024)K — verify appropriateness" }
                  }} | Format-Table -AutoSize
