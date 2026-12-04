@Echo off

reg.exe query "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" >nul 2>&1
if errorlevel 1 (
    echo The modern context menu is already active.
    pause
    exit /b 0
)
reg.exe delete "HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" /f
if errorlevel 1 goto FAILED

title Explorer Restart Options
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
if errorlevel 3 goto NORESTART
if errorlevel 2 goto FORCE
if errorlevel 1 goto NORMAL

:NORMAL
echo Restarting Explorer (polite)...
taskkill /im explorer.exe >nul 2>&1
start explorer.exe
goto END

:FORCE
echo Restarting Explorer (FORCE)...
taskkill /f /im explorer.exe >nul 2>&1
start explorer.exe
goto END

:NORESTART
echo Explorer will restart on next reboot.
goto END

:END
echo.
echo Done.
pause
exit /b 0

:FAILED
echo.
echo Failed to change the registry. Nothing else was done.
pause
exit /b 1
