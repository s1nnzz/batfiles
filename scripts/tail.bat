@echo off
setlocal
set "N=10"
set "WAIT="
if "%~1"=="" goto usage
if "%~1"=="-h" goto usage
if "%~1"=="--help" goto usage
if "%~1"=="-f" (
    set "WAIT=-Wait"
    shift
)
if "%~1"=="-n" (
    set "N=%~2"
    set "F=%~3"
    goto run
)
set "A=%~1"
if "%A:~0,1%"=="-" (
    set "N=%A:~1%"
    set "F=%~2"
    goto run
)
set "F=%~1"
:run
if not defined F goto usage
powershell -NoProfile -Command "Get-Content -LiteralPath '%F%' -Tail %N% %WAIT%"
exit /b %errorlevel%
:usage
echo Usage: tail [-f] [-n N ^| -N] ^<file^>
echo Prints the last N lines (default 10). -f follows the file.
exit /b 1
