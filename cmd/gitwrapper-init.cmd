@echo off
rem ===========================================================================
rem  GitWrapper - gitwrapper-init.cmd
rem
rem  Runs every time cmd.exe starts (registered in the AutoRun registry value
rem  by install.cmd). It:
rem    1. loads the git shorthands (doskey macros) from aliases.doskey
rem    2. sets a Git Bash style prompt that shows the current git branch
rem
rem  You can also run this file by hand to try GitWrapper in the current
rem  window without installing anything.
rem ===========================================================================

rem --- Skip non-interactive shells -------------------------------------------
rem AutoRun also fires for hidden "cmd /c ..." processes started by scripts,
rem build tools, editors and FOR /F loops. Leave those alone so they stay fast
rem and unaffected. Delayed expansion keeps special characters in the command
rem line from being interpreted.
setlocal EnableDelayedExpansion
set "_gw_cl=!CMDCMDLINE:~0,512!"
set "_gw_cl=!_gw_cl:"=!"
if /i not "!_gw_cl: /c=!"=="!_gw_cl!" (endlocal & exit /b 0)
endlocal

rem --- Locate GitWrapper (the folder above this script) ----------------------
for %%I in ("%~dp0..") do set "GITWRAPPER_HOME=%%~fI"

rem --- 1. Git shorthands, then your personal ones (kept outside this folder so
rem        updates never overwrite them) --------------------------------------
doskey /macrofile="%GITWRAPPER_HOME%\cmd\aliases.doskey"
if exist "%USERPROFILE%\.gitwrapper_aliases.doskey" doskey /macrofile="%USERPROFILE%\.gitwrapper_aliases.doskey"

rem --- 2. Prompt with the current git branch ---------------------------------
call "%GITWRAPPER_HOME%\cmd\git-prompt.cmd"
exit /b 0
