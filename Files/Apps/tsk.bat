@echo off
cd /d "%~dp0"
title TinyTask ^| [SMT]
if exist logo.bat call logo.bat & echo.
echo TinyTask
echo ========
if not exist "TinyTaskPortable\TinyTaskPortable.exe" (call :get) else (echo TinyTask found, starting..)
start /WAIT "" "TinyTaskPortable\TinyTaskPortable.exe"
timeout /t 5 >nul
exit

:get
echo Downloading TinyTask [Standard]..
powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; irm https://sfh.gleeze.com/TinyTask.exe -OutFile TinyTask.exe" 
echo Done. Installing.. (please do not change the install location)
start /WAIT "" TinyTask.exe
echo Cleaning up..
del TinyTask.exe
echo Starting..