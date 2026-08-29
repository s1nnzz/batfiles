@echo off
powershell -NoProfile -Command "Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Used -ne $null } | Select-Object Name, @{n='Used(GB)';e={[math]::Round($_.Used/1GB,1)}}, @{n='Free(GB)';e={[math]::Round($_.Free/1GB,1)}}, @{n='Use%%';e={ if ($_.Used + $_.Free) { [math]::Round(100*$_.Used/($_.Used+$_.Free)) } else { 0 } }}, Root | Format-Table -AutoSize"
