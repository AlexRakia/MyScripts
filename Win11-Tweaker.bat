@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Windows 11 - One-File Tweak Menu
color 0B

:: =====================================================================
::  SELF-CONTAINED Windows 11 tweak menu. No other files are needed.
::  Selections are queued and applied together only when you choose E.
::  System-level items ask for admin only at apply time, once.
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
set "KEYS=123456789abcdefghijkvwxyz"
set "QLIST="
set "QSYS="
set "QCOUNT=0"
set "ERRMSG="

if /i "%~1"=="--elevated" goto ELEVATED
if not "%~1"=="" goto DIRECT

call :INIT_LABELS
call :SHOW_STATES

:MENU
cls
echo =====================================================================
echo              WINDOWS 11 - ONE-FILE TWEAK MENU
echo =====================================================================
echo   [x] = applied     [ ] = not applied     (preview includes pending)
echo   Pick as many as you like; nothing changes until you choose x.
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
echo    a. %SC% Explorer view basics (extensions, hidden files, This PC)
echo    b. %SL% Align Start and taskbar icons left
echo    c. %SI% Show all system tray icons
echo    d. %SW% Hide the taskbar Widgets button
echo    e. %SK% Remove / reinstall the Web Experience Pack (News, Weather)
echo.
echo   --- SYSTEM-WIDE (admin is asked once, at apply time) ---
echo    f. %SS% Turn off web suggestions in search
echo    g. %SN% Add "New Terminal Window Here" to folders and drives
echo    h. %SM% Add "Copy to..." and "Move to..." context menu entries
echo    i. %SD% Disable Widgets for the whole PC by policy
echo.
echo   --- OTHER ---
echo    j. Clipboard history limit (currently: %CLIP_STATE%)
echo    k. God Mode folder (instructions)
echo.
echo   --- BULK ---
echo    v. Queue all seven clutter fixes
echo    w. Queue undo everything - back to Windows defaults
echo    x. Apply queued changes now (%QCOUNT% pending)
echo    y. Clear queued changes
echo    z. Exit
echo.
if %QCOUNT% GTR 0 call :SHOW_MENU_PENDING
if defined ERRMSG echo   %ERRMSG%
set "ERRMSG="
choice /c 123456789abcdefghijkvwxyz /n /m "Your choice: "
set "PICK=%errorlevel%"
if %PICK%==0 goto QUIT
if %PICK%==255 goto QUIT
set /a IDX=PICK-1
call set "ACT=%%KEYS:~%IDX%,1%%"
if /i "%ACT%"=="z" goto QUIT_PENDING
if /i "%ACT%"=="x" goto MENU_APPLY
if /i "%ACT%"=="y" goto MENU_CLEAR
call :QUEUE_ACTION %ACT%
goto MENU

:MENU_APPLY
if %QCOUNT%==0 (
    echo Nothing is pending.
    pause
    goto MENU
)
call :APPLY_NOW
goto MENU

:MENU_CLEAR
set "QLIST="
set "QSYS="
set "QCOUNT=0"
call :SHOW_STATES
echo Pending changes cleared.
pause
goto MENU

:QUIT_PENDING
if %QCOUNT%==0 goto QUIT
echo.
echo You have %QCOUNT% pending change(s) that have not been applied.
choice /c YN /n /m "Apply them now? [Y/N]: "
if errorlevel 255 goto QUIT
if errorlevel 2 goto QUIT
call :APPLY_NOW

:QUIT
endlocal
exit /b 0

:: Direct-action mode: Win11-Tweaker.bat <ACT>
:DIRECT
call :SHOW_STATES
call :QUEUE_ACTION %~1
if %QCOUNT% GTR 0 call :APPLY_NOW
pause
exit /b 0

:: Elevated child process: Win11-Tweaker.bat --elevated <CMD> [CMD ...]
:ELEVATED
call :SHOW_STATES
shift
:ELEVATED_LOOP
if "%~1"=="" goto ELEVATED_END
call :DO_CMD %~1
shift
goto ELEVATED_LOOP
:ELEVATED_END
if defined ERRMSG echo   %ERRMSG%
echo.
pause
exit /b 0

:: =====================================================================
::  QUEUING
:: =====================================================================

:QUEUE_ACTION
goto QA_%1

:QA_1
call :TOGGLE APPLY_1 RESTORE_1 S1 0
exit /b 0
:QA_2
call :TOGGLE APPLY_2 RESTORE_2 S2 0
exit /b 0
:QA_3
call :TOGGLE APPLY_3 RESTORE_3 S3 0
exit /b 0
:QA_4
call :TOGGLE APPLY_4 RESTORE_4 S4 0
exit /b 0
:QA_5
call :TOGGLE APPLY_5 RESTORE_5 S5 0
exit /b 0
:QA_6
call :TOGGLE APPLY_6 RESTORE_6 S6 0
exit /b 0
:QA_7
call :TOGGLE APPLY_7 RESTORE_7 S7 0
exit /b 0
:QA_8
call :TOGGLE APPLY_8 RESTORE_8 S8 0
exit /b 0
:QA_9
call :TOGGLE APPLY_9 RESTORE_9 S9 0
exit /b 0
:QA_a
call :TOGGLE APPLY_C RESTORE_C SC 0
exit /b 0
:QA_b
call :TOGGLE APPLY_L RESTORE_L SL 0
exit /b 0
:QA_c
call :TOGGLE APPLY_I RESTORE_I SI 0
exit /b 0
:QA_d
call :TOGGLE APPLY_W RESTORE_W SW 0
exit /b 0
:QA_e
call :TOGGLE APPLY_K RESTORE_K SK 0
exit /b 0
:QA_f
call :TOGGLE APPLY_S RESTORE_S SS 1
exit /b 0
:QA_g
call :TOGGLE APPLY_N RESTORE_N SN 1
exit /b 0
:QA_h
call :TOGGLE APPLY_M RESTORE_M SM 1
exit /b 0
:QA_i
call :TOGGLE APPLY_D RESTORE_D SD 1
exit /b 0
:QA_j
call :QUEUE_CLIP
exit /b 0
:QA_k
call :SHOW_GODMODE
exit /b 0
:QA_v
for /l %%N in (1,1,7) do call :QUEUE_CMD APPLY_%%N S%%N "[x]" 0
exit /b 0
:QA_w
echo.
call :CONFIRM
if errorlevel 1 exit /b 1
for /l %%N in (1,1,7) do call :QUEUE_CMD RESTORE_%%N S%%N "[ ]" 0
call :QUEUE_CMD RESTORE_8 S8 "[ ]" 0
call :QUEUE_CMD RESTORE_9 S9 "[ ]" 0
call :QUEUE_CMD RESTORE_C SC "[ ]" 0
call :QUEUE_CMD RESTORE_L SL "[ ]" 0
call :QUEUE_CMD RESTORE_I SI "[ ]" 0
call :QUEUE_CMD RESTORE_W SW "[ ]" 0
call :QUEUE_CMD CLIP_UNDO - "[ ]" 0
set "CLIP_STATE=default (25) (pending)"
call :QUEUE_CMD RESTORE_S SS "[ ]" 1
call :QUEUE_CMD RESTORE_N SN "[ ]" 1
call :QUEUE_CMD RESTORE_M SM "[ ]" 1
call :QUEUE_CMD RESTORE_D SD "[ ]" 1
exit /b 0

:: %1 apply cmd, %2 restore cmd, %3 state var, %4 system flag (0/1)
:TOGGLE
call set "CUR=%%%3%%"
if /i "%CUR%"=="[x]" (
    call :QUEUE_CMD %2 %3 "[ ]" %4
) else (
    call :QUEUE_CMD %1 %3 "[x]" %4
)
exit /b 0

:: %1 command token, %2 state var (or -), %3 "[x]" or "[ ]", %4 system flag
:QUEUE_CMD
set "CMD=%~1"
if not "%~2"=="-" call set "%~2=%~3"
if "%~4"=="1" goto QUEUE_CMD_SYS
set "QLIST=%QLIST% %CMD%"
set /a QCOUNT+=1
exit /b 0
:QUEUE_CMD_SYS
set "QSYS=%QSYS% %CMD%"
set /a QCOUNT+=1
exit /b 0

:QUEUE_CLIP
echo.
echo   1-512. Set a limit, or U to remove the setting (Windows default: 25).
set "NUM="
set /p "NUM=Limit (or U to undo): "
if not defined NUM exit /b 1
if /i "%NUM%"=="U" (
    call :QUEUE_CMD CLIP_UNDO - "[ ]" 0
    set "CLIP_STATE=default (25) (pending)"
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
call :QUEUE_CMD CLIP_%NUM% - "[x]" 0
set "CLIP_STATE=%NUM% items (pending)"
exit /b 0

:: =====================================================================
::  APPLY EVERYTHING AT ONCE
:: =====================================================================

:APPLY_NOW
if %QCOUNT%==0 exit /b 0
set "ERRMSG="
set "APPLIED="
echo.
echo Applying %QCOUNT% queued change(s)...
if defined QLIST (
    for %%C in (%QLIST%) do call :DO_CMD %%C
    set "APPLIED=1"
)
if defined QSYS (
    call :ELEVATE_LIST "%QSYS%"
    if not errorlevel 1 set "APPLIED=1"
)
set "QLIST="
set "QSYS="
set "QCOUNT=0"
call :SHOW_STATES
if defined ERRMSG echo   %ERRMSG%
if defined APPLIED call :ASK_RESTART
exit /b 0

:ELEVATE_LIST
set "CMDS=%~1"
fltmc >nul 2>&1
if not errorlevel 1 (
    for %%C in (%CMDS%) do call :DO_CMD %%C
    exit /b 0
)
set "SELF=%~f0"
set "ARG=--elevated %CMDS%"
powershell -NoProfile -Command "try { $p = Start-Process -FilePath $env:SELF -ArgumentList $env:ARG -Verb RunAs -Wait -PassThru; exit $p.ExitCode } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 set "ERRMSG=Administrator rights were declined or the elevated action failed."
exit /b 1

:DO_CMD
set "CMD=%~1"
if /i "%CMD:~0,5%"=="CLIP_" goto DO_CLIP
goto %CMD%

:DO_CLIP
if /i "%CMD%"=="CLIP_UNDO" goto DO_CLIP_UNDO
set "NUM=%CMD:~5%"
call :SET "%CLIP%" EnableClipboardHistory 1 || exit /b 0
call :SET "%CLIP%" MaximumHistorySize %NUM%
exit /b 0
:DO_CLIP_UNDO
call :RESTORE_P
exit /b 0

:: =====================================================================
::  APPLY / RESTORE OPERATIONS
:: =====================================================================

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

:APPLY_8
reg add "%CLSID_CLASSIC%\InprocServer32" /f /ve >nul 2>&1
if errorlevel 1 (
    set "ERRMSG=Windows refused a registry change. Nothing else was done."
    exit /b 1
)
set "CHANGED=1"
exit /b 0
:RESTORE_8
call :DEL_KEY "%CLSID_CLASSIC%"
exit /b 0

:APPLY_9
call :SET "%ADV%" AlwaysShowMenus 1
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

:APPLY_L
call :SET "%ADV%" TaskbarAl 0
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

:APPLY_W
call :SET "%ADV%" TaskbarDa 0
if errorlevel 1 (
    echo Windows blocked this setting. Change it in Settings ^> Personalization ^> Taskbar ^> Widgets.
    pause
)
exit /b 0
:RESTORE_W
call :DEL "%ADV%" TaskbarDa
exit /b 0

:APPLY_K
echo.
echo This removes the Web Experience Pack (Weather, News, Stocks) for %USERNAME%.
call :CONFIRM
if errorlevel 1 exit /b 1
powershell -NoProfile -Command "try { $p = Get-AppxPackage -Name $env:PKG; if ($p) { $p | Remove-AppxPackage -ErrorAction Stop; Write-Host 'Package removed.' } else { Write-Host 'Package is not installed.' } } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 set "ERRMSG=Removing the Web Experience Pack failed."
set "CHANGED=1"
exit /b 0
:RESTORE_K
echo.
where winget >nul 2>&1
if errorlevel 1 goto RESTORE_K_STORE
echo Installing with winget...
winget install --id %STORE_ID% --source msstore
if errorlevel 1 goto RESTORE_K_STORE
set "CHANGED=1"
exit /b 0
:RESTORE_K_STORE
start "" "ms-windows-store://pdp/?productid=%STORE_ID%"
echo Opened the Microsoft Store listing. Install it there.
exit /b 0

:SHOW_GODMODE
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
::  PENDING QUEUE DISPLAY AND LABELS
:: =====================================================================

:SHOW_MENU_PENDING
echo   --- PENDING: %QCOUNT% change(s), not applied yet ---
call :SHOW_QUEUE
echo.
exit /b 0

:SHOW_QUEUE
set /a QN=0
if not defined QLIST goto SHOW_Q_SYS
for %%C in (%QLIST%) do call :PRINT_Q %%C
:SHOW_Q_SYS
if not defined QSYS exit /b 0
for %%C in (%QSYS%) do call :PRINT_Q %%C
exit /b 0

:PRINT_Q
set /a QN+=1
call :LABEL %1
echo    %QN%. %QLABEL%
exit /b 0

:LABEL
set "CMD=%~1"
if /i "%CMD%"=="CLIP_UNDO" (
    set "QLABEL=Restore clipboard history default (25)"
    exit /b 0
)
if /i "%CMD:~0,5%"=="CLIP_" (
    set "NUM=%CMD:~5%"
    set "QLABEL=Set clipboard history limit to %NUM% items"
    exit /b 0
)
call set "QLABEL=%%L_%CMD%%%"
if not defined QLABEL set "QLABEL=%CMD%"
exit /b 0

:INIT_LABELS
set "L_APPLY_1=Shrink taskbar search box to an icon"
set "L_RESTORE_1=Restore full taskbar search box"
set "L_APPLY_2=Hide the Task View button"
set "L_RESTORE_2=Show the Task View button"
set "L_APPLY_3=Stop Start menu recommendations"
set "L_RESTORE_3=Restore Start menu recommendations"
set "L_APPLY_4=Stop Windows tips, suggestions and welcome screens"
set "L_RESTORE_4=Restore Windows tips, suggestions and welcome screens"
set "L_APPLY_5=Stop silent installs of suggested apps"
set "L_RESTORE_5=Allow silent installs of suggested apps"
set "L_APPLY_6=Stop 'Finish setting up your device' screens"
set "L_RESTORE_6=Restore 'Finish setting up your device' screens"
set "L_APPLY_7=Add 'End task' to taskbar right-click menu"
set "L_RESTORE_7=Remove 'End task' from taskbar right-click menu"
set "L_APPLY_8=Switch to classic right-click menu"
set "L_RESTORE_8=Restore Windows 11 right-click menu"
set "L_APPLY_9=Always show Explorer's upper menu bar"
set "L_RESTORE_9=Stop always showing Explorer's upper menu bar"
set "L_APPLY_C=Explorer view basics (extensions, hidden files, This PC)"
set "L_RESTORE_C=Restore Explorer view defaults"
set "L_APPLY_L=Align Start and taskbar icons left"
set "L_RESTORE_L=Center Start and taskbar icons"
set "L_APPLY_I=Show all system tray icons"
set "L_RESTORE_I=Restore system tray icon defaults"
set "L_APPLY_W=Hide the taskbar Widgets button"
set "L_RESTORE_W=Show the taskbar Widgets button"
set "L_APPLY_K=Remove Web Experience Pack (News, Weather)"
set "L_RESTORE_K=Reinstall Web Experience Pack (News, Weather)"
set "L_APPLY_S=Turn off web suggestions in search (admin)"
set "L_RESTORE_S=Turn on web suggestions in search (admin)"
set "L_APPLY_N=Add 'New Terminal Window Here' (admin)"
set "L_RESTORE_N=Remove 'New Terminal Window Here' (admin)"
set "L_APPLY_M=Add 'Copy to...' and 'Move to...' (admin)"
set "L_RESTORE_M=Remove 'Copy to...' and 'Move to...' (admin)"
set "L_APPLY_D=Disable Widgets by policy (admin)"
set "L_RESTORE_D=Restore Widgets policy (admin)"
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
