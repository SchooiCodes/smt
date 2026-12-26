@echo off
cd /d "%~dp0"
title OP AutoClicker ^| [SMT]
if exist logo.bat call logo.bat & echo.
echo OP AutoClicker
echo ==============
if not exist "opac.exe" (call :get) else (echo OP AutoClicker found, starting..)
start /WAIT "" opac.exe
timeout /t 5 >nul
exit

:get
echo Downloading OP AutoClicker..
powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; irm https://sourceforge.net/projects/orphamielautoclicker/files/latest/download -OutFile opac.exe -UserAgent "curl/8.0"" 
echo Done. Starting..