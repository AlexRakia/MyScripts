@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Windows 11 Widgets and Web Experience Manager
color 0B

set "POLICY_KEY=HKLM\SOFTWARE\Policies\Microsoft\Dsh"
set "POLICY_VAL=AllowNewsAndInterests"
set "TASKBAR_KEY=HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced"
set "PKG=MicrosoftWindows.Client.WebExperience"
set "STORE_ID=9MSSGKG348SP"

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
call :GET_STATUS
cls
echo ============================================================
echo       WINDOWS 11 - WIDGETS / WEATHER / NEWS MANAGER
echo ============================================================
echo.
echo  User:                %USERNAME%
echo  Widgets policy:      %POLICY_STATE%
echo  Web Experience Pack: %PKG_STATE%
echo.
echo  Weather, News, Stocks etc. are bundled and cannot be
echo  reliably removed one by one.
echo.
echo   [1] Disable Widgets completely (recommended)
echo       - Disables Widgets by policy and hides the taskbar button
echo       - Keeps Web Experience Pack installed
echo.
echo   [2] Disable Widgets AND uninstall Web Experience Pack
echo       - Removes the package for the user shown above
echo.
echo   [3] Uninstall Web Experience Pack only
echo       - Does NOT set the Widgets policy
echo.
echo   [4] Restore Widgets
echo       - Removes the disable policy and shows the taskbar button
echo       - Does NOT reinstall the package if it was removed
echo.
echo   [5] Reinstall Web Experience Pack
echo       - Uses winget, or opens the Microsoft Store listing
echo.
echo   [6] Exit
echo.
choice /c 123456 /n /m "Enter your choice (1-6): "
:: 255 = choice could not read input, 0 = Ctrl+C
if errorlevel 255 goto END
if errorlevel 6 goto END
if errorlevel 5 goto REINSTALL
if errorlevel 4 goto RESTORE
if errorlevel 3 goto REMOVE_ONLY
if errorlevel 2 goto DISABLE_REMOVE
if errorlevel 1 goto DISABLE_KEEP
goto END

:DISABLE_KEEP
echo.
call :DISABLE_WIDGETS
if errorlevel 1 goto ERROR
goto REFRESH

:DISABLE_REMOVE
echo.
echo This will disable Widgets and uninstall the Web Experience Pack
echo for user %USERNAME%.
choice /c YN /n /m "Continue? [Y/N]: "
if errorlevel 2 goto MENU
call :DISABLE_WIDGETS
if errorlevel 1 goto ERROR
call :REMOVE_PACKAGE
if errorlevel 1 goto ERROR
goto REFRESH

:REMOVE_ONLY
echo.
echo This removes the Web Experience Pack for user %USERNAME%.
echo It does not disable the Widgets policy or hide the taskbar button.
choice /c YN /n /m "Continue? [Y/N]: "
if errorlevel 2 goto MENU
call :REMOVE_PACKAGE
if errorlevel 1 goto ERROR
goto REFRESH

:RESTORE
echo.
echo Removing the Widgets disable policy...
reg query "%POLICY_KEY%" /v %POLICY_VAL% >nul 2>&1
if errorlevel 1 goto RESTORE_BUTTON
reg delete "%POLICY_KEY%" /v %POLICY_VAL% /f >nul
if errorlevel 1 goto ERROR
:RESTORE_BUTTON
call :SET_TASKBAR_BUTTON 1
echo If the Web Experience Pack was uninstalled, use option 5 to reinstall it.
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
echo Restarting Windows Explorer...
taskkill /f /im explorer.exe >nul 2>&1
timeout /t 2 /nobreak >nul 2>&1
:: Windows normally restarts the shell by itself; start it only if it did not
tasklist /fi "imagename eq explorer.exe" 2>nul | find /i "explorer.exe" >nul
if errorlevel 1 start "" explorer.exe
echo.
echo Action completed. A Windows restart may be needed.
goto DONE

:ERROR
echo.
echo The operation failed. See the message above.
goto DONE

:DONE
echo.
pause
goto MENU

:END
endlocal
exit /b 0

:: ---------------------------- Subroutines ----------------------------

:GET_STATUS
set "POLICY_STATE=Not set - Widgets allowed"
reg query "%POLICY_KEY%" /v %POLICY_VAL% 2>nul | find "0x0" >nul
if not errorlevel 1 set "POLICY_STATE=Widgets DISABLED"
set "PKG_STATE=Not installed"
powershell -NoProfile -Command "if (Get-AppxPackage -Name $env:PKG) { exit 0 } else { exit 1 }" >nul 2>&1
if not errorlevel 1 set "PKG_STATE=Installed"
exit /b 0

:DISABLE_WIDGETS
echo Disabling Widgets by policy...
reg add "%POLICY_KEY%" /v %POLICY_VAL% /t REG_DWORD /d 0 /f >nul
if errorlevel 1 exit /b 1
call :SET_TASKBAR_BUTTON 0
exit /b 0

:: Best effort: Windows often protects TaskbarDa (UCPD driver) and returns
:: "Access is denied" even to administrators. The policy is what counts.
:SET_TASKBAR_BUTTON
reg add "%TASKBAR_KEY%" /v TaskbarDa /t REG_DWORD /d %1 /f >nul 2>&1
if not errorlevel 1 exit /b 0
echo Note: Windows blocked changing the taskbar button setting.
echo If needed, change it in Settings ^> Personalization ^> Taskbar ^> Widgets.
exit /b 0

:REMOVE_PACKAGE
echo Removing Web Experience Pack...
powershell -NoProfile -Command "try { $p = Get-AppxPackage -Name $env:PKG; if ($p) { $p | Remove-AppxPackage -ErrorAction Stop; Write-Host 'Package removed.' } else { Write-Host 'Package is not installed.' } } catch { Write-Host $_.Exception.Message; exit 1 }"
exit /b %errorlevel%
