@echo off

if "%~1"=="" (
    wt -w 0 new-tab --startingDirectory "%cd%" cmd
) else (
    wt -w 0 new-tab --startingDirectory "%~1" cmd
)

