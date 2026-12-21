@echo off 
cd /d "%~dp0" 
if exist logo.bat call logo.bat & echo.  
title X-MouseButtonControl Installer 
echo X-MouseButtonControl Installer 
echo ==============================
echo Package does not exist on winget! Using irm to download the installer and installing manually.. 
echo Downloading.. 
powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; irm '"https://vps.highrez.co.uk/downloads/XMouseButtonControlSetup.2.20.5.exe"' -OutFile '%TEMP%\xmbcinstaller.exe'" 
echo Installing.. 
start /WAIT "" "%TEMP%\xmbcinstaller.exe" 
echo Done! 
del "%TEMP%\xmbcinstaller.exe" >nul 
timeout /t 5 /NOBREAK >nul 
exit 
