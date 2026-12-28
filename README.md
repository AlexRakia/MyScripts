# MyScripts

Scripts for a quieter, less cluttered Windows 11 environment. Read a script before running it; several change the registry.

## Quick start: one file, one command

On any Windows 11 PC, open **PowerShell** and paste this single line:

```powershell
iwr https://raw.githubusercontent.com/AlexRakia/MyScripts/main/Win11-Tweaker.bat -OutFile "$env:TEMP\Win11-Tweaker.bat"; & "$env:TEMP\Win11-Tweaker.bat"
```

It downloads and runs **[Win11-Tweaker.bat](https://raw.githubusercontent.com/AlexRakia/MyScripts/main/Win11-Tweaker.bat)** — a single self-contained menu with all the tweaks, live `[x]`/`[ ]` status, apply/undo for each item, Apply all, and Undo everything. Standard user by default; it asks for administrator rights only for system-wide options.

**Got an `.html` file?** That means you saved the GitHub webpage instead of the raw script. Use the PowerShell command above, or use the direct raw download link next to `Win11-Tweaker.bat` below (GitHub's "Download raw file" button also works). No ZIP, no renaming, no other files needed.

## Individual scripts

Names ending in `- System` need administrator rights and apply to the whole PC. Names ending in `- Admin` need administrator rights but change only one account. The other files change only your account and need no elevation.

### Win11-Tweaker.bat

One self-contained menu containing all the tweaks below, with status display and undo. You can use it instead of downloading individual files. It also has a **Speed / Performance** section: minimum visual effects, full-performance power mode and plan (cancels power saving), stop background apps, and turning off Windows Search indexing (for systems that don't use Search), plus a bulk key to queue all four. Each option restores your previous settings on undo. It can also remove the Copilot app to free idle memory and background CPU, and create a **Win10 Tools** folder on the Desktop with shortcuts to classic Control Panel tools.

### RegImport-Menu.bat

Lists every `.reg` file in this repository, shows the one you pick and imports it with `reg import`. Run it normally: it asks for administrator rights only for files ending in `- Admin` or `- System`.

## Win11

| File | What it does | Admin | Undo |
|---|---|---|---|
| `ClipboardHistory512.bat` | Raises the clipboard history limit (1-512; Windows default is 25) and offers to restart the PC | No | `ClipboardHistory512.bat undo` |

## Win11/Explorer Tweaks

| File | What it does | Admin | Undo |
|---|---|---|---|
| `Context Menu-Classic.bat` | Switches to the classic right-click menu | No | `Context Menu-Modern.bat` |
| `Context Menu-Modern.bat` | Restores the Windows 11 right-click menu | No | `Context Menu-Classic.bat` |
| `Menu Show Always.bat` | Keeps Explorer's upper menu strip visible on builds that support it | No | `reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v AlwaysShowMenus /f` |
| `Clutter Cleanup - User.bat` | Menu that shows which of seven taskbar, Start and suggestion tweaks are applied, and switches them one by one or all at once | No (user level) | Same menu: press the item again, or U to undo all (Windows defaults) |
| `explorer-basics-view - User.reg` | Shows extensions, hidden and protected system files; opens This PC; hides recent and frequent items | No (`reg import`); double-click may prompt | `explorer-basics-view-undo - User.reg` (Windows defaults) |
| `Search Suggestions Off - Admin.reg` | Turns off web suggestions in search, for your account | Yes | `Search Suggestions On - Admin.reg` |
| `NewTerminalWindowHere - System.reg` | Adds "New Terminal Window Here" (Command Prompt) to folders and drives | Yes | `NewTerminalWindowHere-Remove - System.reg` |
| `Start Menu Left - User.reg` | Aligns Start and the taskbar icons to the left | No (`reg import`); double-click may prompt | `reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" /v TaskbarAl /f` |
| `Widgets Policy - System.bat` | Disables or restores Windows Widgets for the whole PC by policy | Yes, asks for it (system level) | Menu option 2 |
| `Widgets - User.bat` | Hides or shows the taskbar Widgets button; removes or reinstalls the Web Experience Pack | No (user level) | Menu options 2 and 4 |
| `Control Panel - God Mode/` | How to create the "God Mode" folder | No | Delete the folder |

## Windows/Explorer Tweaks

| File | What it does | Admin | Undo |
|---|---|---|---|
| `CopyToFolder - System.reg` | Adds "Copy to..." to the right-click menu | Yes | `CopyToFolder-Remove - System.reg` |
| `MoveToFolder - System.reg` | Adds "Move to..." to the right-click menu | Yes | `MoveToFolder-Remove - System.reg` |

On Windows 11, entries added to the right-click menu appear in the classic menu ("Show more options").
