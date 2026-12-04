@echo off
rem ===========================================================================
rem  GitWrapper - install.cmd
rem
rem  Registers GitWrapper with cmd.exe for the current user (no admin rights
rem  needed). Double-click it, or run it from a Command Prompt.
rem  Safe to run again, e.g. after moving the GitWrapper folder.
rem ===========================================================================
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
if errorlevel 1 (
    echo.
    echo Installation failed. See README.md, section "Install manually with Registry Editor".
) else (
    echo.
    echo Done. Open a NEW Command Prompt window to start using GitWrapper.
)

rem Keep the window open when started by double-clicking in Explorer.
setlocal EnableDelayedExpansion
set "_gw_cl=!CMDCMDLINE:"=!"
if /i not "!_gw_cl: /c=!"=="!_gw_cl!" pause
endlocal
