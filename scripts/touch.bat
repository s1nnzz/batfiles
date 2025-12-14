@echo off
setlocal enabledelayedexpansion

:: touch.bat - Create or update file timestamps
:: Supports: multiple files, wildcards, brace expansion, and -c (no-create) flag

set "NOCREATE=0"
set "HASARGS=0"

:: Parse arguments directly - let cmd handle most of the work
:parseargs
if "%~1"=="" goto checkargs
if "%~1"=="-c" (
    set "NOCREATE=1"
    shift
    goto parseargs
)
if "%~1"=="--no-create" (
    set "NOCREATE=1"
    shift
    goto parseargs
)
if "%~1"=="-h" goto usage
if "%~1"=="--help" goto usage

set "HASARGS=1"
set "ARG=%~1"

:: Reconstruct argument with commas by checking remaining args
set "FULLARG=!ARG!"
:checkcomma
shift
if "%~1"=="" goto processarg
:: If next arg doesn't start with - and previous didn't have closing brace, it's part of brace expansion
echo !FULLARG! | findstr /r "{[^}]*$" >nul 2>&1
if %errorlevel% equ 0 (
    set "FULLARG=!FULLARG!,%~1"
    goto checkcomma
)
:: Otherwise process what we have and continue with next arg
call :process "!FULLARG!"
goto parseargs

:processarg
call :process "!FULLARG!"
goto parseargs

:checkargs
if "%HASARGS%"=="0" goto usage
goto :eof

:usage
echo Usage: touch [OPTIONS] FILE...
echo Create FILE(s) if they do not exist, or update their timestamp.
echo.
echo Options:
echo   -c, --no-create    Do not create files, only update existing ones
echo   -h, --help         Display this help and exit
echo.
echo Supports:
echo   - Multiple files: touch file1.txt file2.txt file3.txt
echo   - Wildcards: touch *.txt
echo   - Brace expansion: touch file{1,5}.txt creates file1.txt through file5.txt
echo   - List expansion: touch file{a,b,c}.txt creates filea.txt, fileb.txt, filec.txt
echo   - Multiple braces: touch {prefix,pre}{1,3}.txt
echo.
echo Examples:
echo   touch newfile.txt
echo   touch file{1,10}.txt
echo   touch test{a,b,c}.log
echo   touch -c existing.txt
exit /b 0

:process
set "TARGET=%~1"

:: Check for brace expansion
echo %TARGET% | findstr /r "{.*}" >nul 2>&1
if %errorlevel% equ 0 (
    call :expandbraces "%TARGET%"
) else (
    call :touchfile "%TARGET%"
)
goto :eof

:expandbraces
set "INPUT=%~1"

:: Find first brace pair
call :findfirstbrace "%INPUT%"
if "!BRACE_START!"=="" (
    call :touchfile "%INPUT%"
    goto :eof
)

:: Extract parts
set "PREFIX=!INPUT:~0,%BRACE_START%!"
set /a "CONTENT_START=BRACE_START+1"
set "REMAINDER=!INPUT:~%CONTENT_START%!"

:: Find closing brace
call :findclosingbrace "!REMAINDER!"
if "!BRACE_END!"=="" (
    echo Error: Unmatched braces in "%INPUT%"
    goto :eof
)

:: Extract brace content and suffix
set "CONTENT=!REMAINDER:~0,%BRACE_END%!"
set /a "SUFFIX_START=BRACE_END+1"
set "SUFFIX=!REMAINDER:~%SUFFIX_START%!"

:: Check if numeric range (N,M format with exactly one comma and two numbers)
set "IS_NUMERIC=0"
for /f "tokens=1,2,3 delims=," %%A in ("!CONTENT!") do (
    if not "%%A"=="" if not "%%B"=="" if "%%C"=="" (
        echo %%A| findstr /r "^[0-9][0-9]*$" >nul 2>&1
        if !errorlevel! equ 0 (
            echo %%B| findstr /r "^[0-9][0-9]*$" >nul 2>&1
            if !errorlevel! equ 0 set "IS_NUMERIC=1"
        )
    )
)
if "!IS_NUMERIC!"=="1" (
    call :expandnumeric "!PREFIX!" "!CONTENT!" "!SUFFIX!"
) else (
    call :expandlist "!PREFIX!" "!CONTENT!" "!SUFFIX!"
)
goto :eof

:findfirstbrace
set "STR=%~1"
set "BRACE_START="
set "POS=0"
:fbloop
if "!STR:~%POS%,1!"=="" goto :eof
if "!STR:~%POS%,1!"=="{" (
    set "BRACE_START=!POS!"
    goto :eof
)
set /a "POS+=1"
goto fbloop

:findclosingbrace
set "STR=%~1"
set "BRACE_END="
set "POS=0"
:fcloop
if "!STR:~%POS%,1!"=="" goto :eof
if "!STR:~%POS%,1!"=="}" (
    set "BRACE_END=!POS!"
    goto :eof
)
set /a "POS+=1"
goto fcloop

:expandnumeric
set "PRE=%~1"
set "CONTENT=%~2"
set "SUF=%~3"

:: Parse start,end
for /f "tokens=1,2 delims=," %%A in ("%CONTENT%") do (
    set "START=%%A"
    set "END=%%B"
)

:: Validate numeric
set /a "TEST=START+END" 2>nul
if errorlevel 1 (
    echo Error: Invalid numeric range in {%CONTENT%}
    goto :eof
)

:: Determine direction
set /a "STEP=1"
if !START! GTR !END! set /a "STEP=-1"

:: Generate files - loop from START to END inclusive
for /l %%N in (!START!,!STEP!,!END!) do (
    set "FNAME=!PRE!%%N!SUF!"
    echo !FNAME! | findstr /r "{.*}" >nul 2>&1
    if !errorlevel! equ 0 (
        call :expandbraces "!FNAME!"
    ) else (
        call :touchfile "!FNAME!"
    )
)
goto :eof

:expandlist
set "PRE=%~1"
set "CONTENT=%~2"
set "SUF=%~3"

:: Split by comma and process each item
set "REMAIN=!CONTENT!,"
:listloop
if "!REMAIN!"=="" goto :eof
if "!REMAIN!"=="," goto :eof

:: Extract next item
for /f "tokens=1* delims=," %%A in ("!REMAIN!") do (
    set "ITEM=%%A"
    set "REMAIN=%%B"
)

set "FNAME=!PRE!!ITEM!!SUF!"
:: Check for nested braces
echo !FNAME! | findstr /r "{.*}" >nul 2>&1
if %errorlevel% equ 0 (
    call :expandbraces "!FNAME!"
) else (
    call :touchfile "!FNAME!"
)
goto listloop

:touchfile
set "FILENAME=%~1"

:: Check if file exists
if exist "%FILENAME%" (
    :: Update timestamp by copying to temp and back
    copy /b "%FILENAME%"+,, "%FILENAME%" >nul 2>&1
    if errorlevel 1 (
        echo Error: Cannot update "%FILENAME%"
    ) else (
        echo Updated "%FILENAME%"
    )
) else (
    :: Create new file if -c not specified
    if "%NOCREATE%"=="1" (
        echo Skipped "%FILENAME%" ^(does not exist^)
    ) else (
        type nul > "%FILENAME%" 2>nul
        if errorlevel 1 (
            echo Error: Cannot create "%FILENAME%"
        ) else (
            echo Created "%FILENAME%"
        )
    )
)
goto :eof