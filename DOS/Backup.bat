@echo off
setlocal EnableExtensions EnableDelayedExpansion

rem Back up everything under Data into a date-named folder under Backups.
rem The date fields follow the numeric Windows short-date format.
set "SCRIPT_DIR=%~dp0"
set "SOURCE_DIR=%SCRIPT_DIR%Data"
set "BACKUP_ROOT=%SCRIPT_DIR%Backups"

if not exist "%SOURCE_DIR%\" (
    echo ERROR: Source folder not found: "%SOURCE_DIR%"
    exit /b 1
)

if not exist "%BACKUP_ROOT%\" mkdir "%BACKUP_ROOT%"
if not exist "%BACKUP_ROOT%\" (
    echo ERROR: Could not create backup folder: "%BACKUP_ROOT%"
    exit /b 1
)

rem Read the Windows short-date pattern to locate its month, day, and year fields.
set "DATE_FORMAT="
for /f "tokens=2,*" %%A in ('reg.exe query "HKCU\Control Panel\International" /v sShortDate 2^>nul') do set "DATE_FORMAT=%%B"
if not defined DATE_FORMAT (
    echo ERROR: Could not read the Windows short-date format.
    exit /b 1
)

for /f "tokens=1-3 delims=/-., " %%A in ("!DATE_FORMAT!") do (
    set "FORMAT_1=%%A"
    set "FORMAT_2=%%B"
    set "FORMAT_3=%%C"
)

set "MONTH_POSITION="
set "DAY_POSITION="
set "YEAR_POSITION="
if /i "!FORMAT_1:~0,1!"=="M" set "MONTH_POSITION=1"
if /i "!FORMAT_2:~0,1!"=="M" set "MONTH_POSITION=2"
if /i "!FORMAT_3:~0,1!"=="M" set "MONTH_POSITION=3"
if /i "!FORMAT_1:~0,1!"=="D" set "DAY_POSITION=1"
if /i "!FORMAT_2:~0,1!"=="D" set "DAY_POSITION=2"
if /i "!FORMAT_3:~0,1!"=="D" set "DAY_POSITION=3"
if /i "!FORMAT_1:~0,1!"=="Y" set "YEAR_POSITION=1"
if /i "!FORMAT_2:~0,1!"=="Y" set "YEAR_POSITION=2"
if /i "!FORMAT_3:~0,1!"=="Y" set "YEAR_POSITION=3"
if not defined MONTH_POSITION (
    echo ERROR: Cannot identify the month in the Windows short-date format "%DATE_FORMAT%".
    exit /b 1
)
if not defined DAY_POSITION (
    echo ERROR: Cannot identify the day in the Windows short-date format "%DATE_FORMAT%".
    exit /b 1
)
if not defined YEAR_POSITION (
    echo ERROR: Cannot identify the year in the Windows short-date format "%DATE_FORMAT%".
    exit /b 1
)

rem Parse numeric date fields, skipping a weekday name if CMD includes one.
for /f "tokens=1-4 delims=/-., " %%A in ("%DATE%") do (
    if "%%D"=="" (
        set "DATE_PART1=%%A"
        set "DATE_PART2=%%B"
        set "DATE_PART3=%%C"
    ) else (
        set "DATE_PART1=%%B"
        set "DATE_PART2=%%C"
        set "DATE_PART3=%%D"
    )
)

if "!MONTH_POSITION!"=="1" set "MONTH_VALUE=!DATE_PART1!"
if "!MONTH_POSITION!"=="2" set "MONTH_VALUE=!DATE_PART2!"
if "!MONTH_POSITION!"=="3" set "MONTH_VALUE=!DATE_PART3!"
if "!DAY_POSITION!"=="1" set "DAY_VALUE=!DATE_PART1!"
if "!DAY_POSITION!"=="2" set "DAY_VALUE=!DATE_PART2!"
if "!DAY_POSITION!"=="3" set "DAY_VALUE=!DATE_PART3!"
if "!YEAR_POSITION!"=="1" set "YEAR_VALUE=!DATE_PART1!"
if "!YEAR_POSITION!"=="2" set "YEAR_VALUE=!DATE_PART2!"
if "!YEAR_POSITION!"=="3" set "YEAR_VALUE=!DATE_PART3!"

if not defined MONTH_VALUE (
    echo ERROR: Could not determine the month from the system date "%DATE%".
    exit /b 1
)
if not defined DAY_VALUE (
    echo ERROR: Could not determine the day from the system date "%DATE%".
    exit /b 1
)
if not defined YEAR_VALUE (
    echo ERROR: Could not determine the year from the system date "%DATE%".
    exit /b 1
)

rem Normalize the month as decimal, including a leading zero if present.
set "MONTH_NUMBER="
if "!MONTH_VALUE:~1,1!"=="" (
    set /a MONTH_NUMBER=1!MONTH_VALUE!-10 2>nul
) else (
    set /a MONTH_NUMBER=1!MONTH_VALUE!-100 2>nul
)
if not defined MONTH_NUMBER (
    echo ERROR: The system date does not contain a numeric month: "%DATE%".
    exit /b 1
)
if !MONTH_NUMBER! LSS 1 (
    echo ERROR: Invalid month in the system date "%DATE%".
    exit /b 1
)
if !MONTH_NUMBER! GTR 12 (
    echo ERROR: Invalid month in the system date "%DATE%".
    exit /b 1
)

set "MONTH_NAME="
if !MONTH_NUMBER! EQU 1 set "MONTH_NAME=JAN"
if !MONTH_NUMBER! EQU 2 set "MONTH_NAME=FEB"
if !MONTH_NUMBER! EQU 3 set "MONTH_NAME=MAR"
if !MONTH_NUMBER! EQU 4 set "MONTH_NAME=APR"
if !MONTH_NUMBER! EQU 5 set "MONTH_NAME=MAY"
if !MONTH_NUMBER! EQU 6 set "MONTH_NAME=JUN"
if !MONTH_NUMBER! EQU 7 set "MONTH_NAME=JUL"
if !MONTH_NUMBER! EQU 8 set "MONTH_NAME=AUG"
if !MONTH_NUMBER! EQU 9 set "MONTH_NAME=SEP"
if !MONTH_NUMBER! EQU 10 set "MONTH_NAME=OCT"
if !MONTH_NUMBER! EQU 11 set "MONTH_NAME=NOV"
if !MONTH_NUMBER! EQU 12 set "MONTH_NAME=DEC"

if "!DAY_VALUE:~1,1!"=="" set "DAY_VALUE=0!DAY_VALUE!"
set "YEAR_VALUE=!YEAR_VALUE:~-2!"
set "BACKUP_DATE=!DAY_VALUE!!MONTH_NAME!!YEAR_VALUE!"

set "BACKUP_DIR=%BACKUP_ROOT%\%BACKUP_DATE%"
if not exist "%BACKUP_DIR%\" mkdir "%BACKUP_DIR%"
if not exist "%BACKUP_DIR%\" (
    echo ERROR: Could not create backup folder: "%BACKUP_DIR%"
    exit /b 1
)

rem /E includes subfolders (including empty ones); /COPY:DAT preserves data, attributes, and timestamps.
robocopy "%SOURCE_DIR%" "%BACKUP_DIR%" /E /COPY:DAT /R:2 /W:1
set "ROBOCOPY_RESULT=%ERRORLEVEL%"
if %ROBOCOPY_RESULT% GEQ 8 (
    echo ERROR: File copy failed with Robocopy exit code %ROBOCOPY_RESULT%.
    exit /b %ROBOCOPY_RESULT%
)

rem Robocopy codes below 8 indicate success; mark every copied file read-only.
attrib +R "%BACKUP_DIR%\*" /S
if errorlevel 1 (
    echo ERROR: Could not set the read-only attribute on the backup files.
    exit /b 1
)

echo Backup completed successfully: "%BACKUP_DIR%"
exit /b 0