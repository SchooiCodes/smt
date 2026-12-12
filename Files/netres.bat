@echo off
fltmc >nul 2>&1 || (
    PowerShell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs" 2>nul || (
        >nul pause & exit /b 1
    )
    exit /b 0
)
cd /d "%~dp0"
title Network Resetter ^| SMT
cls
if exist logo.bat call logo.bat & echo.
echo Network Resetter
echo ================
echo Press any key to perform the operations..
pause >nul
echo.
echo [1/8] Releasing IP address...
ipconfig /release >nul 2>&1
echo [2/8] Resetting Winsock catalog...
netsh winsock reset
echo [3/8] Resetting TCP/IP stack...
netsh int ip reset
echo [4/8] Flushing DNS cache...
ipconfig /flushdns
echo [5/8] Re-registering DNS...
ipconfig /registerdns
echo [6/8] Clearing ARP cache...
arp -d *
echo [7/8] Reloading NetBIOS name cache...
nbtstat -R
nbtstat -RR
echo [8/8] Renewing IP address...
ipconfig /renew >nul 2>&1
echo.
echo Finished. A restart is required to apply the Winsock and TCP/IP resets.
echo (An "Access is denied" line during the TCP/IP reset is normal.)
echo.
choice /c YN /m "Restart now"
if errorlevel 2 exit /b 0
shutdown /r /t 5
exit