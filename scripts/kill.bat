@echo off
setlocal
if "%~1"=="" (
    echo Usage: kill ^<pid ^| image-name^> [...]
    exit /b 1
)
:loop
if "%~1"=="" exit /b 0
echo(%~1| findstr /r "^[0-9][0-9]*$" >nul
if errorlevel 1 (taskkill /f /im "%~1") else (taskkill /f /pid %~1)
shift
goto loop
