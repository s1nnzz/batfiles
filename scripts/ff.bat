@echo off
if "%~1"=="" (
    echo Usage: ff ^<name-fragment^>
    echo Recursively lists files and folders matching *fragment*.
    exit /b 1
)
dir /s /b /a "*%~1*" 2>nul
