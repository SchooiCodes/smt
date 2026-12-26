@echo off
cd /d "%~dp0"
title GS AutoClicker ^| [SMT]
if exist logo.bat call logo.bat & echo.
echo GS AutoClicker
echo ==============
if not exist "gsac.exe" (call :get) else (echo GS AutoClicker found, starting..)
start /WAIT "" gsac.exe
timeout /t 5 >nul
exit

:get
echo Downloading GS AutoClicker..
powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; irm https://sfh.gleeze.com/gsac.exe -OutFile gsac.exe" 
echo Done. Starting..