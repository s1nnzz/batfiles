@echo off
rem Brace expansion and timestamp handling live in touch.ps1 - cmd can do neither.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0touch.ps1" %*
