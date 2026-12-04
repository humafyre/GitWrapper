@echo off
rem ===========================================================================
rem  GitWrapper - uninstall.cmd
rem
rem  Removes GitWrapper from cmd.exe's AutoRun registry value. Any other
rem  AutoRun command (Anaconda, Clink, ...) is kept.
rem ===========================================================================
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0register.ps1" -Uninstall
if not errorlevel 1 (
    echo.
    echo Done. New Command Prompt windows will start without GitWrapper.
)

rem Keep the window open when started by double-clicking in Explorer.
setlocal EnableDelayedExpansion
set "_gw_cl=!CMDCMDLINE:"=!"
if /i not "!_gw_cl: /c=!"=="!_gw_cl!" pause
endlocal
