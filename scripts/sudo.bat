@echo off
if "%~1"=="" (
    powershell -NoProfile -Command "Start-Process cmd -Verb RunAs -ArgumentList '/k','cd /d \"%cd%\"'"
) else (
    powershell -NoProfile -Command "Start-Process cmd -Verb RunAs -ArgumentList '/k','cd /d \"%cd%\" && %*'"
)
