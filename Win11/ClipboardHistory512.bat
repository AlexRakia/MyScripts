@echo off
setlocal

rem Raise Windows clipboard history limit (current user, no admin needed).
rem Usage: ClipboardHistory512.bat          -> sets 512
rem        ClipboardHistory512.bat 200      -> sets 200
rem        ClipboardHistory512.bat undo     -> removes the value (back to default 25)

set "KEY=HKCU\Software\Microsoft\Clipboard"
set "SIZE=%~1"
if "%SIZE%"=="" set "SIZE=512"

if /i "%SIZE%"=="undo" (
    reg delete "%KEY%" /v MaximumHistorySize /f >nul 2>&1
    echo MaximumHistorySize removed. Default limit restored.
    goto :restart
)

rem Validate: 1..512
set /a N=%SIZE% 2>nul
if %N% LSS 1 goto :bad
if %N% GTR 512 goto :bad

reg add "%KEY%" /v EnableClipboardHistory /t REG_DWORD /d 1 /f >nul || goto :fail
reg add "%KEY%" /v MaximumHistorySize /t REG_DWORD /d %N% /f >nul || goto :fail
echo Clipboard history limit set to %N% items.

:restart
choice /c YN /m "Restart now for the change to take effect"
if errorlevel 2 (
    echo Restart later to apply.
    goto :end
)
shutdown /r /t 5
goto :end

:bad
echo Invalid value "%SIZE%". Use a number from 1 to 512, or "undo".
goto :end

:fail
echo Failed to write registry value.

:end
pause