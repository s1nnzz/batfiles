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

:: A folder cannot be removed while it is a running process's current directory,
:: so this exercises the [FAIL] branch without needing a second process.
mkdir "%D%\busy"
pushd "%D%\busy"
call "%S%x.bat" -rf "%D%\busy" >nul
call :expect "x exits 1 when a delete fails" "!errorlevel!" "1"
popd

pushd "%D%"
for /f "usebackq delims=" %%a in (`call "%S%ff.bat" a.tx ^| %FINDEXE% /c "a.txt"`) do call :expect "ff" "%%a" "1"
popd

call "%S%head.bat" >nul 2>&1
call :expect "head no args exits 1" "!errorlevel!" "1"
call "%S%kill.bat" >nul 2>&1
call :expect "kill no args exits 1" "!errorlevel!" "1"
call "%S%ln.bat" -s >nul 2>&1
call :expect "ln no args exits 1" "!errorlevel!" "1"

pushd "%D%"
call "%S%touch.bat" plain.txt
if exist plain.txt (call :expect "touch creates" 1 1) else (call :expect "touch creates" 0 1)
for /f "usebackq delims=" %%a in (`call "%S%touch.bat" plain.txt ^| %FINDEXE% /c /v ""`) do call :expect "touch is silent" "%%a" "0"
call "%S%touch.bat" -c ghost.txt
if exist ghost.txt (call :expect "touch -c" 0 1) else (call :expect "touch -c" 1 1)
call "%S%touch.bat" "no\such\dir\f.txt" 2>nul
call :expect "touch bad path exits 1" "!errorlevel!" "1"
call "%S%touch.bat" -Q plain.txt 2>nul
call :expect "touch bad option exits 1" "!errorlevel!" "1"
call "%S%touch.bat" -t 199901020304 sub
for /f "usebackq delims=" %%a in (`powershell -NoProfile -c "(Get-Item -LiteralPath 'sub').LastWriteTime.ToString('yyyyMMddHHmm')"`) do call :expect "touch a directory" "%%a" "199901020304"
call "%S%touch.bat" -m -t 200002020202 am.txt
call "%S%touch.bat" -a -t 201103030303 am.txt
for /f "usebackq delims=" %%a in (`powershell -NoProfile -c "(Get-Item -LiteralPath 'am.txt').LastWriteTime.ToString('yyyyMMddHHmm')"`) do call :expect "touch -m only" "%%a" "200002020202"
for /f "usebackq delims=" %%a in (`powershell -NoProfile -c "(Get-Item -LiteralPath 'am.txt').LastAccessTime.ToString('yyyyMMddHHmm')"`) do call :expect "touch -a only" "%%a" "201103030303"
call "%S%touch.bat" -r am.txt ref.txt
for /f "usebackq delims=" %%a in (`powershell -NoProfile -c "(Get-Item -LiteralPath 'ref.txt').LastWriteTime.ToString('yyyyMMddHHmm')"`) do call :expect "touch -r" "%%a" "200002020202"
call "%S%touch.bat" bb{1,4}.txt
for /f "usebackq delims=" %%a in (`dir /b bb*.txt 2^>nul ^| %FINDEXE% /c /v ""`) do call :expect "touch {1,4} is two files" "%%a" "2"
call "%S%touch.bat" cc{1..4}.txt
for /f "usebackq delims=" %%a in (`dir /b cc*.txt 2^>nul ^| %FINDEXE% /c /v ""`) do call :expect "touch {1..4} is a range" "%%a" "4"
call "%S%touch.bat" dd{01..10..3}.txt
for /f "usebackq delims=" %%a in (`dir /b dd*.txt 2^>nul ^| %FINDEXE% /c /v ""`) do call :expect "touch {01..10..3} step+pad" "%%a" "4"
call "%S%touch.bat" "co,mma.txt"
if exist "co,mma.txt" (call :expect "touch comma in name" 1 1) else (call :expect "touch comma in name" 0 1)
call "%S%touch.bat" -- -dashed.txt
if exist "-dashed.txt" (call :expect "touch -- ends options" 1 1) else (call :expect "touch -- ends options" 0 1)
popd

:: PowerShell resolves a bare command name to a .ps1 before a .bat, and a .ps1 on
:: PATH is blocked by the default execution policy. A helper must not share a stem
:: with the command it implements.
set "SHADOW=none"
for %%f in ("%S%*.ps1") do if exist "%S%%%~nf.bat" set "SHADOW=%%~nxf"
call :expect "no .ps1 shadows a .bat command" "!SHADOW!" "none"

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
