@echo off
rem Brace expansion and timestamp handling live in touch-impl.ps1 - cmd can do neither.
rem The helper is not called touch.ps1 because PowerShell would resolve "touch" to it,
rem and a bare .ps1 on PATH is blocked by the default execution policy.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0touch-impl.ps1" %*
