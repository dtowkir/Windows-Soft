@echo off
title Windows Defender Full Scan with Log
echo ==============================================
echo   Windows Defender Full Scan - One Click
echo   (Log will be saved on Desktop)
echo ==============================================
echo.

:: Run as administrator
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] This script needs to run as Administrator.
    pause
    exit /b
)

:: Prepare log file path
set "logfile=%USERPROFILE%\Desktop\Defender_FullScan_%DATE:/=-%_%TIME::=-%.log"
set "logfile=%logfile: =_%"

echo Updating Windows Defender signatures...
powershell -Command "Update-MpSignature" >nul

echo Starting Full Scan... (this may take a while)
powershell -Command ^
    "$ErrorActionPreference = 'SilentlyContinue';" ^
    "Start-MpScan -ScanType FullScan;" ^
    "Get-MpThreatDetection | Out-File -FilePath '%logfile%' -Encoding UTF8;" ^
    "if ((Get-MpThreatDetection) -ne $null) {Write-Host 'Threats found! See log: %logfile%'} else {Write-Host 'No threats found. See log: %logfile%'}"

echo.
echo Scan completed. Log saved at:
echo %logfile%
pause
