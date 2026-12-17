@echo off
cd /d "%~dp0"
title NVCleanstall ^| [SMT]
if exist logo.bat call logo.bat & echo.
echo NVCleanstall
echo ============
if not exist "NVCleanstall.exe" (call :get) else (echo NVCleanstall found, starting..)
start /WAIT "" "NVCleanstall.exe"
timeout /t 5 >nul
exit

:get
echo Downloading NVCleanstall 1.19..
powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; irm https://schooicodes.github.io/file_hosting/NVCleanstall.exe -OutFile NVCleanstall.exe" 
echo Done. Starting..