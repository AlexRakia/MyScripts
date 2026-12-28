@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "VER=2.0 (2026-12-28)"
title Windows 11 - One-File Tweak Menu %VER%
color 0B

:: =====================================================================
::  SELF-CONTAINED Windows 11 tweak menu. No other files are needed.
::  Selections are queued and applied together only when you choose x.
::  Pick a pending item again to cancel it.
::  System-level items ask for admin only at apply time, once.
::  Old values are saved before changes, and "undo" only reverts items
::  that this script applied.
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
set "VFX=%CV%\Explorer\VisualEffects"
set "DESK=HKCU\Control Panel\Desktop"
set "WMET=%DESK%\WindowMetrics"
set "DWM=HKCU\Software\Microsoft\Windows\DWM"
set "PERS=%CV%\Themes\Personalize"
set "BG=%CV%\BackgroundAccessApplications"
set "PWRKEY=HKLM\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes"
set "SAVED=HKCU\Software\MyScripts\Win11-Tweaker"
set "PWR_PS=%TEMP%\Win11-Tweaker-PowerMode.ps1"
set "PERF_GUID=ded574b5-45a0-4f42-8737-46345c09c238"
set "BAL_GUID=00000000-0000-0000-0000-000000000000"
set "HIGH_PLAN=8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c"
set "BAL_PLAN=381b4222-f694-41f0-9685-ff5bb260df2e"
set "POLICY_CO=HKCU\Software\Policies\Microsoft\Windows\WindowsCopilot"
set "CO_STORE=XP9CXNGPPJ97XX"
set "STORE_ID=9MSSGKG348SP"
set "PKG=MicrosoftWindows.Client.WebExperience"
set "KEYS=123456789abcdefghijklmnopqrvwxyz"
set "ERRMSG="
set "ANYFAIL="
call :RESET_QUEUE

if /i "%~1"=="--elevated" goto ELEVATED
if not "%~1"=="" goto DIRECT

call :INIT_LABELS
call :SHOW_STATES

:MENU
cls
echo =====================================================================
echo              WINDOWS 11 - ONE-FILE TWEAK MENU  %VER%
echo =====================================================================
echo   [x] = applied     [ ] = not applied     (preview includes pending)
echo   Pick as many as you like; nothing changes until you choose x.
echo   Pick a pending item again to cancel it.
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
echo   --- WIN10 TOOLS ---
echo    q. Create the "Win10 Tools" shortcut folder on the Desktop (runs right away)
echo.
echo   --- SPEED / PERFORMANCE ---
echo    l. %SV% Reduce visual effects (keeps ClearType and thumbnails)
echo    m. %SF% Max performance power (more heat, shorter battery life)
echo    n. %SG% Stop background apps (little effect on Windows 11)
echo    p. %SWI% Turn off Windows Search indexing (when you don't use Search)
echo    r. %SCO% Remove Copilot (frees memory; may return after Windows updates)
echo.
echo   --- BULK ---
echo    o. Queue four speed tweaks (excludes Copilot removal)
echo    v. Queue all seven clutter fixes
echo    w. Queue undo of everything this script applied
echo    x. Apply queued changes now (%QCOUNT% pending)
echo    y. Clear queued changes
echo    z. Exit
echo.
if %QCOUNT% GTR 0 call :SHOW_MENU_PENDING
if defined ERRMSG echo   %ERRMSG%
set "ERRMSG="
choice /c 123456789abcdefghijklmnopqrvwxyz /n /m "Your choice: "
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
call :RESET_QUEUE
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
:: Uses "exit" (not "exit /b") so the parent reliably gets the result.
:ELEVATED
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
if defined ANYFAIL exit 1
exit 0

:: =====================================================================
::  QUEUING
:: =====================================================================

:RESET_QUEUE
set "QLIST="
set "QSYS="
set "QCOUNT=0"
for /f "delims==" %%V in ('set PEND_ 2^>nul') do set "%%V="
for /f "delims==" %%V in ('set ORIG_ 2^>nul') do set "%%V="
exit /b 0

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
:QA_q
call :WIN10_TOOLS
exit /b 0
:QA_l
call :TOGGLE APPLY_V RESTORE_V SV 0
exit /b 0
:QA_m
call :TOGGLE APPLY_F RESTORE_F SF 0
exit /b 0
:QA_n
call :TOGGLE APPLY_G RESTORE_G SG 0
exit /b 0
:QA_p
call :TOGGLE APPLY_WI RESTORE_WI SWI 1
exit /b 0
:QA_r
call :TOGGLE APPLY_CO RESTORE_CO SCO 0
exit /b 0
:QA_o
call :QUEUE_CMD APPLY_V SV "[x]" 0
call :QUEUE_CMD APPLY_F SF "[x]" 0
call :QUEUE_CMD APPLY_G SG "[x]" 0
call :QUEUE_CMD APPLY_WI SWI "[x]" 1
exit /b 0
:QA_v
for /l %%N in (1,1,7) do call :QUEUE_CMD APPLY_%%N S%%N "[x]" 0
exit /b 0
:QA_w
echo.
echo This queues an undo for each item this script has applied.
call :CONFIRM
if errorlevel 1 exit /b 1
for %%I in (1 2 3 4 5 6 7 8 9 C L I W V F G) do call :UNDO_IF %%I 0
for %%I in (S N M D WI CO) do call :UNDO_IF %%I 1
reg query "%SAVED%" /v Did_CLIP >nul 2>&1
if not errorlevel 1 (
    call :QUEUE_CMD CLIP_UNDO CLQ "[ ]" 0
    set "CLIP_STATE=previous value (pending)"
)
if %QCOUNT%==0 (
    echo Nothing recorded as applied by this script.
    pause
)
exit /b 0

:: %1 item id, %2 system flag
:UNDO_IF
reg query "%SAVED%" /v Did_%1 >nul 2>&1
if errorlevel 1 exit /b 0
call :QUEUE_CMD RESTORE_%1 S%1 "[ ]" %2
exit /b 0

:: %1 apply cmd, %2 restore cmd, %3 state var, %4 system flag (0/1)
:TOGGLE
if not defined PEND_%3 goto TOGGLE_NEW
call :DROP %3
call set "%3=%%ORIG_%3%%"
exit /b 0
:TOGGLE_NEW
call set "CUR=%%%3%%"
if /i "%CUR%"=="[x]" (
    call :QUEUE_CMD %2 %3 "[ ]" %4
) else (
    call :QUEUE_CMD %1 %3 "[x]" %4
)
exit /b 0

:: %1 command token, %2 state var, %3 "[x]" or "[ ]", %4 system flag
:: Only one pending command per state var.
:QUEUE_CMD
if defined PEND_%2 (call :DROP %2) else (call set "ORIG_%2=%%%2%%")
set "PEND_%2=%1"
set "%2=%~3"
set /a QCOUNT+=1
if "%4"=="1" goto QUEUE_CMD_SYS
set "QLIST=%QLIST% %1"
exit /b 0
:QUEUE_CMD_SYS
set "QSYS=%QSYS% %1"
exit /b 0

:: %1 state var: remove its pending command from the queue
:DROP
call set "DCMD=%%PEND_%1%%"
set "PEND_%1="
set "OLDL=%QLIST%"
set "OLDS=%QSYS%"
set "QLIST="
set "QSYS="
for %%C in (%OLDL%) do if /i not "%%C"=="%DCMD%" call set "QLIST=%%QLIST%% %%C"
for %%C in (%OLDS%) do if /i not "%%C"=="%DCMD%" call set "QSYS=%%QSYS%% %%C"
set /a QCOUNT-=1
exit /b 0

:QUEUE_CLIP
echo.
echo   1-512. Set a limit, or U to undo (Windows default: 25).
set "NUM="
set /p "NUM=Limit (or U to undo): "
if not defined NUM exit /b 1
if /i "%NUM%"=="U" (
    call :QUEUE_CMD CLIP_UNDO CLQ "[ ]" 0
    set "CLIP_STATE=previous value (pending)"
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
call :QUEUE_CMD CLIP_%NUM% CLQ "[x]" 0
set "CLIP_STATE=%NUM% items (pending)"
exit /b 0

:: =====================================================================
::  APPLY EVERYTHING AT ONCE
:: =====================================================================

:APPLY_NOW
if %QCOUNT%==0 exit /b 0
set "ERRMSG="
set "ANYFAIL="
echo.
echo Applying %QCOUNT% queued change(s)...
if defined QLIST for %%C in (%QLIST%) do call :DO_CMD %%C
if defined QSYS call :ELEVATE_LIST "%QSYS%"
call :RESET_QUEUE
call :SHOW_STATES
if defined ANYFAIL if not defined ERRMSG set "ERRMSG=Some changes failed."
if defined ERRMSG echo   %ERRMSG%
call :ASK_RESTART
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
if errorlevel 1 (
    set "ERRMSG=Administrator rights were declined or an admin change failed."
    set "ANYFAIL=1"
    exit /b 1
)
exit /b 0

:: Runs one command and records which items are applied
:DO_CMD
set "CMD=%~1"
set "FAIL="
set "SKIP="
if /i "%CMD:~0,5%"=="CLIP_" goto DO_CLIP
call :%CMD%
for /f "tokens=1,2 delims=_" %%A in ("%CMD%") do (
    if /i "%%A"=="APPLY" if not defined FAIL if not defined SKIP reg add "%SAVED%" /v Did_%%B /t REG_SZ /d 1 /f >nul 2>&1
    if /i "%%A"=="RESTORE" if not defined FAIL if not defined SKIP reg delete "%SAVED%" /v Did_%%B /f >nul 2>&1
)
if defined FAIL set "ANYFAIL=1"
exit /b 0

:DO_CLIP
if /i "%CMD%"=="CLIP_UNDO" goto DO_CLIP_UNDO
call :SET "%CLIP%" EnableClipboardHistory 1
call :SET "%CLIP%" MaximumHistorySize %CMD:~5%
if defined FAIL (set "ANYFAIL=1") else reg add "%SAVED%" /v Did_CLIP /t REG_SZ /d 1 /f >nul 2>&1
exit /b 0
:DO_CLIP_UNDO
call :RESTORE_VAL "%CLIP%" MaximumHistorySize REG_DWORD -
call :RESTORE_VAL "%CLIP%" EnableClipboardHistory REG_DWORD -
if defined FAIL (set "ANYFAIL=1") else reg delete "%SAVED%" /v Did_CLIP /f >nul 2>&1
exit /b 0

:: =====================================================================
::  APPLY / RESTORE OPERATIONS
::  RESTORE_VAL puts back the saved value. The last argument is used only
::  if nothing was saved ("-" = delete the value).
:: =====================================================================

:APPLY_1
call :SET "%SEARCH%" SearchboxTaskbarMode 1
exit /b 0
:RESTORE_1
call :RESTORE_VAL "%SEARCH%" SearchboxTaskbarMode REG_DWORD 2
exit /b 0

:APPLY_2
call :SET "%ADV%" ShowTaskViewButton 0
exit /b 0
:RESTORE_2
call :RESTORE_VAL "%ADV%" ShowTaskViewButton REG_DWORD 1
exit /b 0

:APPLY_3
call :SET "%ADV%" Start_IrisRecommendations 0
exit /b 0
:RESTORE_3
call :RESTORE_VAL "%ADV%" Start_IrisRecommendations REG_DWORD -
exit /b 0

:APPLY_4
call :SET "%CDM%" SubscribedContent-338389Enabled 0
call :SET "%CDM%" SubscribedContent-310093Enabled 0
call :SET "%CDM%" SystemPaneSuggestionsEnabled 0
exit /b 0
:RESTORE_4
call :RESTORE_VAL "%CDM%" SubscribedContent-338389Enabled REG_DWORD 1
call :RESTORE_VAL "%CDM%" SubscribedContent-310093Enabled REG_DWORD -
call :RESTORE_VAL "%CDM%" SystemPaneSuggestionsEnabled REG_DWORD 1
exit /b 0

:APPLY_5
call :SET "%CDM%" SilentInstalledAppsEnabled 0
exit /b 0
:RESTORE_5
call :RESTORE_VAL "%CDM%" SilentInstalledAppsEnabled REG_DWORD 1
exit /b 0

:APPLY_6
call :SET "%SCOOBE%" ScoobeSystemSettingEnabled 0
exit /b 0
:RESTORE_6
call :RESTORE_VAL "%SCOOBE%" ScoobeSystemSettingEnabled REG_DWORD -
exit /b 0

:APPLY_7
call :SET "%ENDTASK%" TaskbarEndTask 1
exit /b 0
:RESTORE_7
call :RESTORE_VAL "%ENDTASK%" TaskbarEndTask REG_DWORD -
exit /b 0

:APPLY_8
reg add "%CLSID_CLASSIC%\InprocServer32" /f /ve >nul 2>&1
if errorlevel 1 call :FAILED
exit /b 0
:RESTORE_8
call :DEL_KEY "%CLSID_CLASSIC%"
exit /b 0

:APPLY_9
call :SET "%ADV%" AlwaysShowMenus 1
exit /b 0
:RESTORE_9
call :RESTORE_VAL "%ADV%" AlwaysShowMenus REG_DWORD -
exit /b 0

:APPLY_C
call :SET "%ADV%" HideFileExt 0
call :SET "%ADV%" Hidden 1
call :SET "%ADV%" LaunchTo 1
call :SET "%ADV%" ShowSyncProviderNotifications 0
call :SET "%EXPL%" ShowRecent 0
call :SET "%EXPL%" ShowFrequent 0
exit /b 0
:RESTORE_C
call :RESTORE_VAL "%ADV%" HideFileExt REG_DWORD 1
call :RESTORE_VAL "%ADV%" Hidden REG_DWORD 2
:: Older versions of this script also showed protected system files
call :RESTORE_VAL "%ADV%" ShowSuperHidden REG_DWORD 0
call :RESTORE_VAL "%ADV%" LaunchTo REG_DWORD -
call :RESTORE_VAL "%ADV%" ShowSyncProviderNotifications REG_DWORD -
call :RESTORE_VAL "%EXPL%" ShowRecent REG_DWORD -
call :RESTORE_VAL "%EXPL%" ShowFrequent REG_DWORD -
exit /b 0

:APPLY_L
call :SET "%ADV%" TaskbarAl 0
exit /b 0
:RESTORE_L
call :RESTORE_VAL "%ADV%" TaskbarAl REG_DWORD -
exit /b 0

:: Each icon's old setting is saved under SAVED\Tray before changing it
:APPLY_I
for /f "delims=" %%K in ('reg query "%NOTIFY%" 2^>nul ^| findstr /r /c:"NotifyIconSettings\\[0-9A-Fa-f]"') do call :TRAY_ON "%%K"
call :SET "%TRAYNOTIFY%" SystemTrayChevronVisibility 1
exit /b 0
:TRAY_ON
reg query "%SAVED%\Tray" /v %~nx1 >nul 2>&1
if not errorlevel 1 goto TRAY_SET
set "OLDV=-"
for /f "tokens=1,3" %%A in ('reg query "%~1" /v IsPromoted 2^>nul') do if /i "%%A"=="IsPromoted" set "OLDV=%%B"
reg add "%SAVED%\Tray" /v %~nx1 /t REG_SZ /d "%OLDV%" /f >nul 2>&1
:TRAY_SET
reg add "%~1" /v IsPromoted /t REG_DWORD /d 1 /f >nul 2>&1
exit /b 0

:RESTORE_I
reg query "%SAVED%\Tray" >nul 2>&1
if errorlevel 1 goto TRAY_DEFAULTS
for /f "tokens=1,3" %%A in ('reg query "%SAVED%\Tray" 2^>nul ^| findstr /c:"REG_SZ"') do call :TRAY_BACK %%A %%B
reg delete "%SAVED%\Tray" /f >nul 2>&1
goto TRAY_CHEVRON
:TRAY_DEFAULTS
for /f "delims=" %%K in ('reg query "%NOTIFY%" 2^>nul ^| findstr /r /c:"NotifyIconSettings\\[0-9A-Fa-f]"') do (
    reg delete "%%K" /v IsPromoted /f >nul 2>&1
)
:TRAY_CHEVRON
call :RESTORE_VAL "%TRAYNOTIFY%" SystemTrayChevronVisibility REG_DWORD -
exit /b 0
:TRAY_BACK
reg query "%NOTIFY%\%1" >nul 2>&1
if errorlevel 1 exit /b 0
if "%2"=="-" (
    reg delete "%NOTIFY%\%1" /v IsPromoted /f >nul 2>&1
) else (
    reg add "%NOTIFY%\%1" /v IsPromoted /t REG_DWORD /d %2 /f >nul 2>&1
)
exit /b 0

:APPLY_W
call :SET "%ADV%" TaskbarDa 0
if errorlevel 1 (
    echo Windows blocked this setting. Change it in Settings ^> Personalization ^> Taskbar ^> Widgets.
    pause
)
exit /b 0
:RESTORE_W
call :RESTORE_VAL "%ADV%" TaskbarDa REG_DWORD -
exit /b 0

:APPLY_K
echo.
echo This removes the Web Experience Pack (Weather, News, Stocks) for %USERNAME%.
call :CONFIRM
if errorlevel 1 (
    set "SKIP=1"
    exit /b 0
)
powershell -NoProfile -Command "try { $p = Get-AppxPackage -Name $env:PKG; if ($p) { $p | Remove-AppxPackage -ErrorAction Stop; Write-Host 'Package removed.' } else { Write-Host 'Package is not installed.' } } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 (
    set "ERRMSG=Removing the Web Experience Pack failed."
    set "FAIL=1"
)
exit /b 0
:RESTORE_K
echo.
where winget >nul 2>&1
if errorlevel 1 goto RESTORE_K_STORE
echo Installing with winget...
winget install --id %STORE_ID% --source msstore
if errorlevel 1 goto RESTORE_K_STORE
exit /b 0
:RESTORE_K_STORE
set "SKIP=1"
start "" "ms-windows-store://pdp/?productid=%STORE_ID%"
echo Opened the Microsoft Store listing. Install it there.
exit /b 0

:: Shortcuts to classic tools, as "Name=program arguments" separated by ";"
:: Delete the folder to remove them.
:WIN10_TOOLS
set "W10=Network Adapters=control.exe ncpa.cpl"
set "W10=%W10%;Network and Sharing Center=control.exe /name Microsoft.NetworkAndSharingCenter"
set "W10=%W10%;Control Panel=control.exe"
set "W10=%W10%;Sound=control.exe mmsys.cpl"
set "W10=%W10%;Power Options=control.exe powercfg.cpl"
set "W10=%W10%;Programs and Features=control.exe appwiz.cpl"
set "W10=%W10%;Printers=explorer.exe shell:::{2227A280-3AEA-1069-A2DE-08002B30309D}"
set "W10=%W10%;Device Manager=mmc.exe devmgmt.msc"
set "W10=%W10%;System Properties=SystemPropertiesAdvanced.exe"
set "W10=%W10%;User Accounts=netplwiz.exe"
set "W10=%W10%;Desktop Icons=control.exe desk.cpl,,0"
echo.
powershell -NoProfile -Command "try { $ErrorActionPreference = 'Stop'; $d = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Win10 Tools'; $null = New-Item -ItemType Directory -Force -Path $d; $s = New-Object -ComObject WScript.Shell; foreach ($i in $env:W10 -split ';') { $n, $c = $i -split '=', 2; $t, $a = $c -split ' ', 2; $l = $s.CreateShortcut((Join-Path $d ($n + '.lnk'))); $l.TargetPath = (Get-Command $t).Source; $l.Arguments = [string]$a; $l.Save() }; Write-Host ('Shortcuts created in ' + $d) } catch { Write-Host $_.Exception.Message; exit 1 }"
if errorlevel 1 set "ERRMSG=Could not create the Win10 Tools shortcuts."
pause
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

:APPLY_S
call :SET "%POLICY_EXPL%" DisableSearchBoxSuggestions 1
exit /b 0
:RESTORE_S
call :RESTORE_VAL "%POLICY_EXPL%" DisableSearchBoxSuggestions REG_DWORD -
exit /b 0

:APPLY_N
reg add "HKLM\SOFTWARE\Classes\Directory\shell\OpenCmdHere" /ve /d "New Terminal Window Here" /f >nul 2>&1 || goto FAILED
reg add "HKLM\SOFTWARE\Classes\Directory\shell\OpenCmdHere\Command" /ve /d "cmd.exe /k cd /d \"%%L\"" /f >nul 2>&1 || goto FAILED
reg add "HKLM\SOFTWARE\Classes\Drive\shell\OpenCmdHere" /ve /d "New Terminal Window Here" /f >nul 2>&1 || goto FAILED
reg add "HKLM\SOFTWARE\Classes\Drive\shell\OpenCmdHere\Command" /ve /d "cmd.exe /k cd /d \"%%L\"" /f >nul 2>&1 || goto FAILED
exit /b 0
:RESTORE_N
call :DEL_KEY "HKLM\SOFTWARE\Classes\Directory\shell\OpenCmdHere"
call :DEL_KEY "HKLM\SOFTWARE\Classes\Drive\shell\OpenCmdHere"
exit /b 0

:APPLY_M
reg add "%HKCR_COPY%" /ve /d "{C2FBB630-2971-11D1-A18C-00C04FD75D13}" /f >nul 2>&1 || goto FAILED
reg add "%HKCR_MOVE%" /ve /d "{C2FBB631-2971-11D1-A18C-00C04FD75D13}" /f >nul 2>&1 || goto FAILED
exit /b 0
:RESTORE_M
call :DEL_KEY "%HKCR_COPY%"
call :DEL_KEY "%HKCR_MOVE%"
exit /b 0

:APPLY_D
call :SET "%POLICY_DSH%" AllowNewsAndInterests 0
exit /b 0
:RESTORE_D
call :RESTORE_VAL "%POLICY_DSH%" AllowNewsAndInterests REG_DWORD -
exit /b 0

:: VisualFXSetting 3 = custom. ClearType and thumbnails are left alone.
:APPLY_V
call :SET_SAVED "%VFX%" VisualFXSetting REG_DWORD 3
call :SET_SAVED "%DESK%" UserPreferencesMask REG_BINARY 9012038010000000
call :SET_SAVED "%DESK%" DragFullWindows REG_SZ 0
call :SET_SAVED "%DESK%" MenuShowDelay REG_SZ 0
call :SET_SAVED "%WMET%" MinAnimate REG_SZ 0
call :SET "%ADV%" TaskbarAnimations 0
call :SET "%ADV%" ListviewAlphaSelect 0
call :SET "%ADV%" ListviewShadow 0
call :SET "%DWM%" EnableAeroPeek 0
call :SET "%DWM%" AlwaysHibernateThumbnails 0
call :SET "%PERS%" EnableTransparency 0
exit /b 0
:RESTORE_V
call :RESTORE_VAL "%VFX%" VisualFXSetting REG_DWORD 0
call :RESTORE_VAL "%DESK%" UserPreferencesMask REG_BINARY 9E1E078012000000
call :RESTORE_VAL "%DESK%" DragFullWindows REG_SZ 1
call :RESTORE_VAL "%DESK%" MenuShowDelay REG_SZ 400
call :RESTORE_VAL "%WMET%" MinAnimate REG_SZ 1
call :RESTORE_VAL "%ADV%" TaskbarAnimations REG_DWORD 1
call :RESTORE_VAL "%ADV%" ListviewAlphaSelect REG_DWORD 1
call :RESTORE_VAL "%ADV%" ListviewShadow REG_DWORD 1
call :RESTORE_VAL "%DWM%" EnableAeroPeek REG_DWORD 1
call :RESTORE_VAL "%DWM%" AlwaysHibernateThumbnails REG_DWORD 1
call :RESTORE_VAL "%PERS%" EnableTransparency REG_DWORD 1
:: Older versions of this script also turned off ClearType and thumbnails
call :RESTORE_VAL "%DESK%" FontSmoothing REG_SZ 2
call :RESTORE_VAL "%ADV%" IconsOnly REG_DWORD 0
exit /b 0

:APPLY_F
call :SAVE_VAL "%PWRKEY%" ActiveOverlayAcPowerScheme
call :SAVE_VAL "%PWRKEY%" ActiveOverlayDcPowerScheme
reg query "%SAVED%" /v PrevPowerScheme >nul 2>&1
if errorlevel 1 for /f "tokens=4" %%A in ('powercfg /getactivescheme 2^>nul') do reg add "%SAVED%" /v PrevPowerScheme /t REG_SZ /d "%%A" /f >nul 2>&1
call :WRITE_POWER_PS
powershell -NoProfile -ExecutionPolicy Bypass -File "%PWR_PS%" %PERF_GUID% %PERF_GUID%
set "PWR_ERR=%errorlevel%"
del /q "%PWR_PS%" >nul 2>&1
if not "%PWR_ERR%"=="0" (
    set "ERRMSG=Could not change the Windows 11 power mode."
    set "FAIL=1"
    exit /b 0
)
powercfg /setactive %HIGH_PLAN% >nul 2>&1
if errorlevel 1 (
    set "ERRMSG=The High performance power plan is not available on this PC."
    set "FAIL=1"
)
exit /b 0
:RESTORE_F
set "R_AC=%BAL_GUID%"
set "R_DC=%BAL_GUID%"
set "R_PLAN=%BAL_PLAN%"
for /f "tokens=1,3" %%A in ('reg query "%SAVED%" /v ActiveOverlayAcPowerScheme 2^>nul') do if /i "%%A"=="ActiveOverlayAcPowerScheme" if /i not "%%B"=="-" set "R_AC=%%B"
for /f "tokens=1,3" %%A in ('reg query "%SAVED%" /v ActiveOverlayDcPowerScheme 2^>nul') do if /i "%%A"=="ActiveOverlayDcPowerScheme" if /i not "%%B"=="-" set "R_DC=%%B"
for /f "tokens=1,3" %%A in ('reg query "%SAVED%" /v PrevPowerScheme 2^>nul') do if /i "%%A"=="PrevPowerScheme" set "R_PLAN=%%B"
powercfg /setactive %R_PLAN% >nul 2>&1
if errorlevel 1 (
    set "ERRMSG=Windows blocked restoring the previous power plan."
    set "FAIL=1"
)
call :WRITE_POWER_PS
powershell -NoProfile -ExecutionPolicy Bypass -File "%PWR_PS%" %R_AC% %R_DC%
set "PWR_ERR=%errorlevel%"
del /q "%PWR_PS%" >nul 2>&1
if not "%PWR_ERR%"=="0" (
    set "ERRMSG=Could not restore the Windows 11 power mode."
    set "FAIL=1"
)
if defined FAIL exit /b 0
reg delete "%SAVED%" /v ActiveOverlayAcPowerScheme /f >nul 2>&1
reg delete "%SAVED%" /v ActiveOverlayDcPowerScheme /f >nul 2>&1
reg delete "%SAVED%" /v PrevPowerScheme /f >nul 2>&1
exit /b 0

:APPLY_G
call :SET "%BG%" GlobalUserDisabled 1
exit /b 0
:RESTORE_G
call :RESTORE_VAL "%BG%" GlobalUserDisabled REG_DWORD 0
exit /b 0

:: Stops the SearchIndexer background service to free CPU and disk for users who
:: do not rely on Windows Search. File search becomes slower as a result; the
:: service's original start type is saved and restored on undo.
:APPLY_WI
call :GET_WI_START
if defined WI_START (
    reg query "%SAVED%" /v WSearchStart >nul 2>&1
    if errorlevel 1 reg add "%SAVED%" /v WSearchStart /t REG_SZ /d "%WI_START%" /f >nul 2>&1
)
sc stop WSearch >nul 2>&1
sc config WSearch start= disabled >nul 2>&1
if errorlevel 1 (
    set "ERRMSG=Windows refused the service change. Run as administrator."
    set "FAIL=1"
)
exit /b 0
:RESTORE_WI
set "WI_RESTORE=delayed-auto"
for /f "tokens=1,3" %%A in ('reg query "%SAVED%" /v WSearchStart 2^>nul') do if /i "%%A"=="WSearchStart" set "WI_RESTORE=%%B"
sc config WSearch start= %WI_RESTORE% >nul 2>&1
if errorlevel 1 (
    set "ERRMSG=Windows refused the service change. Run as administrator."
    set "FAIL=1"
    exit /b 0
)
if /i not "%WI_RESTORE%"=="disabled" sc start WSearch >nul 2>&1
reg delete "%SAVED%" /v WSearchStart /f >nul 2>&1
exit /b 0

:GET_WI_START
set "WI_START="
for /f "tokens=3,4,5" %%A in ('sc qc WSearch 2^>nul ^| findstr /i /c:"START_TYPE"') do (
    if /i "%%B"=="AUTO_START" set "WI_START=auto"
    if /i "%%B"=="AUTO_START" if /i "%%C"=="(DELAYED)" set "WI_START=delayed-auto"
    if /i "%%B"=="DEMAND_START" set "WI_START=demand"
    if /i "%%B"=="DISABLED" set "WI_START=disabled"
)
exit /b 0

:: Stops Copilot and uninstalls the app to free memory and background CPU.
:: The legacy policy also hides the old integrated Copilot pane on older builds.
:APPLY_CO
taskkill /f /im copilotapp.exe /im copilotapphost.exe /im copilot-runtime.exe >nul 2>&1
call :SET "%POLICY_CO%" TurnOffWindowsCopilot 1
call :REMOVE_COPILOT
if defined FAIL (
    set "ANYFAIL=1"
    set "FAIL="
    call :RESTORE_VAL "%POLICY_CO%" TurnOffWindowsCopilot REG_DWORD -
    set "FAIL=1"
    set "ERRMSG=Could not uninstall Copilot. Remove it in Settings, Apps, Installed apps."
    exit /b 0
)
exit /b 0
:REMOVE_COPILOT
where winget >nul 2>&1
if not errorlevel 1 (
    winget uninstall --id "ARP\Machine\X86\Microsoft Copilot" --exact --silent --disable-interactivity >nul 2>&1
    if not errorlevel 1 exit /b 0
    winget uninstall --name "Microsoft Copilot" --exact --silent --disable-interactivity >nul 2>&1
    if not errorlevel 1 exit /b 0
)
powershell -NoProfile -Command "try { $p = Get-AppxPackage -Name Microsoft.Copilot; if ($p) { $p | Remove-AppxPackage -ErrorAction Stop; exit 0 }; exit 1 } catch { exit 1 }" >nul 2>&1
if not errorlevel 1 exit /b 0
call :FAILED
exit /b 1
:RESTORE_CO
call :RESTORE_VAL "%POLICY_CO%" TurnOffWindowsCopilot REG_DWORD -
set "SKIP=1"
start "" "ms-windows-store://pdp/?productid=%CO_STORE%"
echo Opened the Microsoft Store listing for Copilot. Install it there if wanted.
exit /b 0

:: Writes a small helper that calls the Windows 11 power mode API (powrprof.dll)
:WRITE_POWER_PS
echo param([string]$AcMode, [string]$DcMode) > "%PWR_PS%"
echo Add-Type -MemberDefinition '[DllImport("powrprof.dll")] public static extern uint PowerSetUserConfiguredACPowerMode(ref Guid g); [DllImport("powrprof.dll")] public static extern uint PowerSetUserConfiguredDCPowerMode(ref Guid g);' -Name PwrMode -Namespace Win32 >> "%PWR_PS%"
echo $g = [Guid]::new($AcMode) >> "%PWR_PS%"
echo $a = [Win32.PwrMode]::PowerSetUserConfiguredACPowerMode([ref]$g) >> "%PWR_PS%"
echo $g = [Guid]::new($DcMode) >> "%PWR_PS%"
echo $d = [Win32.PwrMode]::PowerSetUserConfiguredDCPowerMode([ref]$g) >> "%PWR_PS%"
echo if ($a -ne 0 -or $d -ne 0) { exit 1 } >> "%PWR_PS%"
exit /b 0

:: Saves the old value under SAVED before overwriting it ("-" = did not exist)
:SET_SAVED
call :SAVE_VAL "%~1" %~2
call :SET_T "%~1" %~2 %~3 "%~4"
exit /b

:SAVE_VAL
reg query "%SAVED%" /v %~2 >nul 2>&1
if not errorlevel 1 exit /b 0
set "SAVED_FOUND="
for /f "tokens=1,2,*" %%A in ('reg query "%~1" /v %~2 2^>nul') do if /i "%%A"=="%~2" (
    call :STORE_VAL %~2 %%B "%%C"
    set "SAVED_FOUND=1"
)
if not defined SAVED_FOUND reg add "%SAVED%" /v %~2 /t REG_SZ /d "-" /f >nul 2>&1
exit /b 0

:STORE_VAL
set "SV_DATA=%~3"
if /i "%~2"=="REG_BINARY" set "SV_DATA=%SV_DATA: =%"
reg add "%SAVED%" /v %~1 /t %~2 /d "%SV_DATA%" /f >nul 2>&1
exit /b 0

:: %1 key, %2 value, %3 fallback type, %4 fallback data ("-" = delete)
:RESTORE_VAL
set "R_FOUND="
for /f "tokens=1,2,*" %%A in ('reg query "%SAVED%" /v %~2 2^>nul') do if /i "%%A"=="%~2" (
    call :DO_RESTORE_VAL "%~1" %~2 %%B "%%C"
    set "R_FOUND=1"
)
if not defined R_FOUND call :DO_RESTORE_VAL "%~1" %~2 %~3 "%~4"
if not defined FAIL reg delete "%SAVED%" /v %~2 /f >nul 2>&1
exit /b 0

:DO_RESTORE_VAL
if "%~4"=="-" (
    call :DEL "%~1" %~2
    exit /b 0
)
set "RV_DATA=%~4"
if /i "%~3"=="REG_BINARY" set "RV_DATA=%RV_DATA: =%"
call :SET_T "%~1" %~2 %~3 "%RV_DATA%"
exit /b 0

:SET_T
reg add "%~1" /v %~2 /t %~3 /d "%~4" /f >nul 2>&1
if errorlevel 1 goto FAILED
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
    set "QLABEL=Restore previous clipboard history setting"
    exit /b 0
)
if /i "%CMD:~0,5%"=="CLIP_" (
    set "QLABEL=Set clipboard history limit to %CMD:~5% items"
    exit /b 0
)
call set "QLABEL=%%L_%CMD%%%"
if not defined QLABEL set "QLABEL=%CMD%"
exit /b 0

:INIT_LABELS
set "L_APPLY_1=Shrink taskbar search box to an icon"
set "L_RESTORE_1=Restore taskbar search box"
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
set "L_RESTORE_C=Restore Explorer view settings"
set "L_APPLY_L=Align Start and taskbar icons left"
set "L_RESTORE_L=Restore taskbar alignment"
set "L_APPLY_I=Show all system tray icons"
set "L_RESTORE_I=Restore system tray icon settings"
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
set "L_APPLY_V=Reduce visual effects"
set "L_RESTORE_V=Restore previous visual effects"
set "L_APPLY_F=Best performance power mode and High performance power plan"
set "L_RESTORE_F=Restore previous power mode and power plan"
set "L_APPLY_G=Stop background apps"
set "L_RESTORE_G=Restore background apps"
set "L_APPLY_WI=Disable Windows Search indexing (admin)"
set "L_RESTORE_WI=Restore Windows Search indexing (admin)"
set "L_APPLY_CO=Remove Copilot to free memory and background CPU"
set "L_RESTORE_CO=Restore Copilot policy (reinstall from Store if wanted)"
exit /b 0

:: =====================================================================
::  HELPERS
:: =====================================================================

:: DWORD write that saves the old value first
:SET
call :SAVE_VAL "%~1" %2
reg add "%~1" /v %2 /t REG_DWORD /d %3 /f >nul 2>&1
if errorlevel 1 goto FAILED
exit /b 0

:DEL
reg query "%~1" /v %2 >nul 2>&1
if errorlevel 1 exit /b 0
reg delete "%~1" /v %2 /f >nul 2>&1
if errorlevel 1 goto FAILED
exit /b 0

:DEL_KEY
reg query "%~1" >nul 2>&1
if errorlevel 1 exit /b 0
reg delete "%~1" /f >nul 2>&1
if errorlevel 1 goto FAILED
exit /b 0

:FAILED
set "ERRMSG=Windows refused a change. Some items may not be applied."
set "FAIL=1"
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
echo   1. Restart Explorer now (open folder windows will close)
echo   2. Don't restart anything
echo.
choice /c 12 /n /m "Select an option (1 or 2): "
if errorlevel 255 goto NORESTART
if errorlevel 2 goto NORESTART
echo Restarting Explorer...
taskkill /f /im explorer.exe >nul 2>&1
timeout /t 2 /nobreak >nul 2>&1
tasklist /fi "imagename eq explorer.exe" 2>nul | find /i "explorer.exe" >nul
if errorlevel 1 start "" explorer.exe
exit /b 0
:NORESTART
echo Explorer will restart on next reboot or sign-out.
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

:: [x] means the package is REMOVED
set "SK=[x]"
powershell -NoProfile -Command "if (Get-AppxPackage -Name $env:PKG) { exit 0 } else { exit 1 }" >nul 2>&1
if not errorlevel 1 set "SK=[ ]"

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

call :INIT_STATE SV
call :CHECK "%VFX%" VisualFXSetting 0x3 SV
call :CHECK "%DESK%" DragFullWindows 0 SV
call :CHECK "%DESK%" MenuShowDelay 0 SV
call :CHECK "%WMET%" MinAnimate 0 SV
call :CHECK "%ADV%" TaskbarAnimations 0x0 SV
call :CHECK "%ADV%" ListviewAlphaSelect 0x0 SV
call :CHECK "%ADV%" ListviewShadow 0x0 SV
call :CHECK "%DWM%" EnableAeroPeek 0x0 SV
call :CHECK "%DWM%" AlwaysHibernateThumbnails 0x0 SV
call :CHECK "%PERS%" EnableTransparency 0x0 SV

set "SF=[x]"
for /f "tokens=4" %%A in ('powercfg /getactivescheme 2^>nul') do if /i not "%%A"=="%HIGH_PLAN%" set "SF=[ ]"
call :CHECK "%PWRKEY%" ActiveOverlayAcPowerScheme %PERF_GUID% SF
call :CHECK "%PWRKEY%" ActiveOverlayDcPowerScheme %PERF_GUID% SF

call :INIT_STATE SG
call :CHECK "%BG%" GlobalUserDisabled 0x1 SG

call :INIT_STATE SWI
for /f "tokens=3,4" %%A in ('sc qc WSearch 2^>nul ^| findstr /i /c:"START_TYPE"') do if /i not "%%B"=="DISABLED" set "SWI=[ ]"

call :INIT_STATE SCO
if exist "%ProgramFiles(x86)%\Microsoft\Copilot\Application\copilotapp.exe" set "SCO=[ ]"
if exist "%ProgramFiles%\Microsoft\Copilot\Application\copilotapp.exe" set "SCO=[ ]"
powershell -NoProfile -Command "if (Get-AppxPackage -Name Microsoft.Copilot) { exit 0 } else { exit 1 }" >nul 2>&1
if not errorlevel 1 set "SCO=[ ]"
exit /b 0

:INIT_STATE
set "%1=[x]"
exit /b 0

:CHECK
set "CHKVAL="
for /f "tokens=1,3" %%A in ('reg query "%~1" /v %2 2^>nul') do if /i "%%A"=="%2" set "CHKVAL=%%B"
if /i not "%CHKVAL%"=="%3" set "%4=[ ]"
exit /b 0
