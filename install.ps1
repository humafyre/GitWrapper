# =============================================================================
#  GitWrapper installer - Windows (Command Prompt + Git Bash)
#
#  Run in PowerShell (no administrator rights needed):
#
#      irm https://raw.githubusercontent.com/humafyre/GitWrapper/main/install.ps1 | iex
#
#  What it does:
#    1. downloads GitWrapper to %USERPROFILE%\.gitwrapper (git clone, or a
#       .zip when git is missing). If it is already there, it is updated.
#    2. registers it with cmd.exe (AutoRun registry value, current user only)
#    3. adds the shorthands to Git Bash (~/.bashrc) if Git Bash is installed,
#       and to ~/.zshrc if zsh is installed in Git Bash too
#
#  Run it again at any time to update. To remove GitWrapper:
#      irm https://raw.githubusercontent.com/humafyre/GitWrapper/main/uninstall.ps1 | iex
#
#  Options (environment variables), for example:
#      $env:GITWRAPPER_SKIP_BASH = '1'; irm .../install.ps1 | iex
#
#      GITWRAPPER_DIR        install folder        (default: %USERPROFILE%\.gitwrapper)
#      GITWRAPPER_REPO       git repository URL    (default: GitHub)
#      GITWRAPPER_REF        branch or tag         (default: main)
#      GITWRAPPER_SKIP_CMD   1 = do not set up cmd.exe
#      GITWRAPPER_SKIP_BASH  1 = do not set up Git Bash
#      GITWRAPPER_SKIP_ZSH   1 = do not set up zsh (in Git Bash)
# =============================================================================

# Everything runs inside this script block: nothing leaks into your PowerShell
# session, and it never calls "exit" (which would close the window under iex).
& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference    = 'SilentlyContinue'   # much faster downloads in PowerShell 5.1

    function Write-Step([string]$Text) { Write-Host "==> $Text" -ForegroundColor Cyan }
    function Write-Ok([string]$Text)   { Write-Host "    $Text" -ForegroundColor Green }
    function Write-Warn([string]$Text) { Write-Host "    warning: $Text" -ForegroundColor Yellow }

    function Test-GitWrapperDir([string]$Path) {
        (Test-Path -LiteralPath (Join-Path $Path 'cmd\gitwrapper-init.cmd')) -and
        (Test-Path -LiteralPath (Join-Path $Path 'bash\git-aliases.sh'))
    }

    # Git Bash's bash.exe (never WSL's C:\Windows\System32\bash.exe).
    # Keep in sync with uninstall.ps1.
    function Find-GitBash($Git) {
        $candidates = New-Object System.Collections.Generic.List[string]
        if ($Git) {
            # git.exe lives in <Git>\cmd or <Git>\mingw64\bin; bash.exe in <Git>\bin
            $d = Split-Path -Parent $Git.Source
            for ($i = 0; $i -lt 3 -and $d; $i++) {
                $d = Split-Path -Parent $d
                if ($d) { $candidates.Add((Join-Path $d 'bin\bash.exe')) }
            }
        }
        foreach ($root in @($env:ProgramFiles, $env:ProgramW6432, ${env:ProgramFiles(x86)})) {
            if ($root) { $candidates.Add((Join-Path $root 'Git\bin\bash.exe')) }
        }
        if ($env:LOCALAPPDATA) { $candidates.Add((Join-Path $env:LOCALAPPDATA 'Programs\Git\bin\bash.exe')) }
        $candidates.Add((Join-Path $HOME 'scoop\apps\git\current\bin\bash.exe'))
        foreach ($c in $candidates) {
            if (Test-Path -LiteralPath $c) { return $c }
        }
        return $null
    }

    # Download a fresh copy of GitWrapper into $Target (which must not exist yet).
    function Get-GitWrapperFiles([string]$Target, $Git, [string]$Repo, [string]$Ref) {
        if ($Git) {
            & $Git.Source clone --quiet --branch $Ref $Repo $Target
            if ($LASTEXITCODE -ne 0) { throw "git clone failed ($Repo, $Ref)." }
            return
        }
        # No git: download the .zip from GitHub instead.
        try {
            [Net.ServicePointManager]::SecurityProtocol =
                [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        } catch { }
        $url   = ($Repo -replace '\.git$', '') + "/archive/$Ref.zip"
        $zip   = "$Target.zip"
        $unzip = "$Target.unzip"
        try {
            Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
            Expand-Archive -LiteralPath $zip -DestinationPath $unzip -Force
            $top = Get-ChildItem -LiteralPath $unzip -Directory | Select-Object -First 1
            if (-not $top) { throw "Unexpected archive layout: $url" }
            Move-Item -LiteralPath $top.FullName -Destination $Target
        }
        finally {
            foreach ($p in @($zip, $unzip)) {
                if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Recurse -Force -ErrorAction SilentlyContinue }
            }
        }
    }

    # --- Checks and settings -------------------------------------------------
    if ($PSVersionTable.PSVersion.Major -ge 6 -and -not $IsWindows) {
        Write-Host 'This installer is for Windows. On Linux / macOS run:' -ForegroundColor Red
        Write-Host '    curl -fsSL https://raw.githubusercontent.com/humafyre/GitWrapper/main/install.sh | bash'
        return
    }

    $repo = if ($env:GITWRAPPER_REPO) { $env:GITWRAPPER_REPO } else { 'https://github.com/humafyre/GitWrapper.git' }
    $ref  = if ($env:GITWRAPPER_REF)  { $env:GITWRAPPER_REF }  else { 'main' }
    $dir  = if ($env:GITWRAPPER_DIR)  { $env:GITWRAPPER_DIR }  else { Join-Path $HOME '.gitwrapper' }
    $dir  = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($dir).TrimEnd('\', '/')
    $git  = Get-Command git -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1

    Write-Host ''
    Write-Step 'Installing GitWrapper'
    if (-not $git) {
        Write-Warn ('git was not found. GitWrapper will download, but the shorthands need Git for Windows: ' +
                    'https://git-scm.com/download/win')
    }

    # --- 1. Files ------------------------------------------------------------
    $isOurs = Test-GitWrapperDir $dir
    if ((Test-Path -LiteralPath $dir) -and -not $isOurs -and
        @(Get-ChildItem -LiteralPath $dir -Force).Count -gt 0) {
        Write-Host "$dir already exists and is not a GitWrapper folder." -ForegroundColor Red
        Write-Host 'Move it away, or choose another folder with $env:GITWRAPPER_DIR, then run the installer again.'
        return
    }

    if ($isOurs -and $git -and (Test-Path -LiteralPath (Join-Path $dir '.git'))) {
        Write-Step "Updating $dir"
        & $git.Source -C $dir pull --ff-only --quiet
        if ($LASTEXITCODE -eq 0) {
            Write-Ok ('Up to date: ' + (& $git.Source -C $dir log -1 --format='%h %s'))
        }
        else {
            Write-Warn "Could not update (local changes in $dir?). Keeping the current version."
        }
    }
    else {
        Write-Step "Downloading GitWrapper to $dir"
        $parent = Split-Path -Parent $dir
        if ($parent -and -not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent | Out-Null }
        $tmp = "$dir.tmp-$PID"
        if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force }
        try {
            Get-GitWrapperFiles -Target $tmp -Git $git -Repo $repo -Ref $ref
            if (-not (Test-GitWrapperDir $tmp)) { throw "The download looks incomplete ($repo, $ref)." }
            # Only reached when $dir is missing, empty, or an older GitWrapper copy.
            if (Test-Path -LiteralPath $dir) { Remove-Item -LiteralPath $dir -Recurse -Force }
            Move-Item -LiteralPath $tmp -Destination $dir
        }
        finally {
            if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
        }
        Write-Ok 'Downloaded'
    }

    $failed = @()

    # --- 2. Command Prompt (cmd.exe) ------------------------------------------
    if ($env:GITWRAPPER_SKIP_CMD -eq '1') {
        Write-Step 'Skipping Command Prompt (GITWRAPPER_SKIP_CMD=1)'
    }
    else {
        Write-Step 'Setting up Command Prompt (cmd.exe)'
        try {
            # Run register.ps1 as a script block: that works even where the
            # execution policy blocks .ps1 files.
            $register = [scriptblock]::Create([IO.File]::ReadAllText((Join-Path $dir 'cmd\register.ps1')))
            & $register -InitScript (Join-Path $dir 'cmd\gitwrapper-init.cmd')
        }
        catch {
            $failed += 'Command Prompt'
            Write-Warn "Could not set up cmd.exe: $($_.Exception.Message)"
            Write-Warn "Double-click $(Join-Path $dir 'cmd\install.cmd') or see the README (Registry Editor)."
        }
    }

    # --- 3. Git Bash -------------------------------------------------------------
    if ($env:GITWRAPPER_SKIP_BASH -eq '1') {
        Write-Step 'Skipping Git Bash (GITWRAPPER_SKIP_BASH=1)'
    }
    else {
        $bash = Find-GitBash $git
        if (-not $bash) {
            Write-Step 'Git Bash not found - skipping it'
        }
        else {
            Write-Step "Setting up Git Bash ($bash)"
            $oldPath = $env:PATH
            $oldHome = $env:HOME
            try {
                # Make Git's Unix tools (awk, grep, ...) available to the script.
                $gitRoot  = Split-Path -Parent (Split-Path -Parent $bash)
                $env:PATH = (Join-Path $gitRoot 'usr\bin') + ';' + $env:PATH
                if (-not $env:HOME) { $env:HOME = $HOME }
                & $bash ((Join-Path $dir 'bash\register.sh') -replace '\\', '/')
                if ($LASTEXITCODE -ne 0) { throw "bash exited with code $LASTEXITCODE" }
            }
            catch {
                $failed += 'Git Bash'
                Write-Warn "Could not set up Git Bash: $($_.Exception.Message)"
                Write-Warn ("In Git Bash run:  bash '" + ((Join-Path $dir 'bash\register.sh') -replace '\\', '/') + "'")
            }
            finally {
                $env:PATH = $oldPath
                $env:HOME = $oldHome
            }
        }
    }

    # --- Summary -----------------------------------------------------------------
    Write-Host ''
    if ($failed.Count -eq 0) {
        Write-Host 'GitWrapper is installed!' -ForegroundColor Green
    }
    else {
        Write-Host ("GitWrapper is installed, but setting up " + ($failed -join ' and ') + ' failed (see above).') -ForegroundColor Yellow
    }
    Write-Host "  Folder : $dir"
    Write-Host '  Next   : open a NEW Command Prompt or Git Bash window and try: gs'
    Write-Host '           type ghelp to list all shorthands'
    Write-Host '  Update : run the same install command again'
    Write-Host '  Remove : irm https://raw.githubusercontent.com/humafyre/GitWrapper/main/uninstall.ps1 | iex'
    Write-Host ''
}
