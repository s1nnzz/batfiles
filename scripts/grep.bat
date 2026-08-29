@echo off
setlocal enabledelayedexpansion
set "OPTS=/n"
:parse
if "%~1"=="-h" goto usage
if "%~1"=="--help" goto usage
if "%~1"=="-i" (set "OPTS=!OPTS! /i" & shift & goto parse)
if "%~1"=="-r" (set "OPTS=!OPTS! /s" & shift & goto parse)
if "%~1"=="-v" (set "OPTS=!OPTS! /v" & shift & goto parse)
if "%~1"=="-w" (set "OPTS=!OPTS! /w" & shift & goto parse)
if "%~1"=="-c" (set "OPTS=!OPTS! /c" & shift & goto parse)
if "%~1"=="-E" (set "OPTS=!OPTS! /r" & shift & goto parse)
if "%~1"=="-l" (set "OPTS=!OPTS! /m" & shift & goto parse)
if "%~1"=="" goto usage
set "PAT=%~1"
shift
set "FILES="
:files
if "%~1"=="" goto run
set "FILES=!FILES! "%~1""
shift
goto files
:run
findstr !OPTS! /c:"!PAT!" !FILES!
exit /b %errorlevel%
:usage
echo Usage: grep [-i] [-r] [-v] [-w] [-E] [-l] ^<pattern^> [file ...]
echo Wraps findstr. With no file, reads stdin. -E treats the pattern as a regex.
exit /b 1
