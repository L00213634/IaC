
@echo off
setlocal EnableExtensions

set "SCRIPT_DIR=%~dp0"
set "SOURCE_DIR=%SCRIPT_DIR%Data"
set "BACKUP_ROOT=%SCRIPT_DIR%Backups"

if not exist "%SOURCE_DIR%\" (
    echo ERROR: Source folder not found: "%SOURCE_DIR%"
    exit /b 1
)

for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command "Get-Date -Format 'ddMMMyy' | Foreach-Object { $_.ToUpper() }"`) do set "BACKUP_DATE=%%A"

set "BACKUP_DIR=%BACKUP_ROOT%\%BACKUP_DATE%"

if not exist "%BACKUP_DIR%\" mkdir "%BACKUP_DIR%"
if not exist "%BACKUP_DIR%\" (
    echo ERROR: Could not create backup folder: "%BACKUP_DIR%"
    exit /b 1
)

robocopy "%SOURCE_DIR%" "%BACKUP_DIR%" /E /COPY:DAT /R:2 /W:1
if %ERRORLEVEL% GEQ 8 (
    echo ERROR: File copy failed with Robocopy exit code %ERRORLEVEL%.
    exit /b %ERRORLEVEL%
)


attrib +R "%BACKUP_DIR%\*" /S
if errorlevel 1 (
    echo ERROR: Could not set the read-only attribute on the backup files.
    exit /b 1
)

echo Backup completed successfully: "%BACKUP_DIR%"
exit /b 0
