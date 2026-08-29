@echo off
setlocal
set "P=%~1"
if not defined P set "P=."
powershell -NoProfile -Command "$s = (Get-ChildItem -LiteralPath '%P%' -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum; if (-not $s) { $s = 0 }; '{0,10:N1} MB  {1}' -f ($s/1MB), (Resolve-Path -LiteralPath '%P%').Path"
