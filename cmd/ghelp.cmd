@echo off
rem ===========================================================================
rem  GitWrapper - ghelp.cmd
rem
rem  Lists all git shorthands, grouped by the ";= --- Section ---" headers in
rem  aliases.doskey, followed by your personal ones from
rem  .gitwrapper_aliases.doskey in your user folder.
rem
rem      ghelp           show everything
rem      ghelp push      only shorthands whose name or command contains "push"
rem
rem  Started by the "ghelp" doskey macro.
rem ===========================================================================
setlocal EnableDelayedExpansion
set "filter=%~1"
set "found="
set "hdr="

echo.
if defined filter (
    echo GitWrapper shorthands matching "!filter!"
) else (
    echo GitWrapper shorthands   - type "ghelp TEXT" to show only matching ones
)

call :list "%~dp0aliases.doskey"
if exist "%USERPROFILE%\.gitwrapper_aliases.doskey" (
    set "hdr=Your own shorthands - %USERPROFILE%\.gitwrapper_aliases.doskey"
    call :list "%USERPROFILE%\.gitwrapper_aliases.doskey" keep-header
)

if not defined found (
    echo.
    echo No shorthand matches "!filter!".
)
echo.
endlocal
exit /b 0


:list
rem Usage: call :list FILE [keep-header]
rem Each line is split at the first "=" and "$": NAME=COMMAND $* ...
rem so the displayed command stops before "$*" and the prompt-refresh part.
if "%~2"=="" set "hdr="
for /f "usebackq eol=: tokens=1,2 delims==$" %%a in ("%~1") do (
    set "name=%%a"
    set "text=%%b"
    if "!name!"==";" (
        if defined text if "!text:~0,5!"==" --- " (
            set "text=!text:~5! --"
            set "text=!text: --=~!"
            for /f "tokens=1 delims=~" %%h in ("!text!") do set "hdr=%%h"
        )
    ) else (
        call :entry
    )
)
exit /b 0


:entry
rem Prints one shorthand (uses name / text / filter / hdr from :list).
if /i "!name!"=="ghelp" exit /b 0
if not defined text exit /b 0
rem Skip the wrappers that only refresh the prompt (cd=cd ..., git=git ...).
for /f "tokens=1" %%c in ("!text!") do if /i "%%c"=="!name!" exit /b 0
if defined filter (
    set "line=!name! !text!"
    if /i "!line:%filter%=!"=="!line!" exit /b 0
)
if defined hdr (
    echo.
    echo !hdr!
    set "hdr="
)
set "found=1"
if "!name:~8!"=="" (
    set "pad=!name!        "
    echo   !pad:~0,8!!text!
) else (
    echo   !name! !text!
)
exit /b 0
