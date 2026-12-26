@echo off
set elevate=true
cd /d %~dp0
set found=false
echo echo %~dp0 | findstr "Program Files" >nul
if %ERRORLEVEL% EQU 0 set found=true
echo echo %~dp0 | findstr "System32" >nul
if %ERRORLEVEL% EQU 0 set found=true
if "%1"=="-d" @echo on
if "%1"=="/d" @echo on
if "%1"=="--debug" @echo on
if "%1"=="/debug" @echo on
if "%1"=="-rp" start Files\autorespo.bat & goto :EOF
if "%1"=="/rp" start Files\autorespo.bat & goto :EOF
if "%1"=="--restore-point" start Files\autorespo.bat & goto :EOF
if "%1"=="/restore-point" start Files\autorespo.bat & goto :EOF
if "%1"=="-s" start cmd /c "Files\sync.bat createport" & goto :EOF
if "%1"=="/s" start cmd /c "Files\sync.bat createport" & goto :EOF
if "%1"=="--sync" start cmd /c "Files\sync.bat createport" & goto :EOF
if "%1"=="/sync" start cmd /c "Files\sync.bat createport" & goto :EOF
if "%1"=="-p" start Files\createportable.bat & goto :EOF
if "%1"=="/p" start Files\createportable.bat & goto :EOF
if "%1"=="--portable" start Files\createportable.bat & goto :EOF
if "%1"=="/portable" start Files\createportable.bat & goto :EOF
if "%1"=="-f" start https://forms.gle/kFFZmknQRkGaZA2y5 & goto :EOF
if "%1"=="/f" start https://forms.gle/kFFZmknQRkGaZA2y5 & goto :EOF
if "%1"=="--feedback" start https://forms.gle/kFFZmknQRkGaZA2y5 & goto :EOF
if "%1"=="/feedback" start https://forms.gle/kFFZmknQRkGaZA2y5 & goto :EOF
if "%1"=="-i" call :install & goto :EOF
if "%1"=="/i" call :install & goto :EOF
if "%1"=="--install" call :install & goto :EOF
if "%1"=="/install" call :install & goto :EOF
if "%1"=="-w" start https://smt.xubi.org & goto :EOF
if "%1"=="/w" start https://smt.xubi.org & goto :EOF
if "%1"=="--website" start https://smt.xubi.org & goto :EOF
if "%1"=="/website" start https://smt.xubi.org & goto :EOF
if "%1"=="-na" set elevate=false
if "%1"=="/na" set elevate=false
if "%1"=="--noadmin" set elevate=false
if "%1"=="/noadmin" set elevate=false
if "%1"=="-32" start Files\s32.bat & goto :EOF
if "%1"=="/32" start Files\s32.bat & goto :EOF
if "%1"=="--system32" start Files\s32.bat & goto :EOF
if "%1"=="/system32" start Files\s32.bat & goto :EOF
if "%1"=="-pf" start Files\pf.bat & goto :EOF
if "%1"=="/pf" start Files\pf.bat & goto :EOF
if "%1"=="--program-files" start Files\pf.bat & goto :EOF
if "%1"=="/program-files" start Files\pf.bat & goto :EOF
if "%1"=="-h" goto help
if "%1"=="/h" goto help
if "%1"=="--help" goto help
if "%1"=="/help" goto help
REM if "%1"=="-hide" set "github=."
REM if "%1"=="--hide" set "github=."
cls
set vnum=2.3
set version=v%vnum%
cd Files
call logo.bat
echo.
echo Starting SMT..
set "admin_needed=false"
if "%elevate%"=="true" (
	if "%found%"=="true" (
		set "admin_needed=true"
		fltmc >nul 2>&1 || (
			echo %RESET%[%BRIGHT_RED%-%RESET%] SMT is installed in an admin folder! Restarting as admin..
			PowerShell Start -Verb RunAs '%0' %* 2> nul || (
				>nul pause && exit 1
			)
			exit 0
		)
		echo %RESET%[%BRIGHT_GREEN%+%RESET%] SMT is installed in an admin folder, but is already running as admin. Continuing..
	)
	if "%found%"=="false" echo %RESET%[%BRIGHT_GREEN%+%RESET%] SMT is not installed in an admin folder, continuing without escalation..	
	set found=false
)
net session >nul 2>&1 && set "elevated=true" || set "elevated=false"
echo %RESET%[%BRIGHT_YELLOW%~%RESET%] Fetching OS info..
for /f "tokens=4-7 delims=[.] " %%i in ('ver') do @(
	if "%%i"=="Version" (
		set windowsver=%%j
	) else (
		set windowsver=%%i
	)
)
for /f "tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v ProductName ^| find "ProductName"') do set "ProductName=%%b"
for /f "tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v CurrentBuild ^| find "CurrentBuild"') do set "CurrentBuild=%%b"
for /f "tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v DisplayVersion ^| find "DisplayVersion"') do set "DisplayVersion=%%b"
for /f "tokens=2,*" %%a in ('reg query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" /v UBR ^| find "UBR"') do set "UBR=%%b"
if %CurrentBuild% GEQ 22000 set "ProductName=%ProductName:Windows 10=Windows 11%
cscript C:\Windows\System32\slmgr.vbs /xpr | find "The machine is permanently activated." >nul
if %ERRORLEVEL% EQU 0 (set "win_activated=true") ELSE (set "win_activated=false")
call setting.bat get verboseboot System verboseboot
call setting.bat get hex Visuals color
if "%verboseboot%"=="true" echo %RESET%[%BRIGHT_GREEN%+%RESET%] Changing color..
color %color%
call setting.bat get coloring Visuals coloring
if "%verboseboot%"=="true" echo %RESET%[%BRIGHT_YELLOW%~%RESET%] Checking for text coloring..
if %WINDOWSVER% GEQ 10 if "%coloring%"=="true" (
	if "%verboseboot%"=="true" echo %RESET%[%BRIGHT_GREEN%+%RESET%] Windows version is 10+, enabling text coloring.. 
	call config\tc.bat
) else (
	if "%verboseboot%"=="true" echo [-] Windows version is not 10+, disabling text coloring.. 
	call setting.bat flip coloring Visuals coloring %coloring% >nul 2>&1
	call config\tcoff.bat
)
FOR /F "tokens=* delims=" %%x in ('powershell Get-ExecutionPolicy') do (
	echo %RESET%[%BRIGHT_YELLOW%~%RESET%] Checking Powershell execution policy..
	set "policy=%%x"
)
if "%policy%"=="Unrestricted" echo %RESET%[%BRIGHT_GREEN%+%RESET%] Current Powershell execution policy is OK.
if NOT "%policy%"=="Unrestricted" (
	echo %RESET%[%BRIGHT_GREEN%+%RESET%] Changing Powershell execution policy..
	powershell Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy Unrestricted -Force; 
)
if "%verboseboot%"=="true" echo %RESET%[%BRIGHT_YELLOW%~%RESET%] Checking if this SMT installation is a portable..
call setting.bat get isportable System portable
call setting.bat get smtinpath System inpath
if NOT "%portable%"=="true" (
	if "%verboseboot%"=="true" echo %RESET%[%BRIGHT_RED%-%RESET%] SMT is not a portable.
	if not "%inpath%"=="skip" if "%verboseboot%"=="true" echo %RESET%[%BRIGHT_YELLOW%~%RESET%] Checking if SMT is in the PATH..
) else (
	if "%verboseboot%"=="true" echo %RESET%[%BRIGHT_GREEN%+%RESET%] SMT is a portable.
)
if /i "%inpath%"=="false" echo %RESET%[%BRIGHT_RED%-%RESET%] SMT is not in the PATH! Adding SMT to it..
if /i "%inpath%"=="true" echo %RESET%[%BRIGHT_GREEN%+%RESET%] SMT is in the PATH.
if /i "%inpath%"=="false" set "OLD_DATA="
if /i "%inpath%"=="false" set "OLD_TYPE=REG_SZ"
if /i "%inpath%"=="false" if "%elevated%"=="true" for /f "tokens=1,2,*" %%a in ('reg query "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul') do if /i "%%b"=="REG_SZ" set "OLD_DATA=%%c" & set "OLD_TYPE=REG_SZ"
if /i "%inpath%"=="false" if "%elevated%"=="true" for /f "tokens=1,2,*" %%a in ('reg query "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul') do if /i "%%b"=="REG_EXPAND_SZ" set "OLD_DATA=%%c" & set "OLD_TYPE=REG_EXPAND_SZ"
if /i "%inpath%"=="false" if NOT "%elevated%"=="true" for /f "tokens=1,2,*" %%a in ('reg query "HKEY_CURRENT_USER\Environment" /v Path 2^>nul') do if /i "%%b"=="REG_SZ" set "OLD_DATA=%%c" & set "OLD_TYPE=REG_SZ"
if /i "%inpath%"=="false" if NOT "%elevated%"=="true" for /f "tokens=1,2,*" %%a in ('reg query "HKEY_CURRENT_USER\Environment" /v Path 2^>nul') do if /i "%%b"=="REG_EXPAND_SZ" set "OLD_DATA=%%c" & set "OLD_TYPE=REG_EXPAND_SZ"
if not defined OLD_DATA set OLD_DATA=Placeholder
if /i "%inpath%"=="false" if "%OLD_DATA:~-1%"==";" set OLD_DATA=%OLD_DATA%
if /i "%inpath%"=="false" if NOT "%OLD_DATA:~-1%"==";" set OLD_DATA=%OLD_DATA%;
if /i "%inpath%"=="false" echo Old PATH EnvVar:>config\old_path.txt & echo.>>config\old_path.txt & echo %OLD_DATA%>>config\old_path.txt
if /i "%inpath%"=="false" if "%elevated%"=="true" reg add "HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path /t %OLD_TYPE% /d "%OLD_DATA%C:\Program Files\SMT;" /f >nul
if /i "%inpath%"=="false" if NOT "%elevated%"=="true" reg add "HKEY_CURRENT_USER\Environment" /v Path /t %OLD_TYPE% /d "%OLD_DATA%C:\Program Files\SMT;" /f >nul
if /i "%inpath%"=="false" call ini.bat /i smtinpath /s System /v true config\settings.ini >nul & set "inpath=true"
if /i "%inpath%"=="true" echo @"%%~dp0SchooiMultitool.bat" %%*>..\SMT.bat
echo %RESET%[%BRIGHT_YELLOW%~%RESET%] Checking for internet..
ping -n 2 -w 700 1.1.1.1 | find "TTL=" >nul
if "%ERRORLEVEL%"=="1" (set "internet=nc" & echo %RESET%[%BRIGHT_RED%-%RESET%] You are not connected to the internet.) else (set "internet=c" & echo %RESET%[%BRIGHT_GREEN%+%RESET%] You are connected to the internet.)
if "%internet%"=="c" echo %RESET%[%BRIGHT_YELLOW%~%RESET%] Checking if a usage ping has been sent.. & call setting.bat get usagepingsent System sent
if "%internet%"=="c" (
	if /i "%sent%"=="false" (
		echo %RESET%[%BRIGHT_RED%-%RESET%] Installation ping has not been sent, sending now.. 
		curl -s -X POST "https://counter-api.schooicodes.workers.dev/count/smt/pings" -H "X-Device-Hostname: %USERNAME%@%COMPUTERNAME%" >nul 2>&1 
		call setting.bat flip usagepingsent System sent %sent%
	) else (
		echo %RESET%[%BRIGHT_GREEN%+%RESET%] Installation ping has already been sent, sending hearbeat..
		curl -s -X POST "https://counter-api.schooicodes.workers.dev/count/smt/pings" -H "X-Device-Hostname: %USERNAME%@%COMPUTERNAME%" -H "X-Device-Register-Only: true" >nul 2>&1
	)
	echo [%BRIGHT_YELLOW%~%RESET%] Fetching usage ping count.. 
	for /f "tokens=* delims=" %%a in ('powershell -Command "$ProgressPreference = 'SilentlyContinue'; (irm https://counter-api.schooicodes.workers.dev/count/smt/pings).value"') do (set "pings=%%a" && echo [%BRIGHT_GREEN%+%RESET%] Total usage pings: %%a)
	echo %RESET%[%BRIGHT_YELLOW%~%RESET%] Checking for updates..
	powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; irm https://raw.githubusercontent.com/SchooiCodes/smt/main/Files/config/version -OutFile %TEMP%\version"
	for /f "tokens=* delims=" %%a in (%TEMP%\version) do (
		set "latest_upd=%%a"
		for /f "tokens=* delims=" %%b in (config\version) do (
			set "current_upd=%%b"
			if NOT "%%a"=="%%b" (
				echo %RESET%[%BRIGHT_GREEN%+%RESET%] %%a update available! 
				setlocal enabledelayedexpansion
				choice /c YN /t 30 /D Y /N /M "[?] Would you like to install it now? [Y/N] "
				if "!ERRORLEVEL!"=="1" (
					if NOT "%portable%"=="true" (
						if not exist "%TEMP%\smt" md "%TEMP%\smt"
						copy /y NUL "%TEMP%\SMT\SkipMSGBox" >nul
						start /WAIT /MIN "" add_exclusion.bat
						powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; irm https://github.com/SchooiCodes/smt/raw/main/Schooi`'s%%20Multitool%%20Setup.exe -OutFile %TEMP%\SMT\SMTSetup.exe"
						"%TEMP%\SMT\SMTSetup.exe" /S
						rd /s /q "%TEMP%\SMT" >nul
						if /i "%sent%"=="true" (
							echo [~] Ensuring a usage ping doesn't get sent again.. ^(it has already been sent^)
							call setting.bat set usagepingsent System sent true
						)
						if /i "%inpath%"=="true" (
							echo [~] Ensuring SMT doesn't get re-added to PATH.. ^(it has already been added^)
							call setting.bat set smtinpath System inpath true
						)
						echo [+] SMT was updated, if the script doesn't automatically restart, start it again to continue.
						timeout /t 5 /NOBREAK >nul
						exit
					) else (
						start cmd /c "sync.bat %*"
						exit
					)
				) else (
					echo [-] Update skipped. Continuing...
				)
				endlocal
			)
			if "%%a"=="%%b" echo %RESET%[%BRIGHT_GREEN%+%RESET%] SMT is up to date.
		)
	)
)
if "%verboseboot%"=="true" echo %RESET%[%BRIGHT_YELLOW%~%RESET%] Checking for automatic window resizing.. 
call setting.bat get resizing Visuals resizing
if "%verboseboot%"=="true" if "%resizing%"=="true" (echo %RESET%[%BRIGHT_GREEN%+%RESET%] Automatic window resizing enabled.) else (echo %RESET%[%BRIGHT_RED%-%RESET%] Automatic window resizing disabled.)
if "%verboseboot%"=="true" echo %RESET%[%BRIGHT_YELLOW%~%RESET%] Checking for disclaimer visibility.. 
call setting.bat get disclaimers Visuals disclaimers
if "%verboseboot%"=="true" if "%disclaimers%"=="true" (echo %RESET%[%BRIGHT_GREEN%+%RESET%] Disclaimer visibility enabled.) else (echo %RESET%[%BRIGHT_RED%-%RESET%] Disclaimer visibility disabled.)
if "%verboseboot%"=="true" echo %RESET%[%BRIGHT_YELLOW%~%RESET%] Checking for feedback prompt visibility.. 
call setting.bat get feedback Visuals feedback
if "%verboseboot%"=="true" if "%feedback%"=="true" (echo %RESET%[%BRIGHT_GREEN%+%RESET%] Feedback prompt visibility enabled.) else (echo %RESET%[%BRIGHT_RED%-%RESET%] Feedback prompt visibility disabled.)
if "%verboseboot%"=="na" echo %RESET%[%BRIGHT_RED%-%RESET%] Settingfile corruption found! Running repair.. & call :repair
if "%color%"=="na" echo %RESET%[%BRIGHT_RED%-%RESET%] Settingfile corruption found! Running repair.. & call :repair
if "%coloring%"=="na" echo %RESET%[%BRIGHT_RED%-%RESET%] Settingfile corruption found! Running repair.. & call :repair
if "%portable%"=="na" echo %RESET%[%BRIGHT_RED%-%RESET%] Settingfile corruption found! Running repair.. & call :repair
if "%inpath%"=="na" echo %RESET%[%BRIGHT_RED%-%RESET%] Settingfile corruption found! Running repair.. & call :repair
if "%sent%"=="na" echo %RESET%[%BRIGHT_RED%-%RESET%] Settingfile corruption found! Running repair.. & call :repair
if "%resizing%"=="na" echo %RESET%[%BRIGHT_RED%-%RESET%] Settingfile corruption found! Running repair.. & call :repair
if "%disclaimers%"=="na" echo %RESET%[%BRIGHT_RED%-%RESET%] Settingfile corruption found! Running repair.. & call :repair
if "%feedback%"=="na" echo %RESET%[%BRIGHT_RED%-%RESET%] Settingfile corruption found! Running repair.. & call :repair
REM timeout /t 3 /NOBREAK >nul
REM set old_dir=%~dp0\Files
set scriptpath=%cd%
if "%disclaimers%"=="true" (goto rpoint) else (goto start)

REM :rpoint
REM REM Anti-Piracy
REM if "%CD:~0,3%"=="C:\" if exist "C:\Program Files\SMT\needed_file.schm" goto rpoint
REM if exist "%CD:~0,2%\needed_file.schm" goto rpoint
REM if exist "setup.bat" goto setup
REM goto pirated

:setup
title [SMT ^| %version%] Setup
call logo.bat
echo.
echo Setup
echo ===============================
echo First time running, setup needed...
start setup.bat
pause >nul
cls
goto rpoint

:compatibility
if "%resizing%"=="true" mode con cols=88 lines=19
title [SMT ^| %version%] Compatibility Issue
cls
call logo.bat
echo.
echo You are currently using an unsupported version of Windows! Most tools may not work. 
echo Despite this, efforts have been made to add compatibility for older Windows versions.
echo SMT still does not work perfectly on machines running Windows 8 or below.
echo For complete functionality, consider switching to Windows 10 or later.
pause
goto start

:feedback
set "feedbackprompted=true"
if "%resizing%"=="true" mode con cols=80 lines=20
title [SMT ^| %version%] Feedback Request
cls
call logo.bat
chcp 65001 >nul
echo.
echo %BRIGHT_RED%I NEED YOUR HELP%RESET% - Feedback Request
echo %GRADIENT_LINE2%
echo Hey there! %GOLD%Thank you for using SMT%RESET% %BRIGHT_RED%^<3%RESET%
echo Schooi's Multitool is a project driven by %BRIGHT_CYAN%one%RESET% man.
echo User feedback would %BRIGHT_GREEN2%greatly%RESET% help the development of this project.
set /p openfeedback=Would you like to open the %CYAN%feedback form%RESET%? ([%BRIGHT_GREEN%Y%RESET%]es/[%BRIGHT_RED%N%RESET%]o/[%BRIGHT_CYAN%D%RESET%]on't show again): 
if /i "%openfeedback%"=="Y" start https://forms.gle/kFFZmknQRkGaZA2y5 & goto start
if /i "%openfeedback%"=="N" goto start
if /i "%openfeedback%"=="D" call setting flip feedback System feedback %feedback% & goto start
goto feedback

:rpoint
if "%resizing%"=="true" mode con cols=75 lines=16
title [SMT ^| %version%] Restore Point
cls
call logo.bat
echo.
echo I, Schooi, am %BRIGHT_RED%NOT%RESET% responsible for any damage caused by this program. 
set /p rpoint=Would you like to create a %CYAN%system restore point%RESET%? (%BRIGHT_GREEN%Y%RESET%/%BRIGHT_RED%N%RESET%): 
if /i "%rpoint%"=="Y" start autorespo.bat
cls
if %WINDOWSVER% LEQ 6 goto compatibility

:start
if "%feedback%"=="true" if not "%feedbackprompted%"=="true" set /a r=%RANDOM% %% 7 & if "%r%"=="0" goto feedback
set "feedbackprompted=false"
if "%resizing%"=="true" mode con cols=80 lines=24
REM FOR /F "tokens=* delims=" %%x in (config\color.ini) DO color %%x
title SMT ^| %version%
cls
call logo.bat
chcp 65001 >nul
if %WINDOWSVER% GEQ 10 echo %CYAN%┌────────────────────┬──────┬──────────────────┐%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%│%RESET% Schooi's Multitool %CYAN%│%RESET% %version% %CYAN%│%RESET% Made by %GRADIENT_DISCORD% %CYAN%│%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%└────────────────────┴──────┴──────────────────┘%RESET%
echo Hello, %BRIGHT_BLUE%%username%%RESET%. What would you like to do?
echo 1. Go to the tools
REM echo 3. Edit this script
REM echo 4. Restart this script (to apply any changes)
echo 2. View info about this script
echo 3. View credits
echo 4. Send feedback
echo 5. Settings
echo.
set /p choice=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%choice%"=="1" goto tools
if /i "%choice%"=="2" goto info
if /i "%choice%"=="3" goto credits
if /i "%choice%"=="4" start https://forms.gle/kFFZmknQRkGaZA2y5 & goto start
if /i "%choice%"=="5" goto settings
if /i "%choice%"=="%username%On" @echo on & goto start
if /i "%choice%"=="%username%Off" @echo off & goto start
if /i "%choice%"=="sc" goto secrets
if /i "%choice%"=="pf" start pf & goto start
if /i "%choice%"=="32" start s32 & goto start
if /i "%choice%"=="99" goto history
if /i "%choice%"=="cl" goto color 
if /i "%choice%"=="shutdown" shutdown -s -t 0
if /i "%choice%"=="restart" shutdown -r -t 0
if /i "%choice%"=="bios" shutdown -r -fw -t 0
if /i "%choice%"=="git" start https://github.com/SchooiCodes/smt & goto start
if /i "%choice%"=="web"  start https://smt.xubi.org & goto start
if /i "%choice%"=="tcon" call setting set coloring Visuals coloring true & call config\tc.bat
if /i "%choice%"=="tcoff" call setting set coloring Visuals coloring false & call config\tcoff.bat
if /i "%choice%"=="mdon" call setting set resizing Visuals resizing true & goto start
if /i "%choice%"=="mdoff" call setting set resizing Visuals resizing false & mode con cols=120 lines=30 & goto start
if /i "%choice%"=="discon" call setting set disclaimers Visuals disclaimers true & goto start
if /i "%choice%"=="discoff" call setting set disclaimers Visuals disclaimers false & goto start
if /i "%choice%"=="feedbackon" call setting set feedback Visuals feedback true & goto start
if /i "%choice%"=="feedbackoff" call setting set feedback Visuals feedback false & goto start
if /i "%choice%"=="verbbooton" call setting set verboseboot System verboseboot true & goto start
if /i "%choice%"=="verbbootoff" call setting set verboseboot System verboseboot false & goto start
if /i "%choice%"=="update" echo. & type ..\updatelogs.txt & echo. & goto :EOF & goto start
if /i "%choice%"=="edit" (cd .. & notepad.exe "SchooiMultitool.bat" & cd "Files") & goto start
if /i "%choice%"=="rs" start restart.bat & exit
if /i "%choice%"=="forceupd" echo forced>config\version & start restart.bat & exit
if /i "%choice%"=="forcefeedback" goto feedback
if /i "%choice%"=="port" start createportable & goto start
if NOT "%choice%"=="" %choice%
if %ERRORLEVEL% EQU 0 pause >nul
goto start

REM :tools
REM if "%resizing%"=="true" mode con cols=80 lines=36
REM cls
REM call logo.bat
REM title [SMT ^| %version%] Tools
REM echo.
REM echo Choose a tool:
REM call :esgbo
REM echo.
REM set /p ch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
REM if /i "%ch%"=="B" cls & goto start
REM if /i "%ch%"=="E" goto end
REM if /i "%ch%"=="C" set findstring=
REM if "%ch%"=="/" set /p "findstring=Enter search term: "
REM if "%ch%"=="/" set findstring=^| find /I "%findstring%"
REM if "%ch%"=="cd" echo %cd% & goto :EOF >nul
REM set "%ch%"="nul"
REM cls
REM goto Tools

:tools
if "%resizing%"=="true" mode con cols=80 lines=32
title [SMT ^| %version%] Tools
cls
call logo.bat
echo.
echo Choose a tool:
call :esgbo
echo 1. Apps %findstring%
echo 2. Danger Zone %findstring%
echo 3. Network %findstring%
echo 4. Fixes %findstring%
echo 5. Cracks %findstring%
echo 6. System Administration %findstring%
echo 7. Utilities %findstring%
echo 8. Fun %findstring%
echo ?. ??? %findstring%
echo.
set /p ch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%ch%"=="B" set findstring= & cls & goto start
if /i "%ch%"=="E" goto end
if /i "%ch%"=="C" set findstring=
if "%ch%"=="/" set /p "findstring=Enter search term: "
if "%ch%"=="/" set findstring=^| find /I "%findstring%"
if "%ch%"=="1" goto Apps
if "%ch%"=="2" if "%disclaimers%"=="true" (goto ddisc) else (goto Danger)
if "%ch%"=="3" goto Network
if "%ch%"=="4" goto fixes
if "%ch%"=="5" goto cracks
if "%ch%"=="6" goto sysadmin
if "%ch%"=="7" goto utils
if "%ch%"=="8" goto fun
REM if "%ch%"=="cd" echo %cd% & goto :EOF>nul
if "%ch%"=="?" start mystery.bat
cls
goto tools


REM :1
REM cls
REM title SMT ^| %version%
REM call logo.bat
REM echo.
REM echo I am not responsible for any damage caused by this program. 
REM set /p rpoint=Would you like to create a system restore point? (Y/N): 
REM if /i "%rpoint%"=="Y" start autorespo.bat
REM cls

:apps
if "%resizing%"=="true" mode con cols=80 lines=32
title [SMT ^| %version%] Tools ^> Apps
cls
call logo.bat
echo.
echo Apps
echo ====
echo Choose a category:
call :sgbo
echo 1. System Administration
echo 2. Optimizations and Tweaks
echo 3. Internet
echo 4. Media
echo 5. Miscellaneous
echo 6. Privacy and Security
echo 7. Gaming
echo 8. Development
echo.
set /p appch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%appch%"=="B" cls & goto tools
if /i "%appch%"=="C" set findstring=
if "%appch%"=="/" set /p "findstring=Enter search term: "
if "%appch%"=="/" set findstring=^| find /I "%findstring%"
if "%appch%"=="1" goto sysapps
if "%appch%"=="2" goto twapps
if "%appch%"=="3" goto netapps
if "%appch%"=="4" goto medapps
if "%appch%"=="5" goto miscapps
if "%appch%"=="6" goto privapps
if "%appch%"=="7" goto gameapps
if "%appch%"=="8" goto devapps
goto apps

:sysapps
if "%resizing%"=="true" mode con cols=80 lines=34
title [SMT ^| %version%] Tools ^> Apps ^> System Administration
cls
call logo.bat
echo.
echo System Administration
echo =====================
echo Choose a tool:
call :gbo
echo 1. Geek Uninstaller %findstring%
echo 2. Revo Uninstaller %findstring%
echo 3. Command Prompt %findstring%
echo 4. Powershell %findstring%
echo 5. Powershell 7 %findstring%
echo 6. Powershell (Installer for devices that don't have it) %findstring%
echo 7. Winget %findstring%
echo 8. Chocolatey (choco, package manager) %findstring%
echo 9. Scoop (package manager) %findstring%
echo 10. Process Hacker %findstring%
echo 11. RustDesk %findstring%
echo 12. AnyDesk %findstring%
echo 13. Display Driver Uninstaller %findstring%
echo 14. NVCleanstall %findstring%
echo.
set /p sysappch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%sysappch%"=="B" cls & goto apps
if "%sysappch%"=="1" start Apps\geek.bat
if "%sysappch%"=="2" start Apps\rvu.bat
if "%sysappch%"=="3" start cmd & cd %olddir%
if "%sysappch%"=="4" start Apps\powershell & cd %olddir%
if "%sysappch%"=="5" start Apps\ps7.bat
if "%sysappch%"=="6" start Apps\pswin7.bat
if "%sysappch%"=="7" start Apps\wg.bat
if "%sysappch%"=="8" start Apps\getchoco.bat
if "%sysappch%"=="9" start Apps\getscoop.bat
if "%sysappch%"=="10" start Apps\pch.bat
if "%sysappch%"=="11" start Apps\rdk.bat
if "%sysappch%"=="12" start Apps\adk.bat
if "%sysappch%"=="13" start Apps\ddu.bat
if "%sysappch%"=="14" start Apps\nvc.bat
goto sysapps

:twapps
if "%resizing%"=="true" mode con cols=80 lines=28
title [SMT ^| %version%] Tools ^> Apps ^> Optimizations and Tweaks
cls
call logo.bat
echo.
echo Optimizations and Tweaks
echo ========================
echo Choose a tool:
call :gbo
echo 1. Wintoys %findstring%
echo 2. Windows PC Manager %findstring%
echo 3. Chris Titus Tool %findstring%
echo 4. Ultimate Windows Tweaker %findstring%
echo 5. Winaero Tweaker %findstring%
echo 6. Windhawk %findstring%
echo.
set /p twappch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%twappch%"=="B" cls & goto apps
if "%twappch%"=="1" start Apps\wintoys.bat
if "%twappch%"=="2" start Apps\pcm.bat
if "%twappch%"=="3" start Apps\ctt.bat
if "%twappch%"=="4" start Apps\uwt.bat
if "%twappch%"=="5" start Apps\wat.bat
if "%twappch%"=="6" start Apps\whk.bat
goto twapps

:netapps
if "%resizing%"=="true" mode con cols=80 lines=29
title [SMT ^| %version%] Tools ^> Apps ^> Internet
cls
call logo.bat
echo.
echo Internet
echo ========
echo Choose a tool:
call :gbo
echo 1. Chrome %findstring%
echo 2. Firefox %findstring%
echo 3. Supermium (Chromium fork for legacy machines) %findstring%
echo 4. Telegram %findstring%
echo 5. Discord %findstring%
echo 6. Vencord %findstring%
echo 7. qBittorrent %findstring%
echo.
set /p netappch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%netappch%"=="B" cls & goto apps
if "%netappch%"=="1" start Apps\chrome.bat
if "%netappch%"=="2" start Apps\firefox.bat
if "%netappch%"=="3" start Apps\spm.bat
if "%netappch%"=="4" start Apps\telegram.bat
if "%netappch%"=="5" start Apps\dc.bat
if "%netappch%"=="6" start Apps\vc.bat
if "%netappch%"=="7" start Apps\qbt.bat
goto netapps

:medapps
if "%resizing%"=="true" mode con cols=80 lines=34
title [SMT ^| %version%] Tools ^> Apps ^> Media
cls
call logo.bat
echo.
echo Media
echo =====
echo Choose a tool:
call :gbo
echo 1. Audacity %findstring%
echo 2. Spotify %findstring%
echo 3. Spotify (No Ads) [OLD, USE SPICETIFY (4) INSTEAD] %findstring%
echo 4. Spicetify (Spotify with no ads + enhancements) %findstring%
echo 5. ShareX %findstring%
echo 6. Lightshot %findstring%
echo 7. Paint.NET %findstring%
echo 8. IrfanView %findstring%
echo 9. CapCut Pro (free, guide included) %findstring%
echo 10. Stacher7 %findstring%
echo 11. OBS Studio %findstring%
echo 12. K-Lite Codec Pack Standard %findstring%
echo.
set /p medappch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%medappch%"=="B" cls & goto apps
if "%medappch%"=="1" start Apps\aud.bat
if "%medappch%"=="2" start Apps\spt.bat
if "%medappch%"=="3" start Apps\bts.bat
if "%medappch%"=="4" start Apps\spct.bat
if "%medappch%"=="5" start Apps\sharex.bat
if "%medappch%"=="6" start Apps\lst.bat
if "%medappch%"=="7" start Apps\pdn.bat
if "%medappch%"=="8" start Apps\ifv.bat
if "%medappch%"=="9" start Apps\cc.bat
if "%medappch%"=="10" start Apps\st7.bat
if "%medappch%"=="11" start Apps\obs.bat
if "%medappch%"=="12" start Apps\klc.bat
goto medapps

:miscapps
if "%resizing%"=="true" mode con cols=80 lines=33
title [SMT ^| %version%] Tools ^> Apps ^> Miscellaneous
cls
call logo.bat
echo.
echo Miscellaneous
echo =============
echo Choose a tool:
call :gbo
echo 1. SuperF4 %findstring%
echo 2. Fastfetch %findstring%
echo 3. 7zip %findstring%
echo 4. Notepad++ %findstring%
echo 5. Everything %findstring%
echo 6. Recuva %findstring%
echo 7. Blip %findstring%
echo 8. Win10 Widgets + Rainmeter 4.0 %findstring%
echo 9. Rainmeter %findstring%
echo 10. Keyviz %findstring%
echo 11. f.lux %findstring%
echo 12. X-MouseButtonControl %findstring%
echo 13. TinyTask %findstring%
echo 14. GS AutoClicker %findstring%
echo 15. OP AutoClicker %findstring%
echo.
set /p miscappch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%miscappch%"=="B" cls & goto apps
if "%miscappch%"=="1" start Apps\SuperF4.bat
if "%miscappch%"=="2" start Apps\fastfetch.bat
if "%miscappch%"=="3" start Apps\7z.bat
if "%miscappch%"=="4" start Apps\npp.bat
if "%miscappch%"=="5" start Apps\evt.bat
if "%miscappch%"=="6" start Apps\rcv.bat
if "%miscappch%"=="7" start Apps\blip.bat
if "%miscappch%"=="8" start Apps\w10wr4.bat
if "%miscappch%"=="9" start Apps\rmt.bat
if "%miscappch%"=="10" start Apps\kvz.bat
if "%miscappch%"=="11" start Apps\flux.bat
if "%miscappch%"=="12" start Apps\xmbc.bat
if "%miscappch%"=="13" start Apps\tsk.bat
if "%miscappch%"=="14" start Apps\gsc.bat
if "%miscappch%"=="15" start Apps\opac.bat
goto miscapps

:privapps
if "%resizing%"=="true" mode con cols=80 lines=26
title [SMT ^| %version%] Tools ^> Apps ^> Media
cls
call logo.bat
echo.
echo Privacy and Security
echo ====================
echo Choose a tool:
call :gbo
echo 1. Malwarebytes %findstring%
echo 2. Proton VPN %findstring%
echo 3. Bitdefender Free %findstring%
echo 4. ExifCleaner %findstring%
echo 5. Bitwarden %findstring%
echo.
set /p privappch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%privappch%"=="B" cls & goto apps
if "%privappch%"=="1" start Apps\mbam.bat
if "%privappch%"=="2" start Apps\pvpn.bat
if "%privappch%"=="3" start Apps\bit.bat
if "%privappch%"=="4" start Apps\exf.bat
if "%privappch%"=="5" start Apps\bwd.bat
goto privapps

:gameapps
if "%resizing%"=="true" mode con cols=80 lines=28
title [SMT ^| %version%] Tools ^> Apps ^> Gaming
cls
call logo.bat
echo.
echo Gaming
echo ======
echo Choose a tool:
call :gbo
echo 1. Playit.gg %findstring%
echo 2. Prism Launcher %findstring%
echo 3. SKLauncher %findstring%
echo 4. Logitech G HUB %findstring%
echo 5. Steam %findstring%
echo 6. Hydra Launcher %findstring%
echo.
set /p gameappch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%gameappch%"=="B" cls & goto apps
if "%gameappch%"=="1" start Apps\plt.bat
if "%gameappch%"=="2" start Apps\psm.bat
if "%gameappch%"=="3" start Apps\skl.bat
if "%gameappch%"=="4" start Apps\lgh.bat
if "%gameappch%"=="5" start Apps\stm.bat
if "%gameappch%"=="6" start Apps\hyd.bat
goto gameapps

:devapps
if "%resizing%"=="true" mode con cols=80 lines=30
title [SMT ^| %version%] Tools ^> Apps ^> Development
cls
call logo.bat
echo.
echo Development
echo ===========
echo Choose a tool:
call :gbo
echo 1. Git %findstring%
echo 2. Github Desktop %findstring%
echo 3. Node.js %findstring%
echo 4. pnpm %findstring%
echo 5. Python Install Manager %findstring%
echo 6. WakaTime for Windows %findstring%
echo 7. VS Code %findstring%
echo 8. uv %findstring%
echo.
set /p devappch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%devappch%"=="B" cls & goto apps
if "%devappch%"=="1" start Apps\git.bat
if "%devappch%"=="2" start Apps\gitd.bat
if "%devappch%"=="3" start Apps\njs.bat
if "%devappch%"=="4" start Apps\pnpm.bat
if "%devappch%"=="5" start Apps\pim.bat
if "%devappch%"=="6" start Apps\wkt.bat
if "%devappch%"=="7" start Apps\vsc.bat
if "%devappch%"=="8" start Apps\uv.bat
goto devapps

:ddisc
if "%resizing%"=="true" mode con cols=98 lines=25
title [SMT ^| %version%] Tools ^> Danger Zone ^> Disclaimer
set "dotheyknow="
cls
call logo.bat
echo.
echo %BRIGHT_RED%[WARNING]%RESET% Entering Danger Zone
echo %BRIGHT_RED%==============================%RESET%
echo This category is intended purely for %BRIGHT_RED%TESTING%RESET% and %BRIGHT_RED%EXPERIMENTAL TOOLS%RESET%.
echo The tools inside can be harmful towards you or others, and are %BRIGHT_RED%ONLY%RESET% meant for %BRIGHT_RED%AUTHORIZED USE%RESET%.
echo If you do not know what you are doing, or have malicious intents, please go back.
echo.
echo %BRIGHT_RED%[!] DISCLAIMER:%RESET% No warranty, no liability for damage, data loss, or misuse.
echo Only run these tools against systems/data you own or are authorized to test.
echo You are responsible for complying with all applicable laws.
echo %BRIGHT_RED%==============================%RESET%
set /p "dotheyknow=Type "%BRIGHT_RED%I KNOW WHAT I AM DOING%RESET%" to proceed, or leave blank to go back > "
if /i NOT "%dotheyknow%"=="I KNOW WHAT I AM DOING" cls & goto tools
goto danger

:danger
if "%resizing%"=="true" mode con cols=80 lines=30
title [SMT ^| %version%] Tools ^> Danger Zone
cls
call logo.bat
echo.
echo Danger Zone
echo ===========
echo Choose a tool:
call :gbo
echo 1. Windows Destroyer
echo 2. Info Stealer (OLD)
echo 3. Info Stealer Generator (NEW)
echo 4. Disk Space Filler
echo 5. Time Freezer
echo 6. UAC Disabler
echo 7. utilman Trick Applier
echo 8. Schnuker
echo.
set /p dangch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%dangch%"=="B" cls & goto tools
if "%dangch%"=="1" start WDDL.bat
if "%dangch%"=="2" start InfoFinder.bat
if "%dangch%"=="3" start isg.bat
if "%dangch%"=="4" start dsf.bat
if "%dangch%"=="5" start tf.bat
if "%dangch%"=="6" start uacd.bat
if "%dangch%"=="7" start uta.bat
if "%dangch%"=="8" cd Schnuker & start install.bat & cd..
goto danger

:Network
if "%resizing%"=="true" mode con cols=80 lines=35
title [SMT ^| %version%] Tools ^> Network
cls
call logo.bat
echo.
echo Network
echo ======
echo Choose a tool:
call :gbo
echo 1. IP Logger
echo 2. IP Geolocator
echo 3. IP Pinger
echo 4. IPv6 Disabler
echo 5. IPv6 Re-enabler
echo 6. Easy DNS Changer
echo 7. SMB Bruteforcer
echo 8. Wi-Fi Password Shower
echo 9. Network Speedtest
echo 10. Website Blocker
echo 11. NS Lookupper
echo 12. Internet Route Tracer
echo 13. Network Resetter
echo.
set /p netch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%netch%"=="B" cls & goto tools
if "%netch%"=="1" start IPLog.bat
if "%netch%"=="2" start IPGeolocatorDL.bat
if "%netch%"=="3" start pinger.bat
if "%netch%"=="4" start ipv6.bat
if "%netch%"=="5" start ipv6.bat /revert
if "%netch%"=="6" start ednsc.bat
if "%netch%"=="7" start SMBBruteforcer.bat
if "%netch%"=="8" start wifipasses.bat
if "%netch%"=="9" start stcli.bat
if "%netch%"=="10" start hfb.bat
if "%netch%"=="11" start nsl.bat
if "%netch%"=="12" start trt.bat
if "%netch%"=="13" start netres.bat
goto Network

REM :Performance
REM if "%resizing%"=="true" mode con cols=80 lines=25
REM cls
REM call logo.bat
REM echo.
REM echo Performance
REM echo ==========
REM echo Choose a tool:
REM call :gbo
REM echo.
REM set /p perfch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
REM if /i "%perfch%"=="B" cls & goto tools
REM goto Performance

:fixes
if "%resizing%"=="true" mode con cols=80 lines=28
title [SMT ^| %version%] Tools ^> Fixes
cls
call logo.bat
echo.
echo Fixes
echo =====
echo Choose a tool:
call :gbo
echo 1. "Some Settings Are Managed By Your Organization" Fixer
echo 2. Group Policy Editor Enabler
echo 3. Backup the Registry
echo 4. Import Registry Backups
echo 5. Driver Backupper
echo 6. U* XMRig Injection Miner Remover
echo 7. U* XMRig Injection Miner Remover [Startup Entry]
echo.
set /p fixch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%fixch%"=="B" cls & goto tools
if "%fixch%"=="1" start SSAMBYO.bat
if "%fixch%"=="2" start GPEE.bat
if "%fixch%"=="3" start BR.bat
if "%fixch%"=="4" start IB.bat
if "%fixch%"=="5" start db.bat
if "%fixch%"=="6" start UXM_R.bat
if "%fixch%"=="7" start cmd /c "UXM_R.bat /s"
goto fixes

:cracks
if "%resizing%"=="true" mode con cols=80 lines=27
title [SMT ^| %version%] Tools ^> Cracks
cls
call logo.bat
echo.
echo Cracks
echo ======
echo Choose a tool:
call :gbo
echo 1. Malwarebytes Premium Resetter
echo 2. Windows Activator
echo 3. FGRDown (FitGirl Repacks Downloader / Game Piracy Tool)
echo 4. .zip Password Cracker
echo 5. Windows Password Cracker (using WSL)
echo.
set /p crackch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%crackch%"=="B" cls & goto tools
if "%crackch%"=="1" start Malwarebytes-Premium-Reset.bat
if "%crackch%"=="2" start WA.bat
if "%crackch%"=="3" start fgrdown.bat
if "%crackch%"=="4" start zicrack.bat
if "%crackch%"=="5" start pc.bat
goto cracks
    
:sysadmin
if "%resizing%"=="true" mode con cols=80 lines=42
title [SMT ^| %version%] Tools ^> System Administration
cls
call logo.bat
echo.
echo System Administration
echo =====================
echo Choose a tool:
call :sgbo
echo 1. User Manager %findstring%
echo 2. CLI Task Manager %findstring%
echo 3. Bootable USB Creator (using Ventoy) %findstring%
echo 4. Any App (that exists on winget) Installer %findstring%
echo 5. App Installer Generator %findstring%
echo 6. Right Click Menu Changer %findstring%
echo 7. Scan Computer for Errors %findstring%
echo 8. Create A System Restore Point %findstring%
echo 9. View this system's info %findstring%
echo 10. Enable/Disable Hibernation %findstring%
echo 11. Windows 11 Tweaker
echo 12. Windows Performance Options
echo 13. Ultimate Performance Power Plan Enabler
echo 14. Chris Titus Tool
echo 15. Tron
echo 16. Update Every App
echo 17. System Diagnostics Report (perfmon)
echo 18. Battery Report (powercfg)
echo.
set /p sysch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%sysch%"=="B" cls & goto tools
if /i "%sysch%"=="C" set findstring=
if "%sysch%"=="/" set /p "findstring=Enter search term: "
if "%sysch%"=="/" set findstring=^| find /I "%findstring%"
if "%sysch%"=="1" start RAUP.bat
if "%sysch%"=="2" start taskmanager.bat
if "%sysch%"=="3" start busbc.bat
if "%sysch%"=="4" start aap.bat
if "%sysch%"=="5" start aig.bat
if "%sysch%"=="6" start rcmc.bat
if "%sysch%"=="7" start suc.bat
if "%sysch%"=="8" start autorespo.bat
if "%sysch%"=="9" start sysinfo.bat
if "%sysch%"=="10" start hibern.bat
if "%sysch%"=="11" start w11.bat
if "%sysch%"=="12" start %windir%\system32\systempropertiesperformance.exe
if "%sysch%"=="13" start UPPPE.bat
if "%sysch%"=="14" start apps\ctt.bat
if "%sysch%"=="15" start tron.bat
if "%sysch%"=="16" start updall.bat
if "%sysch%"=="17" start perfmon /report
if "%sysch%"=="18" start /MIN /WAIT powercfg /batteryreport & "%USERPROFILE%\battery-report.html"
goto sysadmin
        
:utils
if "%resizing%"=="true" mode con cols=80 lines=41
title [SMT ^| %version%] Tools ^> Utilities
cls
call logo.bat
echo.
echo Utilities
echo =========
echo Choose a tool:
call :sgbo
echo 1. Password Generator %findstring%
echo 2. URL Shortener %findstring%
echo 3. Folder Organizer %findstring%
echo 4. ASCII(/ANSI) Art Generator %findstring%
echo 5. ASCII(/ANSI) Art Gradient Generator %findstring%
echo 6. Credentials Storer %findstring%
echo 7. Google Extension Manifest V2 Extender %findstring%
echo 8. Batch File Creator %findstring%
echo 9. rockyou.txt Downloader %findstring%
echo 10. Directory File Line Counter %findstring%
echo 11. Minecraft Server Creator %findstring%
echo 12. MegaTemp (Mega Mass Account Manager) %findstring%
echo 13. MegaTemp [Rust Version] (Recommended) %findstring%
echo 14. Private Folder Manager %findstring%
echo 15. Clipboard Manager %findstring%
echo 16. File Integrity Checker %findstring%
echo 17. Screenshot Tool %findstring%
echo.
set /p utilch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%utilch%"=="B" cls & goto tools
if /i "%utilch%"=="C" set findstring=
if "%utilch%"=="/" set /p "findstring=Enter search term: "
if "%utilch%"=="/" set findstring=^| find /I "%findstring%"
if "%utilch%"=="1" start PasswordGenerator.bat
if "%utilch%"=="2" start URLShortener.bat
if "%utilch%"=="3" start fo.bat
if "%utilch%"=="4" start ascii.bat
if "%utilch%"=="5" start gradients.bat
if "%utilch%"=="6" start creds.bat
if "%utilch%"=="7" start emv2ae.bat
if "%utilch%"=="8" start bfc.bat
if "%utilch%"=="9" start rockyou.bat 
if "%utilch%"=="10" start dflc.bat
if "%utilch%"=="11" start mcs.bat
if "%utilch%"=="12" start megatemp.bat
if "%utilch%"=="13" start megatemprust.bat
if "%utilch%"=="14" start PrivateFolderManager.bat
if "%utilch%"=="15" start cm.bat
if "%utilch%"=="16" start fic.bat
if "%utilch%"=="17" start ss.bat
goto utils
        		
:fun
if "%resizing%"=="true" mode con cols=80 lines=25
title [SMT ^| %version%] Tools ^> Fun
cls
call logo.bat
echo.
echo Fun
echo ===
echo Choose a tool:
call :gbo
echo 1. Text To Speech
echo 2. Command-Line Game
echo 3. School Utilities
echo.
set /p funch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%funch%"=="B" cls & goto tools
if "%funch%"=="1" start speak.bat
if "%funch%"=="2" start CommandLineGame.bat
if "%funch%"=="3" start sut.bat
goto fun

:settings
if "%resizing%"=="true" mode con cols=80 lines=30
FOR /F "tokens=* delims=" %%x in ('call ini.bat /i devsettings /s Visuals config\settings.ini') do set "devset=%%x"
set "usetc=0"
title [SMT ^| %version%] Settings
cls
call logo.bat
if %WINDOWSVER% GEQ 10 (
	echo %CYAN%┌──────────┐%RESET%
	echo %CYAN%│%RESET% Settings %CYAN%│%RESET%
	echo %CYAN%└──────────┘%RESET%
) else (
	echo Settings
	echo ========
)
REM if %WINDOWSVER% GEQ 10 echo %CYAN%┌───┬──────────────────────────┐%RESET%
REM if %WINDOWSVER% GEQ 10 echo %CYAN%│%RESET% B %CYAN%│%RESET% Go Back                  %CYAN%│%RESET%
REM if %WINDOWSVER% GEQ 10 echo %CYAN%│%RESET% D %CYAN%│%RESET% Toggle Developer Mode    %CYAN%│%RESET%
REM if %WINDOWSVER% GEQ 10 echo %CYAN%└───┴──────────────────────────┘%RESET%
echo B. Go Back
echo R. Repair Settings File
echo 1. Terminal color                 [%GOLD%%color%%RESET%]
if /i "%coloring%"=="true"     echo 2. Terminal Text Coloring         [%BRIGHT_GREEN2%%coloring%%RESET%]
if /i "%coloring%"=="false"    echo 2. Terminal Text Coloring         [%BRIGHT_RED%%coloring%%RESET%]
if /i "%resizing%"=="true"     echo 3. Terminal Window Resizing       [%BRIGHT_GREEN2%%resizing%%RESET%]
if /i "%resizing%"=="false"    echo 3. Terminal Window Resizing       [%BRIGHT_RED%%resizing%%RESET%]
if /i "%disclaimers%"=="true"  echo 4. Disclaimers                    [%BRIGHT_GREEN2%%disclaimers%%RESET%]
if /i "%disclaimers%"=="false" echo 4. Disclaimers                    [%BRIGHT_RED%%disclaimers%%RESET%]
if /i "%feedback%"=="true"     echo 5. Feedback Prompts               [%BRIGHT_GREEN2%%feedback%%RESET%]
if /i "%feedback%"=="false"    echo 5. Feedback Prompts               [%BRIGHT_RED%%feedback%%RESET%]
if /i "%devset%"=="true"       echo 6. Settings Developer Mode        [%BRIGHT_GREEN2%%devset%%RESET%]
if /i "%devset%"=="false"      echo 6. Settings Developer Mode        [%BRIGHT_RED%%devset%%RESET%]
if "%devset%"=="true" if /i "%portable%"=="true"     echo 7. IsPortable                     [%BRIGHT_GREEN2%%portable%%RESET%]
if "%devset%"=="true" if /i "%portable%"=="false"    echo 7. IsPortable                     [%BRIGHT_RED%%portable%%RESET%]
if "%devset%"=="true" if /i "%inpath%"=="true"       echo 8. smtInPath                      [%BRIGHT_GREEN2%%inpath%%RESET%]
if "%devset%"=="true" if /i "%inpath%"=="false"      echo 8. smtInPath                      [%BRIGHT_RED%%inpath%%RESET%]
if "%devset%"=="true" if /i "%sent%"=="true"         echo 9. usagePingSent                  [%BRIGHT_GREEN2%%sent%%RESET%]
if "%devset%"=="true" if /i "%sent%"=="false"        echo 9. usagePingSent                  [%BRIGHT_RED%%sent%%RESET%]
if "%devset%"=="true" if /i "%verboseboot%"=="true"  echo 10. verboseBoot                   [%BRIGHT_GREEN2%%verboseboot%%RESET%]
if "%devset%"=="true" if /i "%verboseboot%"=="false" echo 10. verboseBoot                   [%BRIGHT_RED%%verboseboot%%RESET%]
echo.
set /p setch=%BRIGHT_GREEN%%username%@smt%RESET%:%BRIGHT_BLUE%~%BRIGHT_WHITE%$ 
if /i "%setch%"=="B" goto start
if /i "%setch%"=="R" (
	call :repair
)
if /i "%setch%"=="1" set /p "cl=New value: "
if /i "%setch%"=="1" call setting flip hex Visuals color %cl%
if /i "%setch%"=="1" if "%coloring%"=="true" if /i "%cl%"=="0f" set "usetc=1"
if /i "%setch%"=="1" if "%coloring%"=="true" if /i "%cl%"=="07" set "usetc=1"
if /i "%setch%"=="1" if "%usetc%"=="1" (call config\tc.bat) else (call config\tcoff.bat)
if /i "%setch%"=="1" color %color%
if /i "%setch%"=="2" call setting flip coloring Visuals coloring %coloring%
if /i "%setch%"=="2" if "%coloring%"=="true" (call config\tc.bat) else (call config\tcoff.bat)
if /i "%setch%"=="3" call setting flip resizing Visuals resizing %resizing%
if /i "%setch%"=="3" if "%resizing%"=="false" mode con cols=120 lines=30
if /i "%setch%"=="4" call setting flip disclaimers Visuals disclaimers %disclaimers%
if /i "%setch%"=="5" call setting flip feedback Visuals feedback %feedback%
if /i "%setch%"=="6" call setting flip devsettings Visuals devset %devset%
if "%devset%"=="true" if /i "%setch%"=="7" call setting flip isportable System portable %portable%
if "%devset%"=="true" if /i "%setch%"=="8" call setting flip smtinpath System inpath %inpath%
if "%devset%"=="true" if /i "%setch%"=="9" call setting flip usagepingsent System sent %sent%
if "%devset%"=="true" if /i "%setch%"=="10" call setting flip verboseboot System verboseboot %verboseboot%
goto settings

:repair
start /MIN /WAIT "" powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; irm https://raw.githubusercontent.com/SchooiCodes/smt/main/Files/config/settings.ini -OutFile 'config\settings.ini'" 
call setting get isportable System portable
call setting get smtinpath System inpath
call setting get usagepingsent System sent
if NOT "%portable%"=="na" (call setting set isportable System portable %portable%) else (call setting set isportable System portable false)
if NOT "%inpath%"=="na" (call setting set smtinpath System inpath %inpath%) else (call setting set smtinpath System inpath false)
if NOT "%portable%"=="na" (call setting set usagepingsent System sent %sent%) else (call setting set usagepingsent System sent false)
start restart.bat 
exit
                                 
:info
if not "%calced%"=="1" call :calctools
if "%resizing%"=="true" mode con cols=120 lines=%infomode%
title [SMT ^| %version%] Info
cls
if %WINDOWSVER% GEQ 10 (start /MIN notif.bat) 
call logo.bat
echo.
REM echo Development started %GOLD%May 2024%RESET%
if "%win_activated%"=="true" echo OS version: %GOLD%%PRODUCTNAME%%RESET% (%BRIGHT_GREEN2%ACTIVATED%RESET%)
if "%win_activated%"=="false" echo OS version: %GOLD%%PRODUCTNAME%%RESET% (%BRIGHT_RED%NOT ACTIVATED%RESET%)
if /i "%accounttype%"=="Domain Account" echo OS username ^& hostname: %GOLD%%username%%RESET% @ %GOLD%%computername%%RESET% (%BRIGHT_CYAN%DOMAIN ACCOUNT%RESET%)
if /i "%accounttype%"=="Local Account" echo OS username ^& hostname: %GOLD%%username%%RESET% @ %GOLD%%computername%%RESET% (%BRIGHT_GREEN2%LOCAL ACCOUNT%RESET%)
if /i "%accounttype%"=="Microsoft Account" echo OS username ^& hostname: %GOLD%%username%%RESET% @ %GOLD%%computername%%RESET% (%BRIGHT_RED%MICROSOFT ACCOUNT%RESET%)
if "%admin_needed%"=="true" echo Schooi's Multitool install location: %GOLD%%~dp0%RESET% (%BRIGHT_CYAN%ADMIN OWNED FOLDER%RESET%)
if "%admin_needed%"=="false" echo Schooi's Multitool install location: %GOLD%%~dp0%RESET% (%BRIGHT_CYAN%USER OWNED FOLDER%RESET%)
echo Schooi's Multitool version: %GOLD%%vnum%%RESET%
if "%internet%"=="c" echo Current update ID: %GOLD%%current_upd%%RESET%
if "%internet%"=="c" if /i "%current_upd%"=="%latest_upd%" echo Latest update ID: %GOLD%%latest_upd%%RESET% (%BRIGHT_GREEN2%UP TO DATE%RESET%)
if "%internet%"=="c" if /i NOT "%current_upd%"=="%latest_upd%" echo Latest update ID: %GOLD%%latest_upd%%RESET% (%BRIGHT_RED%UPDATE NEEDED%RESET%)
echo Current toolcount: %GOLD%%toolCount%%RESET%
if /i NOT "%pings%"=="" echo Total usage pings sent: %BRIGHT_GREEN2%%pings%%RESET%
if NOT "%1"=="" echo Current command line flags: %GOLD%%1%RESET%
echo License: %GOLD%MIT%RESET%
REM echo It is currently %BRIGHT_RED%%date%%RESET%. Still open source! :D
REM echo Don't make changes and say this script is your own!
REM echo Also credit me if you use this for any social media!
REM echo I had a lot of fun making this! (Yes, all %GOLD%%toolCount%%RESET% batch tools)
REM echo Check out the %CYAN%credits%RESET% or type "%CYAN%sc%RESET%" for secret commands on the main menu! :)
REM echo Fun Fact: Almost all the tools are made by me! 
echo.
echo Update logs for the current update ID:
if /i not "%updtitle%"=="" echo %BRIGHT_GREEN2%Title%RESET%: %updtitle%
if /i not "%upddesc%"=="" echo %BRIGHT_GREEN2%Description%RESET%: %upddesc%
echo.%RESET%
echo Check out the %BRIGHT_CYAN%credits%RESET%, and type "%BRIGHT_CYAN%sc%RESET%" on the main menu for %BRIGHT_CYAN%secret commands%RESET%! :)
if "%inpath%"=="true" echo %GOLD%Did you know?%RESET% You can start %BRIGHT_CYAN%Schooi's Multitool%RESET% simply by running "%BRIGHT_CYAN%smt%RESET%" in %BRIGHT_CYAN%Command Prompt%RESET%!
echo.
echo https://github.com/%GRADIENT_GITHUB%/smt
echo https://instagram.com/%GRADIENT_INSTAGRAM%
echo https://tiktok.com/@%GRADIENT_TIKTOK%
echo https://youtube.com/@%GRADIENT_YOUTUBE%
echo https://discord.com/users/749226175687295028 (%GRADIENT_DISCORD%)
echo (c) %GRADIENT_SCHOOI% 2026
pause >nul
goto start

:calctools
set calced=1
chcp 437 >nul
for /f "tokens=* delims=" %%a in ('powershell -Command "(Get-Content ..\updatelogs.txt | Measure-Object -Line).Lines"') do set "updatelines=%%a"
for /f "tokens=* delims=" %%a in ('powershell -NoProfile -Command "$sid=(whoami /user | Select-String 'S-1-\d+(-\d+)+' -AllMatches).Matches.Value; if($sid -match '^S-1-12-1-'){'Microsoft Account'}elseif((Get-CimInstance Win32_UserAccount | Where-Object {$_.Name -eq $env:USERNAME}).LocalAccount){'Local Account'}else{'Domain Account'}"') do set "accounttype=%%a"
set /a infomode=34+%updatelines%
chcp 65001 >nul
setlocal enabledelayedexpansion
dir /s *.bat | findstr "File(s)">"%TEMP%\temp.txt"
set lastLine=
set toolCount=
for /f "tokens=* delims=" %%a in ('type "%TEMP%\temp.txt"') do set lastLine=%%a
for /f "tokens=1 delims= " %%b in ("!lastLine!") do set toolCount=%%b
del "%TEMP%\temp.txt"
set /a toolcount=%toolCount%-1
echo %toolcount%>>"%TEMP%\toolnum.txt"
endlocal
FOR /F "tokens=* delims=" %%x in ('type "%TEMP%\toolnum.txt"') DO set "toolcount=%%x"
del "%TEMP%\toolnum.txt"
for /f "tokens=1,2 delims=\" %%g in ('type ..\updatelogs.txt') do set "updtitle=%%g" & set "upddesc=%%h"
goto info

:install
echo.
cd /d %~dp0Files
echo [~] Creating temporary directory..
if not exist "%TEMP%\smt" md "%TEMP%\smt"
echo [~] Applying settings..
copy /y NUL "%TEMP%\SMT\SkipMSGBox" >nul
echo [~] Adding exclusion..
start /WAIT /MIN "" add_exclusion.bat
echo [~] Fetching installer..
powershell -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'; irm https://github.com/SchooiCodes/smt/raw/main/Schooi`'s%%20Multitool%%20Setup.exe -OutFile %TEMP%\SMT\SMTSetup.exe"
echo [~] Running installer..
"%TEMP%\SMT\SMTSetup.exe" /S
echo [~] Cleaning up..
rd /s /q "%TEMP%\SMT" >nul
echo [+] Done.
goto :EOF

:history
if "%resizing%"=="true" mode con cols=80 lines=45
title [SMT ^| %version%] Command History
cls
call logo.bat
echo.
echo Command history
echo ============
doskey /history
pause >nul
goto start

:pirated
if "%resizing%"=="true" mode con cols=80 lines=15
if "%CD:~0,3%"=="C:\" if exist "C:\Program Files\Schooi's Multitool\needed_file.schm" goto rpoint
if exist "%CD:~0,2%\needed_file.schm" goto rpoint
if exist "setup.bat" goto setup
title [SMT ^| %version%] Pirated!
call logo.bat
echo.
echo Don't pirate my scripts!
pause >nul
exit

:color
if "%resizing%"=="true" mode con cols=100 lines=19
cls
call logo.bat
color %color%
echo.
echo Current Color: %color%
echo Would you like to change to the %WHITE%old%RESET% color, the %BRIGHT_WHITE%new%RESET% color or go back? (O/N/GB)
echo You can also choose a custom color (check color /? in cmd), just leave the choice blank.
set /p cl=^> 
REM break>config\color.ini
if /i "%cl%"=="O" (
	color 07
	call ini.bat /i hex /s Visuals /v 07 config\settings.ini >nul 2>&1
	call ini.bat /i coloring /s Visuals /v true config\settings.ini >nul 2>&1
	call config\tc.bat
	REM if exist config\ae.ini (
		REM set "RESET=[0m"
		REM )
	set color=07
	goto start
	)
if /i "%cl%"=="N" (
	color 0f
	call ini.bat /i hex /s Visuals /v 0f config\settings.ini >nul 2>&1
	call ini.bat /i coloring /s Visuals /v true config\settings.ini >nul 2>&1
	call config\tc.bat
	REM if exist config\ae.ini (
		REM set "RESET=[97m"
		REM )
	set color=0f
	goto start
	)
if /i "%cl%"=="GB" goto start
set /p cc=Custom Color: 
call ini.bat /i hex /s Visuals /v %cc% config\settings.ini >nul 2>&1
color %cc%
call ini.bat /i coloring /s Visuals /v false config\settings.ini >nul 2>&1
call config\tcoff.bat
timeout 3 >nul
goto start

:secrets
if "%resizing%"=="true" mode con cols=80 lines=42
title [SMT ^| %version%] Secrets
cls
call logo.bat
echo.
echo Secret Commands:
echo %Bright_CYAN%%username%On%RESET% - turns on debug mode
echo %Bright_CYAN%%username%Off%RESET% - turns off debug mode
echo %Bright_CYAN%sc%RESET% - goes here
echo %Bright_CYAN%99%RESET% - command history
echo %Bright_CYAN%32%RESET% - adds Schooi's Multitool to system32 (PATH)
echo %Bright_CYAN%pf%RESET% - adds Schooi's Multitool to Program Files
echo %Bright_CYAN%cl%RESET% - changes the output color
echo %Bright_CYAN%tcon%RESET% - enables terminal text coloring
echo %Bright_CYAN%tcoff%RESET% - disables terminal text coloring
echo %Bright_CYAN%mdon%RESET% - enables automatic window resizing
echo %Bright_CYAN%mdoff%RESET% - disables automatic window resizing
echo %Bright_CYAN%discon%RESET% - enables disclaimer visibility
echo %Bright_CYAN%discoff%RESET% - disables disclaimer visibility
echo %Bright_CYAN%feedbackon%RESET% - enables feedback prompting
echo %Bright_CYAN%feedbackoff%RESET% - disables feedback prompting
echo %Bright_CYAN%verbbooton%RESET% - enables verbose boot init
echo %Bright_CYAN%verbbootoff%RESET% - disables verbose boot init
echo %Bright_CYAN%shutdown%RESET% - shuts down your device
echo %Bright_CYAN%restart%RESET% - restarts your device
echo %Bright_CYAN%bios%RESET% - restarts to the bios
echo %Bright_CYAN%git%RESET% - opens the github page for this tool
echo %Bright_CYAN%web%RESET% - opens the website for this tool
REM echo %Bright_CYAN%credits%RESET% - shows credits for tools I did not make
echo %Bright_CYAN%rs%RESET% - restarts Schooi's Multitool
echo %Bright_CYAN%edit%RESET% - opens SchooiMultitool.bat in Notepad
echo %Bright_CYAN%forceupd%RESET% - forces a software update and restarts
echo %Bright_CYAN%forcefeedback%RESET% - forces a feedback prompt
echo %Bright_CYAN%port%RESET% - creates a Schooi's Multitool portable zip
pause >nul
goto start

:credits
if "%resizing%"=="true" mode con cols=120 lines=30
title [SMT ^| %version%] Credits
cls
call logo.bat
echo.
echo Credits:
echo %CYAN%Command Line Game%RESET% - %GREEN%CHM Tech%RESET%
echo %CYAN%SMB Bruteforcer%RESET% - %GREEN%ebola man%RESET%
echo %CYAN%Network Speedtest%RESET% - %GREEN%the test itself is by Ookla%RESET%
echo %CYAN%Chris Titus Tool%RESET% - %GREEN%Chris Titus%RESET%
echo %CYAN%Malwarebytes Premium Resetter%RESET% - %GREEN%Scut1ny%RESET%
echo %CYAN%Windows Activator%RESET% - %GREEN%massgravel%RESET%
echo %CYAN%Group Policy Editor Enabler%RESET% - %GREEN%majorgeeks.com%RESET%
echo %CYAN%Mystery (in Tools)%RESET% - %GREEN%the animation itself is by ascii.live%RESET%
echo %CYAN%INI File Reader (used for settings)%RESET% - %GREEN%rojo on StackOverflow %YELLOW%(%BRIGHT_WHITE%https://bit.ly/3WAxCXz%YELLOW%)%RESET%
echo %CYAN%Any App (that exists on winget) Installer%RESET% - %GREEN%@curlyhair. on Discord %YELLOW%(%BRIGHT_WHITE%https://discordapp.com/users/1063158162036883476%YELLOW%)%RESET%
echo.
echo AI Generated:
echo %CYAN%Folder Organizer%RESET%
echo %CYAN%Clipboard Manager%RESET%
echo %CYAN%Screenshot Tool%RESET%
echo %CYAN%File Integrity Checker%RESET%
pause >nul
goto start

:egbo
if %WINDOWSVER% GEQ 10 echo %CYAN%┌───┬─────────┐%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%│%RESET% B %CYAN%│%RESET% Go Back %CYAN%│%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%│%RESET% E %CYAN%│%RESET% Exit    %CYAN%│%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%└───┴─────────┘%RESET%
if NOT %WINDOWSVER% GEQ 10 echo B. Go Back
if NOT %WINDOWSVER% GEQ 10 echo E. Exit
goto :EOF

:esgbo
if %WINDOWSVER% GEQ 10 echo %CYAN%┌───┬─────────┐%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%│%RESET% / %CYAN%│%RESET% Search  %CYAN%│%RESET%
if %WINDOWSVER% GEQ 10 if NOT "%findstring%"=="" echo %CYAN%│%RESET% C %CYAN%│%RESET% Clear   %CYAN%│%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%│%RESET% B %CYAN%│%RESET% Go Back %CYAN%│%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%│%RESET% E %CYAN%│%RESET% Exit    %CYAN%│%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%└───┴─────────┘%RESET%
if NOT %WINDOWSVER% GEQ 10 echo /. Search
if NOT %WINDOWSVER% GEQ 10 echo B. Go Back
if NOT %WINDOWSVER% GEQ 10 echo E. Exit
goto :EOF

:sgbo
if %WINDOWSVER% GEQ 10 echo %CYAN%┌───┬─────────┐%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%│%RESET% / %CYAN%│%RESET% Search  %CYAN%│%RESET%
if %WINDOWSVER% GEQ 10 if NOT "%findstring%"=="" echo %CYAN%│%RESET% C %CYAN%│%RESET% Clear   %CYAN%│%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%│%RESET% B %CYAN%│%RESET% Go Back %CYAN%│%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%└───┴─────────┘%RESET%
if NOT %WINDOWSVER% GEQ 10 echo B. Go Back
goto :EOF

:gbo
if %WINDOWSVER% GEQ 10 echo %CYAN%┌───┬─────────┐%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%│%RESET% B %CYAN%│%RESET% Go Back %CYAN%│%RESET%
if %WINDOWSVER% GEQ 10 echo %CYAN%└───┴─────────┘%RESET%
if NOT %WINDOWSVER% GEQ 10 echo B. Go Back
goto :EOF

REM :elevate
REM goto :EOF

:end
if %WINDOWSVER% GEQ 10 (start /MIN notif.bat) 
exit

:help
echo.
echo  Schooi's Multitool is a multitool created to compile many utilities that can be used by advanced Windows users.
echo.
echo  Arguments:
echo.
echo  -d, /d, --debug, /debug           Enters debug mode
echo.
echo  -h, /h, --help, /help             Prints this manual
echo.
echo  -rp, /rp, --restore-point,        Creates a system restore point
echo  /restore-point  
echo.
echo  -s, /s, --sync, /sync             Syncs SMT files with the upstream repo to make sure they all exist
echo.
echo  -p, /p, --portable, /portable     Creates an SMT portable zip
echo.
echo  -f, /f, --feedback, /feedback     Opens the feedback form
echo.
echo  -i, /i, --install, /install       Installs SMT
echo.
echo  -w, /w, --website, /website       Opens the SMT website
echo.
echo  -32, /32, --system32,             Adds SMT to the path (old, superseeded by automatic path addition on first boot)
echo  /system32
echo.
echo  -pf, /pf, --program-files,        Adds SMT to program files and creates a shortcut on the desktop (old, use /i instead)
echo  /program-files
echo.
echo  -na, /na, --noadmin, /noadmin     Runs SMT without admin if it is installed in an admin folder (e.g. Program Files)
echo.
echo  Disclaimers:
echo.
echo  - There are secret commands you can access by typing "sc" in the main menu.
echo  - If any app installers or tools don't work, please contact me on github: https://github.com/SchooiCodes/smt/issues
echo. 