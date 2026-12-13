@echo off
cd /d "%~dp0"
fltmc >nul 2>&1 || (
    PowerShell Start -Verb RunAs '%0' 2> nul || (
        >nul pause && exit 1
    )
    exit 0
)
if not exist ces md ces
cd ces
title Computer Error Scanner
if exist ..\logo.bat call ..\logo.bat & echo.
echo Checking your computer for errors
echo -----------------------------------------
echo Performing read-only checks..
echo.
echo PHASE 1: Storage
for /f %%a in ('powershell -c "Get-Date -Format ddMMyyyy"') do set "ddmmyyyy=%%a"
set /p "chkdsk=Run chkdsk? ([Y]es/[N]o) > "
if /i "%chkdsk%"=="y" (
	echo [1] chkdsk C:
	chkdsk C: > disk-%ddmmyyyy%.log
	echo [2] chksdk C: ^(scan^)
	chkdsk C: /scan >> disk-%ddmmyyyy%.log
)
echo [3] fsutil dirty C: (check for bad drive)
fsutil dirty query C: >> disk-%ddmmyyyy%.log
if "%ERRORLEVEL%"=="0" (set "dirty_c=false") else (set "dirty_c=true")
echo [4] powershell disk Health / Operation status
powershell -c "Get-PhysicalDisk | select FriendlyName,HealthStatus,OperationalStatus" >> disk-%ddmmyyyy%.log
echo [5] powershell disk Temp / Wear / Read ^& Write error status
powershell -c "Get-PhysicalDisk | Get-StorageReliabilityCounter | select Temperature,Wear,ReadErrorsTotal,WriteErrorsTotal" >> disk-%ddmmyyyy%.log
echo [6] Free space
for /f %%a in ('powershell -c "[math]::Round((Get-PSDrive C).Free/1GB,1)"') do set "diskfree=%%a"
echo Free Space (C:): %diskfree% >> disk-%ddmmyyyy%.log
echo.
echo PHASE 2: Servicing
echo [1] sfc verify-only
sfc /verifyonly > sfc.tmp
powershell -NoProfile -Command "Get-Content -Encoding Unicode sfc.tmp | Where-Object { $_.Trim() -and $_ -notmatch 'Verification \d+%% complete' } | Out-File -Encoding ascii serv-%ddmmyyyy%.log"
del sfc.tmp
echo [2] DISM CheckHealth
DISM /Online /Cleanup-Image /CheckHealth | find /v "%%" >> serv-%ddmmyyyy%.log
echo [3] DISM ScanHealth
DISM /Online /Cleanup-Image /ScanHealth | find /v "%%" >> serv-%ddmmyyyy%.log
echo [4] DISM AnalyzeComponentStore
echo n | DISM /Online /Cleanup-Image /AnalyzeComponentStore /NoRestart | find /v "%%" >> serv-%ddmmyyyy%.log
echo [5] winmgmt Repository Verification
winmgmt /verifyrepository >> serv-%ddmmyyyy%.log
echo [6] BCDEdit enumeration
bcdedit /enum >> serv-%ddmmyyyy%.log
echo [7] Important services
sc query wuauserv >> serv-%ddmmyyyy%.log
sc query bits >> serv-%ddmmyyyy%.log
sc query cryptsvc >> serv-%ddmmyyyy%.log
echo.
echo PHASE 3: EVENTS
echo [1] Important event 
powershell Get-WinEvent -FilterHashtable @{LogName='System'; Id=41,6008; StartTime=(Get-Date).AddDays(-7)} -ErrorAction SilentlyContinue > events-%ddmmyyyy%.log
powershell Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='disk','Ntfs'; Level=1,2,3; StartTime=(Get-Date).AddDays(-7)} -ErrorAction SilentlyContinue >> events-%ddmmyyyy%.log
powershell Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-WHEA-Logger'; StartTime=(Get-Date).AddDays(-7)} -ErrorAction SilentlyContinue >> events-%ddmmyyyy%.log
powershell Get-WinEvent -FilterHashtable @{LogName='Application'; Id=1000; StartTime=(Get-Date).AddDays(-7)} -ErrorAction SilentlyContinue >> events-%ddmmyyyy%.log
echo.
echo PHASE 4: HARDWARE AND SYSTEM STATE
echo [1] PNPUtil problematic devices
pnputil /enum-devices /problem > hardsysstate-%ddmmyyyy%.log
echo [2] Minidump logs
dir C:\Windows\Minidump >> hardsysstate-%ddmmyyyy%.log
echo [3] w32tm status
w32tm /query /status >> hardsysstate-%ddmmyyyy%.log
echo [4] Firewall state
netsh advfirewall show allprofiles state >> hardsysstate-%ddmmyyyy%.log
echo [5] AV state
powershell -c "Get-MpComputerStatus | select RealTimeProtectionEnabled,AntivirusSignatureLastUpdated" >> hardsysstate-%ddmmyyyy%.log
echo [6] Basic ping
ping -n 2 8.8.8.8 >> hardsysstate-%ddmmyyyy%.log
echo [7] NSLookup test
start /min /wait "" nslookup microsoft.com 2>&1 >> hardsysstate-%ddmmyyyy%.log
echo [8] Battery report
powercfg /batteryreport >nul
echo.
set /p "repairs=READ-ONLY SCANS DONE. Run repairs? ([Y]es/[N]o) > "
if /i "%repairs%"=="y" (
	echo [1] DISM RestoreHealth
	DISM /Online /Cleanup-Image /RestoreHealth | find /v "%%" > repairs-%ddmmyyyy%.log
	echo [2] sfc repair
	sfc /scannow > sfc.tmp
	powershell -NoProfile -Command "Get-Content -Encoding Unicode sfc.tmp | Where-Object { $_.Trim() -and $_ -notmatch 'Verification \d+%% complete' } | Out-File -Append -Encoding ascii repairs-%ddmmyyyy%.log"
	del sfc.tmp
	if /i "%chkdsk%"=="y" (
		echo [3] chkdsk fix
		chkdsk C: /f >> repairs-%ddmmyyyy%.log
		echo [4] chkdsk repair
		chkdsk C: /r >> repairs-%ddmmyyyy%.log
		echo [5] chkdsk scan + forcerepair
		chkdsk C: /scan /forcerepair >> repairs-%ddmmyyyy%.log
		echo [6] chkdsk spotfix
		chkdsk C: /spotfix >> repairs-%ddmmyyyy%.log
	) else (
		echo [3-6] Skipping chkdsk
	)
	echo [7] DISM StartComponentCleanup
	DISM /Online /Cleanup-Image /StartComponentCleanup | find /v "%%" >> repairs-%ddmmyyyy%.log
	echo [8] Memory Diagnostics
	mdsched.exe >> repairs-%ddmmyyyy%.log
	echo [9] winmgmt SalvageRepository
	winmgmt /salvagerepository >> repairs-%ddmmyyyy%.log
	echo [10] winmgmt ResetRepository
	winmgmt /resetrepository >> repairs-%ddmmyyyy%.log
)
echo.
echo Done @ %TIME% %DATE%
explorer .
pause
exit