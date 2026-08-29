@echo off
set PATH=%SystemRoot%\System32;%SystemRoot%
cd /d %TEMP%\lk
call C:\Users\gabri\batfiles\scripts\x.bat -f locked.txt
echo shell-exit-code=%errorlevel%
