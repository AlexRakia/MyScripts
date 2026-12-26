@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Widgets Policy - SYSTEM level
color 0E

:: SYSTEM LEVEL: needs Administrator rights, affects all users of this PC.
:: Per-user actions are in "Widgets - User.bat".

set "POLICY_KEY=HKLM\SOFTWARE\Policies\Microsoft\Dsh"
set "POLICY_VAL=AllowNewsAndInterests"

:: Check administrator rights, ask for elevation if missing
fltmc >nul 2>&1
if not errorlevel 1 goto MENU
set "SELF=%~f0"
echo Requesting Administrator rights...
powershell -NoProfile -Command "Start-Process -FilePath $env:SELF -Verb RunAs" >nul 2>&1
if not errorlevel 1 exit /b 0
echo.
echo  This utility needs Administrator rights.
echo  Right-click the BAT file and select "Run as administrator".
echo.
pause
exit /b 1

:MENU
set "POLICY_STATE=Not set - Widgets allowed"
reg query "%POLICY_KEY%" /v %POLICY_VAL% 2>nul | find "0x0" >nul
if not errorlevel 1 set "POLICY_STATE=Widgets DISABLED"
cls
echo ============================================================
echo       WIDGETS POLICY - SYSTEM LEVEL (all users)
echo ============================================================
echo.
echo  Widgets policy: %POLICY_STATE%
echo.
echo   [1] Disable Widgets for this PC
echo   [2] Restore Widgets - remove the disable policy
echo   [3] Exit
echo.
choice /c 123 /n /m "Enter your choice (1-3): "
:: 255 = choice could not read input, 0 = Ctrl+C
if errorlevel 255 goto END
if errorlevel 3 goto END
if errorlevel 2 goto RESTORE
if errorlevel 1 goto DISABLE
goto END

:DISABLE
echo.
reg add "%POLICY_KEY%" /v %POLICY_VAL% /t REG_DWORD /d 0 /f >nul
if errorlevel 1 goto ERROR
goto REFRESH

:RESTORE
echo.
reg query "%POLICY_KEY%" /v %POLICY_VAL% >nul 2>&1
if errorlevel 1 goto NOTHING
reg delete "%POLICY_KEY%" /v %POLICY_VAL% /f >nul
if errorlevel 1 goto ERROR
goto REFRESH

:NOTHING
echo No disable policy is set. Nothing to restore.
goto DONE

:REFRESH
echo Action completed. Explorer must restart to apply the change.
echo.
echo ======================================
echo   File Explorer Restart Options
echo ======================================
echo.
echo   1. Restart Explorer now
echo   2. Restart Explorer now (FORCE)
echo   3. Don't restart anything
echo.
choice /c 123 /n /m "Select an option (1, 2, or 3): "
echo.
if errorlevel 255 goto NORESTART
if errorlevel 3 goto NORESTART
if errorlevel 2 goto FORCE
if errorlevel 1 goto NORMAL
goto NORESTART

:NORMAL
echo Restarting Explorer (polite)...
taskkill /im explorer.exe >nul 2>&1
goto START_SHELL

:FORCE
echo Restarting Explorer (FORCE)...
taskkill /f /im explorer.exe >nul 2>&1

:START_SHELL
timeout /t 2 /nobreak >nul 2>&1
:: Windows may restart the shell by itself; start it only if it did not
tasklist /fi "imagename eq explorer.exe" 2>nul | find /i "explorer.exe" >nul
if errorlevel 1 start "" explorer.exe
echo If the change does not show, use FORCE or restart Windows.
goto DONE

:NORESTART
echo Explorer will restart on next reboot.
goto DONE

:ERROR
echo.
echo The operation failed. See the message above.

:DONE
echo.
pause
goto MENU

:END
endlocal
exit /b 0
