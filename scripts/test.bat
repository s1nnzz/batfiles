@echo off
:: Smoke test for the scripts that contain real logic (arg parsing, branching).
:: The plain one-line aliases are not worth testing.
setlocal enabledelayedexpansion
set "S=%~dp0"
set "D=%TEMP%\batfiles-test"
set "FAIL=0"
set "FINDEXE=%SystemRoot%\System32\find.exe"

rd /s /q "%D%" 2>nul
mkdir "%D%" || exit /b 1
mkdir "%D%\sub"
(echo one& echo two& echo three& echo four) > "%D%\a.txt"

for /f "usebackq delims=" %%a in (`call "%S%head.bat" -2 "%D%\a.txt" ^| %FINDEXE% /c /v ""`) do call :expect "head -2" "%%a" "2"
for /f "usebackq delims=" %%a in (`call "%S%head.bat" -n 3 "%D%\a.txt" ^| %FINDEXE% /c /v ""`) do call :expect "head -n 3" "%%a" "3"
for /f "usebackq delims=" %%a in (`call "%S%head.bat" "%D%\a.txt" ^| %FINDEXE% /c /v ""`) do call :expect "head default" "%%a" "4"
for /f "usebackq delims=" %%a in (`call "%S%tail.bat" -1 "%D%\a.txt"`) do call :expect "tail -1" "%%a" "four"
for /f "usebackq delims=" %%a in (`call "%S%wc.bat" -l "%D%\a.txt"`) do call :expect "wc -l" "%%a" "4"
for /f "usebackq delims=" %%a in (`call "%S%grep.bat" two "%D%\a.txt"`) do call :expect "grep" "%%a" "2:two"
for /f "usebackq delims=" %%a in (`call "%S%grep.bat" -i TWO "%D%\a.txt"`) do call :expect "grep -i" "%%a" "2:two"
for /f "usebackq delims=" %%a in (`call "%S%grep.bat" -v o "%D%\a.txt"`) do call :expect "grep -v" "%%a" "3:three"
for /f "usebackq delims=" %%a in (`call "%S%du.bat" "%D%" ^| %FINDEXE% /c "MB"`) do call :expect "du" "%%a" "1"

call "%S%cp.bat" "%D%\a.txt" "%D%\b.txt" >nul
if exist "%D%\b.txt" (call :expect "cp file" 1 1) else (call :expect "cp file" 0 1)

call "%S%cp.bat" -r "%D%\sub" "%D%\sub2" >nul
if exist "%D%\sub2\" (call :expect "cp -r dir" 1 1) else (call :expect "cp -r dir" 0 1)

call "%S%rm.bat" -f "%D%\b.txt" >nul
if exist "%D%\b.txt" (call :expect "rm -f" 0 1) else (call :expect "rm -f" 1 1)

pushd "%D%"
for /f "usebackq delims=" %%a in (`call "%S%ff.bat" a.tx ^| %FINDEXE% /c "a.txt"`) do call :expect "ff" "%%a" "1"
popd

call "%S%head.bat" >nul 2>&1
call :expect "head no args exits 1" "!errorlevel!" "1"
call "%S%kill.bat" >nul 2>&1
call :expect "kill no args exits 1" "!errorlevel!" "1"
call "%S%ln.bat" -s >nul 2>&1
call :expect "ln no args exits 1" "!errorlevel!" "1"

rd /s /q "%D%" 2>nul
echo.
if %FAIL%==0 (echo All checks passed.) else (echo %FAIL% check^(s^) FAILED.)
exit /b %FAIL%

:expect
if "%~2"=="%~3" (
    echo   PASS  %~1
) else (
    echo   FAIL  %~1: got "%~2" want "%~3"
    set /a FAIL+=1
)
goto :eof
