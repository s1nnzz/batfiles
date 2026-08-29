@echo off
setlocal enabledelayedexpansion

REM Define the target directory
set "target_dir=C:\Users\gabri\batfiles\scripts"

REM Check if arguments are provided
if "%~1"=="" (
    echo Usage: aliases [command] [options]
    echo.
    echo Commands:
    echo   create [name] [command]  - Create a new alias
    echo   show                     - List all aliases
    echo   remove [name]            - Remove an alias
    echo.
    echo Examples:
    echo   aliases create ll dir /w
    echo   aliases show
    echo   aliases remove ll
    goto :eof
)

set "action=%~1"

REM Handle "create" command
if /i "%action%"=="create" (
    if "%~2"=="" (
        echo Error: No alias name specified
        echo Usage: aliases create [name] [command]
        goto :eof
    )
    
    set "alias_name=%~2"
    set "alias_cmd=%~3"
    
    REM Collect remaining arguments for the command
    shift
    shift
    shift
    :create_loop
    if not "%~1"=="" (
        set "alias_cmd=!alias_cmd! %~1"
        shift
        goto :create_loop
    )
    
    REM Check if command is empty
    if "!alias_cmd!"=="" (
        echo Error: No command specified for alias '!alias_name!'
        goto :eof
    )
    
    REM Create the batch file
    set "bat_file=%target_dir%\!alias_name!.bat"
    
    (
        echo @echo off
        echo !alias_cmd! %%*
    ) > "!bat_file!"
    
    if exist "!bat_file!" (
        echo Alias '!alias_name!' created successfully!
        echo Location: !bat_file!
        echo Command: !alias_cmd!
    ) else (
        echo Error: Failed to create alias file.
    )
    goto :eof
)

REM Handle "show" command
if /i "%action%"=="show" (
    echo Aliases in %target_dir%:
    echo.
    
    set "found=0"
    for %%f in ("%target_dir%\*.bat") do (
        set "found=1"
        set "filename=%%~nf"
        
        REM Read the command from the batch file (line 2)
        set "line_num=0"
        for /f "usebackq delims=" %%a in ("%%f") do (
            set /a line_num+=1
            if !line_num!==2 (
                set "cmd_line=%%a"
                REM Remove the trailing %%*
                set "cmd_line=!cmd_line: %%*=!"
                echo   !filename! = !cmd_line!
            )
        )
    )
    
    if "!found!"=="0" (
        echo   No aliases found.
    )
    goto :eof
)

REM Handle "remove" command
if /i "%action%"=="remove" (
    if "%~2"=="" (
        echo Error: No alias name specified
        echo Usage: aliases remove [name]
        goto :eof
    )
    
    set "alias_name=%~2"
    set "bat_file=%target_dir%\!alias_name!.bat"
    
    if exist "!bat_file!" (
        del "!bat_file!"
        if not exist "!bat_file!" (
            echo Alias '!alias_name!' removed successfully!
        ) else (
            echo Error: Failed to remove alias '!alias_name!'
        )
    ) else (
        echo Error: Alias '!alias_name!' not found.
    )
    goto :eof
)

REM Unknown command
echo Error: Unknown command '%action%'
echo Use 'aliases' without arguments to see usage.

endlocal