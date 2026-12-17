@echo off
cd /d "%~dp0"
title Display Driver Uninstaller ^| [SMT]
if exist logo.bat call logo.bat & echo.
echo Display Driver Uninstaller [Guru3D]
echo ===================================
if not exist "DDU\DDU*" (call :get) else (echo DDU found, starting..)
cd "DDU\DDU*"
start Readme.txt
start /WAIT "" "Display Driver Uninstaller.exe"
timeout /t 5 >nul
exit

:get
echo Downloading zip..
powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; irm https://ftp.nluug.nl/pub/games/PC/guru3d/ddu/[Guru3D]-DDU.zip -OutFile DDU.zip" 
echo Extracting..
powershell -Command "$ProgressPreference = 'SilentlyContinue'; Expand-Archive -Path 'DDU.zip' -DestinationPath 'DDU\' -Force"
echo Cleaning up original zip..
del /q DDU.zip
echo Running self-extracting executable.. (Please press "Extract")
for %%a in (DDU\DDU*.exe) do start /WAIT "" "%%a"
echo Done.