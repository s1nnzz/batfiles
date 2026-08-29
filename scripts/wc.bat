@echo off
setlocal
set "MODE=all"
if "%~1"=="-l" (
    set "MODE=Lines"
    shift
)
if "%~1"=="-w" (
    set "MODE=Words"
    shift
)
if "%~1"=="-c" (
    set "MODE=Characters"
    shift
)
if "%~1"=="" goto usage
if not exist "%~1" (
    echo wc: "%~1": no such file
    exit /b 1
)
if "%MODE%"=="all" (
    powershell -NoProfile -Command "$m = Get-Content -LiteralPath '%~1' | Measure-Object -Line -Word -Character; '{0} {1} {2} %~nx1' -f $m.Lines, $m.Words, $m.Characters"
) else (
    powershell -NoProfile -Command "(Get-Content -LiteralPath '%~1' | Measure-Object -Line -Word -Character).%MODE%"
)
exit /b %errorlevel%
:usage
echo Usage: wc [-l ^| -w ^| -c] ^<file^>
exit /b 1
