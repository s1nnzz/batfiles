@echo off
setlocal enabledelayedexpansion

:: Check if any targets were provided
set "FORCE=0"

:flags
if "%~1"=="-h" goto usage
if "%~1"=="--help" goto usage
if "%~1"=="-r" (shift & goto flags)
if "%~1"=="-f" (set "FORCE=1" & shift & goto flags)
if "%~1"=="-rf" (set "FORCE=1" & shift & goto flags)
if "%~1"=="-fr" (set "FORCE=1" & shift & goto flags)
if "%~1"=="--force" (set "FORCE=1" & shift & goto flags)
if "%~1"=="" goto usage

goto start

:usage
echo Usage: x [OPTIONS] ^<file_or_folder1^> [file_or_folder2 ...]
echo Delete files or folders with confirmation prompt.
echo.
echo Options:
echo   -f, --force   Delete without confirming
echo   -r            Accepted and ignored (folders are always recursive)
echo   -h, --help    Display this help and exit
echo.
echo Supports:
echo   - Multiple targets: x file1.txt file2.txt folder1
echo   - Wildcards: x *.txt *.log
echo   - Mixed: x *.bak folder1 oldfile.txt
echo.
echo Examples:
echo   x myfile.txt
echo   x *.tmp
echo   x folder1 folder2
echo   x *.log backup_folder old.txt
exit /b 0

:start

:loop
if "%~1"=="" goto :end
set "PATTERN=%~1"

:: Check if pattern contains wildcards
echo !PATTERN! | findstr /r "[*?]" >nul 2>&1
if !errorlevel! equ 0 (
    :: Wildcard pattern - expand and process each match
    set "FOUND=0"
    for %%F in ("!PATTERN!") do (
        set "FOUND=1"
        call :process "%%~F"
    )
    if !FOUND! equ 0 (
        echo [SKIP] No matches for "!PATTERN!"
        echo.
    )
) else (
    :: No wildcards - process directly
    call :process "!PATTERN!"
)

shift
goto loop

:end
endlocal
exit /b 0

:process
set "TARGET=%~1"

if not exist "%TARGET%" (
    echo [SKIP] "%TARGET%" does not exist.
    echo.
    goto :eof
)

:: Confirmation prompt (Enter = Yes), skipped with -f
if "%FORCE%"=="1" goto :delete
set /p CONFIRM="Delete "%TARGET%"? (Y/n) "
if /i "%CONFIRM%"=="" set CONFIRM=Y
if /i not "%CONFIRM%"=="Y" (
    echo [SKIP] "%TARGET%" not deleted.
    echo.
    goto :eof
)

:delete
:: Delete folder
if exist "%TARGET%\*" (
    set "FILES=0"
    set "DIRS=0"
    :: Count files using temp variable
    for /f %%A in ('dir /a-d /b /s "%TARGET%" 2^>nul ^| find /c /v ""') do set "FILES=%%A"
    :: Count subfolders
    for /f %%A in ('dir /ad /b /s "%TARGET%" 2^>nul ^| find /c /v ""') do set "DIRS=%%A"

    rd /s /q "%TARGET%" 2>nul

    :: Check if deletion succeeded
    if exist "%TARGET%" (
        echo [FAIL] Could not fully delete folder "%TARGET%"
        echo        Some files may be in use or protected.
    ) else (
        echo [DONE] Folder "%TARGET%" deleted
        echo        Files deleted: !FILES!
        echo        Subfolders deleted: !DIRS!
    )
) else (
    del /f /q "%TARGET%" 2>nul

    :: Check if deletion succeeded
    if exist "%TARGET%" (
        echo [FAIL] Could not delete file "%TARGET%"
        echo        File may be in use or protected.
    ) else (
        echo [DONE] File "%TARGET%" deleted
    )
)

echo.
goto :eof
```

The key changes:

1. Added `2>nul` after `rd /s /q` and `del /f /q` to suppress the error messages going to stderr (you can remove this if you want to see them)

2. Added existence checks after both deletion commands—if the target still exists after attempting deletion, it reports `[FAIL]` instead of `[DONE]`

Now it'll correctly show:
```
Delete "riget-zoo"? (Y/n)
[FAIL] Could not fully delete folder "riget-zoo"
       Some files may be in use or protected.
