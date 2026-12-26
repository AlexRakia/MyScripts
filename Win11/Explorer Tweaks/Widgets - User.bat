@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Widgets - USER level
color 0B

:: USER LEVEL: no Administrator rights, affects only the current user.
:: The PC-wide disable policy is in "Widgets Policy - System.bat".

set "POLICY_KEY=HKLM\SOFTWARE\Policies\Microsoft\Dsh"
set "TASKBAR_KEY=HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
set "PKG=MicrosoftWindows.Client.WebExperience"
set "STORE_ID=9MSSGKG348SP"

:MENU
call :GET_STATUS
cls
echo ============================================================
echo       WIDGETS / WEATHER / NEWS - USER LEVEL
echo ============================================================
echo.
echo  User:                %USERNAME%
echo  Web Experience Pack: %PKG_STATE%
echo  Widgets policy:      %POLICY_STATE%
echo.
echo   [1] Hide the taskbar Widgets button
echo   [2] Show the taskbar Widgets button
echo   [3] Uninstall Web Experience Pack
echo       - Weather, News, Stocks etc. are bundled in it
echo   [4] Reinstall Web Experience Pack
echo       - Uses winget, or opens the Microsoft Store listing
echo   [5] Exit
echo.
choice /c 12345 /n /m "Enter your choice (1-5): "
:: 255 = choice could not read input, 0 = Ctrl+C
if errorlevel 255 goto END
if errorlevel 5 goto END
if errorlevel 4 goto REINSTALL
if errorlevel 3 goto REMOVE
if errorlevel 2 goto SHOW
if errorlevel 1 goto HIDE
goto END

:HIDE
set "BUTTON=0"
goto SET_BUTTON
:SHOW
set "BUTTON=1"

:: Windows often protects TaskbarDa (UCPD driver) and returns "Access is denied"
:SET_BUTTON
echo.
reg add "%TASKBAR_KEY%" /v TaskbarDa /t REG_DWORD /d %BUTTON% /f >nul 2>&1
if not errorlevel 1 goto REFRESH
echo Windows blocked changing the taskbar button setting.
echo Change it in Settings ^> Personalization ^> Taskbar ^> Widgets.
goto DONE

:REMOVE
echo.
echo This removes the Web Experience Pack for user %USERNAME%.
choice /c YN /n /m "Continue? [Y/N]: "
if errorlevel 2 goto MENU
echo Removing Web Experience Pack...
powershell -NoProfile -Command "try { $p = Get-AppxPackage -Name $env:PKG; if ($p) { $p | Remove-AppxPackage -ErrorAction Stop; Write-Host 'Package removed.' } else { Write-Host 'Package is not installed.' } } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 goto ERROR
goto REFRESH

:REINSTALL
echo.
where winget >nul 2>&1
if errorlevel 1 goto OPEN_STORE
echo Installing Windows Web Experience Pack with winget...
winget install --id %STORE_ID% --source msstore
if errorlevel 1 goto OPEN_STORE
goto DONE

:OPEN_STORE
echo.
echo Opening the Microsoft Store listing for Windows Web Experience Pack...
echo Install or update it there.
start "" "ms-windows-store://pdp/?productid=%STORE_ID%"
goto DONE

:REFRESH
echo.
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

:GET_STATUS
set "POLICY_STATE=Not set - Widgets allowed"
reg query "%POLICY_KEY%" /v AllowNewsAndInterests 2>nul | find "0x0" >nul
if not errorlevel 1 set "POLICY_STATE=Widgets DISABLED"
set "PKG_STATE=Not installed"
powershell -NoProfile -Command "if (Get-AppxPackage -Name $env:PKG) { exit 0 } else { exit 1 }" >nul 2>&1
if not errorlevel 1 set "PKG_STATE=Installed"
exit /b 0
