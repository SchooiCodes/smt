@echo off
fltmc >nul 2>&1 || (
    PowerShell Start -Verb RunAs '%0' 2> nul || (
        >nul pause && exit 1
    )
    exit 0
)
cd %~dp0
title Network Resetter ^| SMT
cls
if exist logo.bat call logo.bat & echo.
echo Network Resetter
echo ================
echo Press any key to perform the operations..
pause >nul
echo.
echo [1/10] Releasing IP address...
ipconfig /release
echo [2/10] Resetting Winsock catalog...
netsh winsock reset
echo [3/10] Resetting TCP/IP stack...
netsh int ip reset
echo [4/10] Resetting IPv4 settings...
netsh int ipv4 reset
echo [5/10] Resetting IPv6 settings...
netsh int ipv6 reset
echo [6/10] Flushing DNS cache...
ipconfig /flushdns
echo [7/10] Re-registering DNS...
ipconfig /registerdns
echo [8/10] Clearing ARP cache...
arp -d *
echo [9/10] Reloading NetBIOS name cache...
nbtstat -R
nbtstat -RR
echo [10/10] Renewing IP address...
ipconfig /renew
echo.
echo Finished. Restart your PC to apply the Winsock and TCP/IP resets.
pause
exit