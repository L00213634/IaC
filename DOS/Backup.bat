@echo off
setlocal

rem Back up everything under Data into a date-named folder under Backups.
rem The folder name uses DDMMMYY with an English, uppercase month abbreviation.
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

for /f %%I in ('powershell.exe -NoProfile -Command "[Threading.Thread]::CurrentThread.CurrentCulture=[Globalization.CultureInfo]::GetCultureInfo(1033); (Get-Date -Format ddMMMyy).ToUpperInvariant()"') do set "BACKUP_DATE=%%I"
if not defined BACKUP_DATE (
    echo ERROR: Could not determine today's date.
    exit /b 1
)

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