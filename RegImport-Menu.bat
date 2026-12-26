@echo off
setlocal EnableExtensions DisableDelayedExpansion
title RegImport

:: Lists every .reg file under this folder and imports the one you pick.
:: Run it normally, NOT as administrator: files named "- Admin" or "- System"
:: are elevated one at a time, everything else runs without elevation.

set "ROOT=%~dp0"
set "CHANGED="
set "ELEVATED="
fltmc >nul 2>&1
if not errorlevel 1 set "ELEVATED=1"

:MENU
cls
echo ==============================================================
echo                          REG IMPORT
echo ==============================================================
if defined ELEVATED echo.
if defined ELEVATED echo  WARNING: running as administrator. If this is not your own
if defined ELEVATED echo  account, user settings go to the administrator's account.
set "COUNT=0"
set "LASTDIR="
for /f "delims=" %%F in ('dir /b /s /a-d "%ROOT%*.reg" 2^>nul ^| sort') do call :ADD "%%F"
echo.
if %COUNT%==0 echo  No .reg files found.
set "NUM="
set /p "NUM=Number to import, or X to exit: "
:: No input at all, for example end of a redirected file
if not defined NUM goto END
if /i "%NUM%"=="X" goto END
set NUM| findstr /r /c:"^NUM=[1-9][0-9]*$" >nul || goto MENU
if %NUM% GTR %COUNT% goto MENU

call set "SEL=%%FILE_%NUM%%%"
for %%F in ("%SEL%") do set "NAME=%%~nxF"
set "NEEDADMIN="
if /i "%NAME:~-11%"=="- Admin.reg" set "NEEDADMIN=1"
if /i "%NAME:~-12%"=="- System.reg" set "NEEDADMIN=1"

echo.
echo --------------------------------------------------------------
type "%SEL%"
echo --------------------------------------------------------------
echo File: "%NAME%"
if defined NEEDADMIN echo This one needs administrator rights.
choice /c YN /n /m "Import it? [Y/N]: "
if errorlevel 2 goto MENU
if errorlevel 255 goto END

echo.
if defined NEEDADMIN if not defined ELEVATED goto ADMIN_IMPORT
reg import "%SEL%"
if errorlevel 1 goto FAILED
goto IMPORTED

:ADMIN_IMPORT
powershell -NoProfile -Command "try { $a = 'import ' + [char]34 + $env:SEL + [char]34; $p = Start-Process reg.exe -ArgumentList $a -Verb RunAs -Wait -PassThru; exit $p.ExitCode } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 goto FAILED

:IMPORTED
set "CHANGED=1"
echo Imported.
echo.
pause
goto MENU

:FAILED
echo The import failed or was cancelled.
echo.
pause
goto MENU

:END
if not defined CHANGED goto QUIT
echo.
echo Some changes show only after Explorer restarts or you sign out.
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
if errorlevel 255 goto QUIT
if errorlevel 3 goto QUIT
if errorlevel 2 goto FORCE
if errorlevel 1 goto NORMAL
goto QUIT

:NORMAL
echo Restarting Explorer (polite)...
taskkill /im explorer.exe >nul 2>&1
goto START_SHELL

:FORCE
echo Restarting Explorer (FORCE)...
taskkill /f /im explorer.exe >nul 2>&1

:START_SHELL
timeout /t 2 /nobreak >nul 2>&1
tasklist /fi "imagename eq explorer.exe" 2>nul | find /i "explorer.exe" >nul
if errorlevel 1 start "" explorer.exe

:QUIT
endlocal
exit /b 0

:: Adds one file to the numbered list, with a heading for each folder
:ADD
set /a COUNT+=1
set "FILE_%COUNT%=%~1"
set "DIR=%~dp1"
call set "DIR=%%DIR:%ROOT%=%%"
if "%DIR%"=="%LASTDIR%" goto ADD_NAME
set "LASTDIR=%DIR%"
echo.
echo  "%DIR%"
:ADD_NAME
echo    %COUNT%. "%~n1"
exit /b 0
