@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Windows 11 - One-File Tweak Menu
color 0B

:: =====================================================================
::  SELF-CONTAINED Windows 11 tweak menu. No other files are needed.
::  Run it as a normal user. System-level items ask for admin only when
::  you pick them, by re-launching this same file elevated with an action.
:: =====================================================================

set "CV=HKCU\Software\Microsoft\Windows\CurrentVersion"
set "SEARCH=%CV%\Search"
set "ADV=%CV%\Explorer\Advanced"
set "EXPL=%CV%\Explorer"
set "ENDTASK=%ADV%\TaskbarDeveloperSettings"
set "CDM=%CV%\ContentDeliveryManager"
set "SCOOBE=%CV%\UserProfileEngagement"
set "POLICY_EXPL=HKCU\Software\Policies\Microsoft\Windows\Explorer"
set "POLICY_DSH=HKLM\SOFTWARE\Policies\Microsoft\Dsh"
set "CLSID_CLASSIC=HKCU\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}"
set "NOTIFY=HKCU\Control Panel\NotifyIconSettings"
set "TRAYNOTIFY=HKCU\SOFTWARE\Classes\Local Settings\Software\Microsoft\Windows\CurrentVersion\TrayNotify"
set "CLIP=HKCU\Software\Microsoft\Clipboard"
set "HKLM_CMD=HKLM\SOFTWARE\Classes\Directory\shell\OpenCmdHere"
set "HKCR_COPY=HKCR\AllFilesystemObjects\shellex\ContextMenuHandlers\Copy to..."
set "HKCR_MOVE=HKCR\AllFilesystemObjects\shellex\ContextMenuHandlers\Move to..."
set "STORE_ID=9MSSGKG348SP"
set "PKG=MicrosoftWindows.Client.WebExperience"
set "KEYS=123456789CLWIKSNMDPGAUX"

:: Direct-action mode (used by elevation, or Win11-Tweaker.bat <ACT>)
if not "%~1"=="" (
    call :SHOW_STATES
    call :RUN_ACTION %~1
    call :ASK_RESTART
    pause
    exit /b 0
)

:MENU
call :SHOW_STATES
cls
echo =====================================================================
echo              WINDOWS 11 - ONE-FILE TWEAK MENU
echo =====================================================================
echo   [x] = applied     [ ] = not applied
echo.
echo   --- CLUTTER (your account only) ---
echo    1. %S1% Shrink taskbar search box to an icon
echo    2. %S2% Hide the Task View button
echo    3. %S3% Stop Start menu recommendations
echo    4. %S4% Stop Windows tips, suggestions and welcome screens
echo    5. %S5% Stop silent installs of suggested apps
echo    6. %S6% Stop "Finish setting up your device" screens
echo    7. %S7% Add "End task" to taskbar right-click menu
echo.
echo   --- EXPLORER AND TASKBAR (your account only) ---
echo    8. %S8% Classic right-click menu  (toggle back to modern)
echo    9. %S9% Always show Explorer's upper menu bar
echo    C. %SC% Explorer view basics (extensions, hidden files, This PC)
echo    L. %SL% Align Start and taskbar icons left
echo    I. %SI% Show all system tray icons
echo    W. %SW% Hide the taskbar Widgets button
echo    K. %SK% Remove / reinstall the Web Experience Pack (News, Weather)
echo    P. Clipboard history limit (currently: %CLIP_STATE%)
echo    G. God Mode folder (instructions)
echo.
echo   --- SYSTEM-WIDE (asks for admin only when selected) ---
echo    S. %SS% Turn off web suggestions in search
echo    N. %SN% Add "New Terminal Window Here" to folders and drives
echo    M. %SM% Add "Copy to..." and "Move to..." context menu entries
echo    D. %SD% Disable Widgets for the whole PC by policy
echo.
echo   --- BULK ---
echo    A. Apply all seven clutter fixes
echo    U. Undo everything - back to Windows defaults
echo    X. Exit
echo.
if defined ERRMSG echo   %ERRMSG%
set "ERRMSG="
choice /c 123456789CLWIKSNMDPGAUX /n /m "Your choice: "
set "PICK=%errorlevel%"
if %PICK%==0 goto QUIT
if %PICK%==255 goto QUIT
set /a IDX=PICK-1
call set "ACT=%%KEYS:~%IDX%,1%%"
if /i "%ACT%"=="X" goto QUIT
set "CHANGED="
call :RUN_ACTION %ACT%
if errorlevel 1 goto MENU
if defined CHANGED call :ASK_RESTART
goto MENU

:QUIT
endlocal
exit /b 0

:: =====================================================================
::  ACTIONS
:: =====================================================================
:RUN_ACTION
goto ACT_%1

:ACT_1
if "%S1%"=="[x]" (call :RESTORE_1) else (call :APPLY_1)
exit /b 0
:ACT_2
if "%S2%"=="[x]" (call :RESTORE_2) else (call :APPLY_2)
exit /b 0
:ACT_3
if "%S3%"=="[x]" (call :RESTORE_3) else (call :APPLY_3)
exit /b 0
:ACT_4
if "%S4%"=="[x]" (call :RESTORE_4) else (call :APPLY_4)
exit /b 0
:ACT_5
if "%S5%"=="[x]" (call :RESTORE_5) else (call :APPLY_5)
exit /b 0
:ACT_6
if "%S6%"=="[x]" (call :RESTORE_6) else (call :APPLY_6)
exit /b 0
:ACT_7
if "%S7%"=="[x]" (call :RESTORE_7) else (call :APPLY_7)
exit /b 0

:ACT_8
if "%S8%"=="[x]" goto ACT_8_OFF
reg add "%CLSID_CLASSIC%\InprocServer32" /f /ve >nul 2>&1
if errorlevel 1 (
    set "ERRMSG=Windows refused a registry change. Nothing else was done."
    exit /b 1
)
set "CHANGED=1"
exit /b 0
:ACT_8_OFF
call :DEL_KEY "%CLSID_CLASSIC%"
exit /b 0

:ACT_9
if "%S9%"=="[x]" (call :DEL "%ADV%" AlwaysShowMenus) else (call :SET "%ADV%" AlwaysShowMenus 1)
exit /b 0

:ACT_C
if "%SC%"=="[x]" (call :RESTORE_C) else (call :APPLY_C)
exit /b 0

:ACT_L
if "%SL%"=="[x]" (call :DEL "%ADV%" TaskbarAl) else (call :SET "%ADV%" TaskbarAl 0)
exit /b 0

:ACT_I
if "%SI%"=="[x]" (call :RESTORE_I) else (call :APPLY_I)
exit /b 0

:ACT_W
if "%SW%"=="[x]" (call :SET "%ADV%" TaskbarDa 1) else (call :SET "%ADV%" TaskbarDa 0)
if errorlevel 1 (
    echo Windows blocked this setting. Change it in Settings ^> Personalization ^> Taskbar ^> Widgets.
    pause
)
exit /b 0

:ACT_K
if "%SK%"=="[x]" goto ACT_K_REMOVE
goto ACT_K_REINSTALL
:ACT_K_REMOVE
echo.
echo This removes the Web Experience Pack (Weather, News, Stocks) for %USERNAME%.
call :CONFIRM
if errorlevel 1 exit /b 1
powershell -NoProfile -Command "try { $p = Get-AppxPackage -Name $env:PKG; if ($p) { $p | Remove-AppxPackage -ErrorAction Stop; Write-Host 'Package removed.' } else { Write-Host 'Package is not installed.' } } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 set "ERRMSG=Removing the Web Experience Pack failed."
set "CHANGED=1"
exit /b 0
:ACT_K_REINSTALL
echo.
where winget >nul 2>&1
if errorlevel 1 goto ACT_K_STORE
echo Installing with winget...
winget install --id %STORE_ID% --source msstore
if errorlevel 1 goto ACT_K_STORE
set "CHANGED=1"
exit /b 0
:ACT_K_STORE
start "" "ms-windows-store://pdp/?productid=%STORE_ID%"
echo Opened the Microsoft Store listing. Install it there.
exit /b 0

:ACT_P
echo.
echo   1-512. Set a limit, or U to remove the setting (Windows default: 25).
set "NUM="
set /p "NUM=Limit (or U to undo): "
if not defined NUM exit /b 1
if /i "%NUM%"=="U" (
    call :DEL "%CLIP%" MaximumHistorySize
    call :DEL "%CLIP%" EnableClipboardHistory
    exit /b 0
)
echo %NUM%| findstr /r /c:"^[1-9][0-9]*$" >nul || (
    echo Invalid value. Use a number from 1 to 512, or U.
    pause
    exit /b 1
)
if %NUM% GTR 512 (
    echo Invalid value. Use a number from 1 to 512, or U.
    pause
    exit /b 1
)
call :SET "%CLIP%" EnableClipboardHistory 1 || exit /b 1
call :SET "%CLIP%" MaximumHistorySize %NUM%
exit /b 0

:ACT_G
cls
echo =====================================================================
echo                      GOD MODE FOLDER
echo =====================================================================
echo.
echo Create a folder anywhere with this exact name:
echo.
echo     GodMode.{ED7BA470-8E54-465E-825C-99712043E01C}
echo.
echo The part before the dot is your choice, for example:
echo     AdvancedTools.{ED7BA470-8E54-465E-825C-99712043E01C}
echo.
echo Opening it shows all Control Panel settings in one list.
echo To remove it, delete the folder.
echo.
pause
exit /b 0

:ACT_A
for /l %%N in (1,1,7) do call :APPLY_%%N
exit /b 0

:ACT_U
echo.
call :CONFIRM
if errorlevel 1 exit /b 1
for /l %%N in (1,1,7) do call :RESTORE_%%N
call :RESTORE_8
call :RESTORE_9
call :RESTORE_C
call :RESTORE_L
call :RESTORE_I
call :RESTORE_W
call :RESTORE_P
echo Restoring system-wide items...
call :ELEVATE U_SYS
set "CHANGED="
exit /b 0

:ACT_U_SYS
call :RESTORE_N
call :RESTORE_M
call :RESTORE_D
exit /b 0

:ACT_S
call :ELEVATE S
if errorlevel 1 exit /b 1
if "%SS%"=="[x]" (call :RESTORE_S) else (call :APPLY_S)
exit /b 0

:ACT_N
call :ELEVATE N
if errorlevel 1 exit /b 1
if "%SN%"=="[x]" (call :RESTORE_N) else (call :APPLY_N)
exit /b 0

:ACT_M
call :ELEVATE M
if errorlevel 1 exit /b 1
if "%SM%"=="[x]" (call :RESTORE_M) else (call :APPLY_M)
exit /b 0

:ACT_D
call :ELEVATE D
if errorlevel 1 exit /b 1
if "%SD%"=="[x]" (call :RESTORE_D) else (call :APPLY_D)
exit /b 0

:: ----------------------- Apply / Restore ----------------------

:APPLY_1
call :SET "%SEARCH%" SearchboxTaskbarMode 1
exit /b 0
:RESTORE_1
call :SET "%SEARCH%" SearchboxTaskbarMode 2
exit /b 0

:APPLY_2
call :SET "%ADV%" ShowTaskViewButton 0
exit /b 0
:RESTORE_2
call :SET "%ADV%" ShowTaskViewButton 1
exit /b 0

:APPLY_3
call :SET "%ADV%" Start_IrisRecommendations 0
exit /b 0
:RESTORE_3
call :DEL "%ADV%" Start_IrisRecommendations
exit /b 0

:APPLY_4
call :SET "%CDM%" SubscribedContent-338389Enabled 0 || exit /b 0
call :SET "%CDM%" SubscribedContent-310093Enabled 0 || exit /b 0
call :SET "%CDM%" SystemPaneSuggestionsEnabled 0
exit /b 0
:RESTORE_4
call :SET "%CDM%" SubscribedContent-338389Enabled 1 || exit /b 0
call :DEL "%CDM%" SubscribedContent-310093Enabled
call :SET "%CDM%" SystemPaneSuggestionsEnabled 1
exit /b 0

:APPLY_5
call :SET "%CDM%" SilentInstalledAppsEnabled 0
exit /b 0
:RESTORE_5
call :SET "%CDM%" SilentInstalledAppsEnabled 1
exit /b 0

:APPLY_6
call :SET "%SCOOBE%" ScoobeSystemSettingEnabled 0
exit /b 0
:RESTORE_6
call :DEL "%SCOOBE%" ScoobeSystemSettingEnabled
exit /b 0

:APPLY_7
call :SET "%ENDTASK%" TaskbarEndTask 1
exit /b 0
:RESTORE_7
call :DEL "%ENDTASK%" TaskbarEndTask
exit /b 0

:RESTORE_8
call :DEL_KEY "%CLSID_CLASSIC%"
exit /b 0

:RESTORE_9
call :DEL "%ADV%" AlwaysShowMenus
exit /b 0

:APPLY_C
call :SET "%ADV%" HideFileExt 0 || exit /b 0
call :SET "%ADV%" Hidden 1 || exit /b 0
call :SET "%ADV%" ShowSuperHidden 1 || exit /b 0
call :SET "%ADV%" LaunchTo 1 || exit /b 0
call :SET "%ADV%" ShowSyncProviderNotifications 0 || exit /b 0
call :SET "%EXPL%" ShowRecent 0 || exit /b 0
call :SET "%EXPL%" ShowFrequent 0
exit /b 0
:RESTORE_C
call :SET "%ADV%" HideFileExt 1 || exit /b 0
call :SET "%ADV%" Hidden 2 || exit /b 0
call :SET "%ADV%" ShowSuperHidden 0 || exit /b 0
call :DEL "%ADV%" LaunchTo
call :DEL "%ADV%" ShowSyncProviderNotifications
call :DEL "%EXPL%" ShowRecent
call :DEL "%EXPL%" ShowFrequent
exit /b 0

:RESTORE_L
call :DEL "%ADV%" TaskbarAl
exit /b 0

:APPLY_I
for /f "delims=" %%K in ('reg query "%NOTIFY%" 2^>nul ^| findstr /r /c:"NotifyIconSettings\\[0-9A-Fa-f]"') do (
    reg add "%%K" /v IsPromoted /t REG_DWORD /d 1 /f >nul 2>&1
)
reg add "%TRAYNOTIFY%" /v SystemTrayChevronVisibility /t REG_DWORD /d 1 /f >nul 2>&1
set "CHANGED=1"
exit /b 0
:RESTORE_I
for /f "delims=" %%K in ('reg query "%NOTIFY%" 2^>nul ^| findstr /r /c:"NotifyIconSettings\\[0-9A-Fa-f]"') do (
    reg delete "%%K" /v IsPromoted /f >nul 2>&1
)
reg delete "%TRAYNOTIFY%" /v SystemTrayChevronVisibility /f >nul 2>&1
set "CHANGED=1"
exit /b 0

:RESTORE_W
call :DEL "%ADV%" TaskbarDa
exit /b 0

:RESTORE_P
call :DEL "%CLIP%" MaximumHistorySize
call :DEL "%CLIP%" EnableClipboardHistory
exit /b 0

:APPLY_S
call :SET "%POLICY_EXPL%" DisableSearchBoxSuggestions 1
exit /b 0
:RESTORE_S
call :DEL "%POLICY_EXPL%" DisableSearchBoxSuggestions
exit /b 0

:APPLY_N
reg add "HKLM\SOFTWARE\Classes\Directory\shell\OpenCmdHere" /ve /d "New Terminal Window Here" /f >nul 2>&1 || goto SYS_FAIL
reg add "HKLM\SOFTWARE\Classes\Directory\shell\OpenCmdHere\Command" /ve /d "cmd.exe /k cd /d \"%%L\"" /f >nul 2>&1 || goto SYS_FAIL
reg add "HKLM\SOFTWARE\Classes\Drive\shell\OpenCmdHere" /ve /d "New Terminal Window Here" /f >nul 2>&1 || goto SYS_FAIL
reg add "HKLM\SOFTWARE\Classes\Drive\shell\OpenCmdHere\Command" /ve /d "cmd.exe /k cd /d \"%%L\"" /f >nul 2>&1 || goto SYS_FAIL
set "CHANGED=1"
exit /b 0
:RESTORE_N
reg delete "HKLM\SOFTWARE\Classes\Directory\shell\OpenCmdHere" /f >nul 2>&1
reg delete "HKLM\SOFTWARE\Classes\Drive\shell\OpenCmdHere" /f >nul 2>&1
set "CHANGED=1"
exit /b 0

:APPLY_M
reg add "HKCR\AllFilesystemObjects\shellex\ContextMenuHandlers\Copy to..." /ve /d "{C2FBB630-2971-11D1-A18C-00C04FD75D13}" /f >nul 2>&1 || goto SYS_FAIL
reg add "HKCR\AllFilesystemObjects\shellex\ContextMenuHandlers\Move to..." /ve /d "{C2FBB631-2971-11D1-A18C-00C04FD75D13}" /f >nul 2>&1 || goto SYS_FAIL
set "CHANGED=1"
exit /b 0
:RESTORE_M
reg delete "HKCR\AllFilesystemObjects\shellex\ContextMenuHandlers\Copy to..." /f >nul 2>&1
reg delete "HKCR\AllFilesystemObjects\shellex\ContextMenuHandlers\Move to..." /f >nul 2>&1
set "CHANGED=1"
exit /b 0

:APPLY_D
call :SET "%POLICY_DSH%" AllowNewsAndInterests 0
exit /b 0
:RESTORE_D
call :DEL "%POLICY_DSH%" AllowNewsAndInterests
exit /b 0

:: =====================================================================
::  HELPERS
:: =====================================================================

:SET
reg add "%~1" /v %2 /t REG_DWORD /d %3 /f >nul 2>&1
if errorlevel 1 (
    set "ERRMSG=Windows refused a registry change. Nothing else was done."
    exit /b 1
)
set "CHANGED=1"
exit /b 0

:DEL
reg query "%~1" /v %2 >nul 2>&1
if errorlevel 1 exit /b 0
reg delete "%~1" /v %2 /f >nul 2>&1
if errorlevel 1 (
    set "ERRMSG=Windows refused a registry change. Nothing else was done."
    exit /b 1
)
set "CHANGED=1"
exit /b 0

:DEL_KEY
reg query "%~1" >nul 2>&1
if errorlevel 1 exit /b 0
reg delete "%~1" /f >nul 2>&1
if errorlevel 1 (
    set "ERRMSG=Windows refused a registry change. Nothing else was done."
    exit /b 1
)
set "CHANGED=1"
exit /b 0

:SYS_FAIL
set "ERRMSG=Windows refused a system-wide change. Run as administrator."
exit /b 1

:CONFIRM
choice /c YN /n /m "Continue? [Y/N]: "
if errorlevel 255 exit /b 1
if errorlevel 2 exit /b 1
if errorlevel 1 exit /b 0
exit /b 1

:ELEVATE
fltmc >nul 2>&1
if not errorlevel 1 exit /b 0
set "SELF=%~f0"
set "ARG=%~1"
powershell -NoProfile -Command "try { $p = Start-Process -FilePath $env:SELF -ArgumentList $env:ARG -Verb RunAs -Wait -PassThru; exit $p.ExitCode } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 set "ERRMSG=Administrator rights were declined or the elevated action failed."
exit /b 1

:ASK_RESTART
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
tasklist /fi "imagename eq explorer.exe" 2>nul | find /i "explorer.exe" >nul
if errorlevel 1 start "" explorer.exe
goto END_RESTART
:NORESTART
echo Explorer will restart on next reboot or sign-out.
:END_RESTART
exit /b 0

:: ---------------------- Status detection ----------------------

:SHOW_STATES
call :INIT_STATE S1
call :CHECK "%SEARCH%" SearchboxTaskbarMode 0x1 S1
call :INIT_STATE S2
call :CHECK "%ADV%" ShowTaskViewButton 0x0 S2
call :INIT_STATE S3
call :CHECK "%ADV%" Start_IrisRecommendations 0x0 S3
call :INIT_STATE S4
call :CHECK "%CDM%" SubscribedContent-338389Enabled 0x0 S4
call :CHECK "%CDM%" SubscribedContent-310093Enabled 0x0 S4
call :CHECK "%CDM%" SystemPaneSuggestionsEnabled 0x0 S4
call :INIT_STATE S5
call :CHECK "%CDM%" SilentInstalledAppsEnabled 0x0 S5
call :INIT_STATE S6
call :CHECK "%SCOOBE%" ScoobeSystemSettingEnabled 0x0 S6
call :INIT_STATE S7
call :CHECK "%ENDTASK%" TaskbarEndTask 0x1 S7

set "S8=[ ]"
reg query "%CLSID_CLASSIC%\InprocServer32" >nul 2>&1
if not errorlevel 1 set "S8=[x]"
call :INIT_STATE S9
call :CHECK "%ADV%" AlwaysShowMenus 0x1 S9

call :INIT_STATE SC
call :CHECK "%ADV%" HideFileExt 0x0 SC
call :CHECK "%ADV%" Hidden 0x1 SC
call :CHECK "%ADV%" ShowSuperHidden 0x1 SC
call :CHECK "%ADV%" LaunchTo 0x1 SC
call :CHECK "%ADV%" ShowSyncProviderNotifications 0x0 SC
call :CHECK "%EXPL%" ShowRecent 0x0 SC
call :CHECK "%EXPL%" ShowFrequent 0x0 SC
call :INIT_STATE SL
call :CHECK "%ADV%" TaskbarAl 0x0 SL

set "SI=[ ]"
reg query "%NOTIFY%" /s /v IsPromoted 2>nul | findstr /i /r /c:"IsPromoted.*0x1" >nul
if not errorlevel 1 (
    reg query "%NOTIFY%" /s /v IsPromoted 2>nul | findstr /i /r /c:"IsPromoted.*0x0" >nul
    if errorlevel 1 set "SI=[x]"
)

call :INIT_STATE SW
call :CHECK "%ADV%" TaskbarDa 0x0 SW
set "SK=[ ]"
powershell -NoProfile -Command "if (Get-AppxPackage -Name $env:PKG) { exit 0 } else { exit 1 }" >nul 2>&1
if not errorlevel 1 set "SK=[x]"

set "CLIP_STATE=default (25)"
set "CLIPVAL="
set "CLIP_DEC="
for /f "tokens=1,3" %%A in ('reg query "%CLIP%" /v MaximumHistorySize 2^>nul') do if /i "%%A"=="MaximumHistorySize" set "CLIPVAL=%%B"
if not defined CLIPVAL goto CLIP_DONE
set /a CLIP_DEC=%CLIPVAL% >nul 2>&1
if not defined CLIP_DEC goto CLIP_DONE
call set "CLIP_STATE=%%CLIP_DEC%% items"
:CLIP_DONE

call :INIT_STATE SS
call :CHECK "%POLICY_EXPL%" DisableSearchBoxSuggestions 0x1 SS
set "SN=[ ]"
reg query "%HKLM_CMD%" >nul 2>&1
if not errorlevel 1 set "SN=[x]"
set "SM=[ ]"
reg query "%HKCR_COPY%" >nul 2>&1
if not errorlevel 1 reg query "%HKCR_MOVE%" >nul 2>&1
if not errorlevel 1 set "SM=[x]"
call :INIT_STATE SD
call :CHECK "%POLICY_DSH%" AllowNewsAndInterests 0x0 SD
exit /b 0

:INIT_STATE
set "%1=[x]"
exit /b 0

:CHECK
set "CHKVAL="
for /f "tokens=1,3" %%A in ('reg query "%~1" /v %2 2^>nul') do if /i "%%A"=="%2" set "CHKVAL=%%B"
if /i not "%CHKVAL%"=="%3" set "%4=[ ]"
exit /b 0
