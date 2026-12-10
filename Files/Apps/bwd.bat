@echo off 
cd /d "%~dp0" 
if exist logo.bat call logo.bat & echo.  
title Bitwarden Installer 
echo Bitwarden Installer 
echo ================== 
winget --version 2>&1 >nul 
if NOT %ERRORLEVEL% EQU 0 goto irm 
echo Installing via winget.. 
winget install --accept-package-agreements --accept-source-agreements --disable-interactivity --force -e --id Bitwarden.Bitwarden 
if %ERRORLEVEL% NEQ 0 goto irm 
timeout /t 5 /NOBREAK >nul 
exit 
 
:irm 
echo Winget not found! Falling back to using irm to download the installer and installing manually..
echo Downloading.. 
powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; irm '"https://github.com/bitwarden/clients/releases/download/desktop-v2026.11.0/bit-Bitwarden-2026.11.0-x64.appx"' -OutFile '%TEMP%\bwdinstaller.appx'" 
echo Installing.. 
start /WAIT "" "%TEMP%\bwdinstaller.appx" 
echo Done! 
del "%TEMP%\bwdinstaller.appx" >nul 
timeout /t 5 /NOBREAK >nul 
exit 
