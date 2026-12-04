@echo off
rem ===========================================================================
rem  GitWrapper - git-prompt.cmd
rem
rem  Sets a Git Bash style prompt for cmd.exe:
rem
rem      user@HOST CMD C:\code\my-repo (main)
rem      $
rem
rem  cmd.exe cannot run a command each time it draws the prompt, so this
rem  script writes the current branch into the PROMPT variable. It is called by
rem  gitwrapper-init.cmd when cmd.exe starts, and by the doskey macros after
rem  every cd / chdir / pushd / popd / git / g... command.
rem
rem  Optional environment variables:
rem      GITWRAPPER_NO_PROMPT=1   leave PROMPT alone (use the aliases only)
rem      GITWRAPPER_NO_COLOR=1    plain prompt without ANSI colours
rem
rem  The caller's ERRORLEVEL is preserved.
rem ===========================================================================
set "_gw_rc=%ERRORLEVEL%"
if defined GITWRAPPER_NO_PROMPT goto :done

rem git output goes through a temp file instead of FOR /F, because FOR /F
rem starts an extra cmd.exe for every command (slower, and it runs AutoRun).
rem "call git" also works when git is a .cmd/.bat wrapper instead of git.exe.
set "_gw_tmp=%TEMP%\gitwrapper-%RANDOM%%RANDOM%.tmp"
set "_gw_git="
set "_gw_branch="
set "_gw_detached="
set "_gw_gitdir="
set "_gw_state="
set "_gw_step="
set "_gw_total="

rem --- 1. Current branch ------------------------------------------------------
rem Exit code 0 = on a branch, 1 = detached HEAD, 2+ = not a repo / no git.
call git symbolic-ref --short -q HEAD >"%_gw_tmp%" 2>nul
if errorlevel 2 goto :build
if errorlevel 1 (set "_gw_detached=1") else call :read _gw_branch "%_gw_tmp%"

rem --- 2. Operation in progress (same labels as Git Bash) ---------------------
rem A relative git dir keeps non-ASCII folder names out of the temp file (cmd
rem reads it in the console code page). --path-format needs Git 2.31+; with
rem older Git the state is skipped but the branch is still shown.
call git rev-parse --path-format=relative --git-dir >"%_gw_tmp%" 2>nul
if not errorlevel 1 call :read _gw_gitdir "%_gw_tmp%"
if defined _gw_gitdir set "_gw_gitdir=%_gw_gitdir:/=\%"
if defined _gw_gitdir if not exist "%_gw_gitdir%\HEAD" set "_gw_gitdir="
if not defined _gw_gitdir goto :head

if exist "%_gw_gitdir%\rebase-merge\" (
    set "_gw_state=|REBASE"
    call :read _gw_branch "%_gw_gitdir%\rebase-merge\head-name"
    call :read _gw_step   "%_gw_gitdir%\rebase-merge\msgnum"
    call :read _gw_total  "%_gw_gitdir%\rebase-merge\end"
) else if exist "%_gw_gitdir%\rebase-apply\" (
    call :read _gw_step  "%_gw_gitdir%\rebase-apply\next"
    call :read _gw_total "%_gw_gitdir%\rebase-apply\last"
    if exist "%_gw_gitdir%\rebase-apply\rebasing" (
        set "_gw_state=|REBASE"
        call :read _gw_branch "%_gw_gitdir%\rebase-apply\head-name"
    ) else if exist "%_gw_gitdir%\rebase-apply\applying" (
        set "_gw_state=|AM"
    ) else (
        set "_gw_state=|AM/REBASE"
    )
) else if exist "%_gw_gitdir%\MERGE_HEAD" (
    set "_gw_state=|MERGING"
) else if exist "%_gw_gitdir%\CHERRY_PICK_HEAD" (
    set "_gw_state=|CHERRY-PICKING"
) else if exist "%_gw_gitdir%\REVERT_HEAD" (
    set "_gw_state=|REVERTING"
) else if exist "%_gw_gitdir%\BISECT_LOG" (
    set "_gw_state=|BISECTING"
)

:head
rem --- 3. Detached HEAD: show the tag, else the short hash, like Git Bash -----
if defined _gw_branch goto :format
if not defined _gw_detached goto :format
call git describe --tags --exact-match HEAD >"%_gw_tmp%" 2>nul
if not errorlevel 1 call :read _gw_branch "%_gw_tmp%"
if defined _gw_branch goto :wrap
call git rev-parse --short HEAD >"%_gw_tmp%" 2>nul
if not errorlevel 1 call :read _gw_branch "%_gw_tmp%"
if defined _gw_branch set "_gw_branch=%_gw_branch%..."
:wrap
if defined _gw_branch set "_gw_branch=(%_gw_branch%)"

:format
if not defined _gw_branch goto :build
set "_gw_branch=%_gw_branch:refs/heads/=%"
rem "$" starts a special code inside PROMPT, so double it.
set "_gw_branch=%_gw_branch:$=$$%"
if defined _gw_step if defined _gw_total set "_gw_state=%_gw_state% %_gw_step%/%_gw_total%"
set "_gw_git= (%_gw_branch%%_gw_state%)"

:build
rem --- 4. Build the prompt ----------------------------------------------------
rem  $E[..m = colour   $P = current folder   $_ = new line   $$ = "$"
rem  32 green, 35 magenta, 33 yellow, 36 cyan, 0 reset (Git Bash colours)
if defined GITWRAPPER_NO_COLOR goto :plain
set "PROMPT=$E[32m%USERNAME%@%COMPUTERNAME% $E[35mCMD $E[33m$P$E[36m%_gw_git%$E[0m$_$$ "
goto :done
:plain
set "PROMPT=%USERNAME%@%COMPUTERNAME% CMD $P%_gw_git%$_$$ "

:done
if defined _gw_tmp del "%_gw_tmp%" >nul 2>&1
for %%v in (tmp git branch detached gitdir state step total) do set "_gw_%%v="
set "_gw_rc=" & exit /b %_gw_rc%


:read
rem Usage: call :read VARIABLE FILE
rem Reads the first line of a file into a variable. Double quotes are dropped
rem so the value can never break out of the quoted SET commands above.
set "%~1="
if exist "%~2" set /p %~1=<"%~2"
if defined %~1 call set "%~1=%%%~1:"=%%"
exit /b 0
