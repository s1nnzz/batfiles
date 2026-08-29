@echo off
setlocal
if "%~1"=="-r" shift
if "%~1"=="-R" shift
if "%~1"=="-rf" shift
if "%~2"=="" (
    echo Usage: cp [-r] ^<source^> ^<dest^>
    exit /b 1
)
if exist "%~1\" (
    xcopy /e /i /q /y "%~1" "%~2"
) else (
    copy /y "%~1" "%~2"
)
