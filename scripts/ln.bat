@echo off
setlocal
if "%~1"=="-s" shift
if "%~2"=="" (
    echo Usage: ln -s ^<target^> ^<link-name^>
    echo Needs Developer Mode or an elevated prompt ^(see sudo^).
    exit /b 1
)
if not exist "%~1" (
    echo ln: "%~1": no such file or directory
    exit /b 1
)
if exist "%~1\" (mklink /d "%~2" "%~f1") else (mklink "%~2" "%~f1")
