@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Windows 11 Clutter Cleanup - USER level
color 0B

:: USER LEVEL: changes the current user only. No administrator rights needed.
set "CV=HKCU\Software\Microsoft\Windows\CurrentVersion"
set "SEARCH=%CV%\Search"
set "ADV=%CV%\Explorer\Advanced"
set "ENDTASK=%ADV%\TaskbarDeveloperSettings"
set "CDM=%CV%\ContentDeliveryManager"
set "SCOOBE=%CV%\UserProfileEngagement"
set "CHANGED="
set "MSG="

:MENU
for /l %%N in (1,1,7) do call :STATE %%N
cls
echo ==============================================================
echo                 WINDOWS 11 - CLUTTER CLEANUP - USER LEVEL
echo ==============================================================
echo.
echo  [x] = applied     [ ] = not applied
echo.
echo   1. %S1% Shrink the taskbar search box to an icon
echo   2. %S2% Hide the Task View button  - Win+Tab still works
echo   3. %S3% Stop Start menu recommendations for tips and apps
echo   4. %S4% Stop Windows tips, suggestions and welcome screens
echo   5. %S5% Stop silent installs of suggested apps
echo   6. %S6% Stop "Finish setting up your device" screens
echo   7. %S7% Add "End task" to the taskbar right-click menu
echo.
echo   1-7. Switch one item on or off
echo     A. APPLY all seven
echo     U. UNDO all seven - back to Windows defaults
echo     X. Exit
echo.
if defined MSG echo  %MSG%
set "MSG="
choice /c 1234567AUX /n /m "Your choice: "
set "PICK=%errorlevel%"
:: 255 = no input, 0 = Ctrl+C
if %PICK%==255 goto END
if %PICK%==0 goto END
if %PICK%==10 goto END
if %PICK%==9 goto RESTORE_ALL
if %PICK%==8 goto APPLY_ALL

:: Single item: switch to the opposite of its current state
call set "NOW=%%S%PICK%%%"
if "%NOW%"=="[x]" (call :RESTORE %PICK%) else (call :APPLY %PICK%)
goto MENU

:APPLY_ALL
for /l %%N in (1,1,7) do call :APPLY %%N
goto MENU

:RESTORE_ALL
echo.
choice /c YN /n /m "Undo all seven items, back to Windows defaults? [Y/N]: "
if errorlevel 2 goto MENU
for /l %%N in (1,1,7) do call :RESTORE %%N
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

:: ---------------------------- The tweaks -----------------------------
:: To change what an item does, edit its three lines: state, apply, restore.

:STATE
set "ITEM_STATE=%1"
set "S%1=[x]"
goto STATE_%1
:STATE_1
call :IS "%SEARCH%" SearchboxTaskbarMode 0x1
exit /b
:STATE_2
call :IS "%ADV%" ShowTaskViewButton 0x0
exit /b
:STATE_3
call :IS "%ADV%" Start_IrisRecommendations 0x0
exit /b
:STATE_4
call :IS "%CDM%" SubscribedContent-338389Enabled 0x0
call :IS "%CDM%" SubscribedContent-310093Enabled 0x0
call :IS "%CDM%" SystemPaneSuggestionsEnabled 0x0
exit /b
:STATE_5
call :IS "%CDM%" SilentInstalledAppsEnabled 0x0
exit /b
:STATE_6
call :IS "%SCOOBE%" ScoobeSystemSettingEnabled 0x0
exit /b
:STATE_7
call :IS "%ENDTASK%" TaskbarEndTask 0x1
exit /b

:APPLY
set "ITEM=%1"
goto APPLY_%1
:APPLY_1
call :SET "%SEARCH%" SearchboxTaskbarMode 1
exit /b
:APPLY_2
call :SET "%ADV%" ShowTaskViewButton 0
exit /b
:APPLY_3
call :SET "%ADV%" Start_IrisRecommendations 0
exit /b
:APPLY_4
call :SET "%CDM%" SubscribedContent-338389Enabled 0
call :SET "%CDM%" SubscribedContent-310093Enabled 0
call :SET "%CDM%" SystemPaneSuggestionsEnabled 0
exit /b
:APPLY_5
call :SET "%CDM%" SilentInstalledAppsEnabled 0
exit /b
:APPLY_6
call :SET "%SCOOBE%" ScoobeSystemSettingEnabled 0
exit /b
:APPLY_7
call :SET "%ENDTASK%" TaskbarEndTask 1
exit /b

:RESTORE
set "ITEM=%1"
goto RESTORE_%1
:RESTORE_1
call :SET "%SEARCH%" SearchboxTaskbarMode 2
exit /b
:RESTORE_2
call :SET "%ADV%" ShowTaskViewButton 1
exit /b
:RESTORE_3
call :DEL "%ADV%" Start_IrisRecommendations
exit /b
:RESTORE_4
call :SET "%CDM%" SubscribedContent-338389Enabled 1
call :DEL "%CDM%" SubscribedContent-310093Enabled
call :SET "%CDM%" SystemPaneSuggestionsEnabled 1
exit /b
:RESTORE_5
call :SET "%CDM%" SilentInstalledAppsEnabled 1
exit /b
:RESTORE_6
call :DEL "%SCOOBE%" ScoobeSystemSettingEnabled
exit /b
:RESTORE_7
call :DEL "%ENDTASK%" TaskbarEndTask
exit /b

:: ------------------------------ Helpers ------------------------------

:: IS key value expected  - clears the [x] mark if the value differs
:IS
set "VAL="
for /f "tokens=1,3" %%A in ('reg query "%~1" /v %2 2^>nul') do if /i "%%A"=="%2" set "VAL=%%B"
if /i not "%VAL%"=="%3" set "S%ITEM_STATE%=[ ]"
exit /b

:SET
reg add "%~1" /v %2 /t REG_DWORD /d %3 /f >nul 2>&1
if errorlevel 1 goto BLOCKED
set "CHANGED=1"
exit /b

:DEL
reg query "%~1" /v %2 >nul 2>&1
if errorlevel 1 exit /b
reg delete "%~1" /v %2 /f >nul 2>&1
if errorlevel 1 goto BLOCKED
set "CHANGED=1"
exit /b

:BLOCKED
set "MSG=Windows refused to change item %ITEM%. It was left as it was."
exit /b
