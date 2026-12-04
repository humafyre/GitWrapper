# =============================================================================
#  GitWrapper uninstaller - Windows (Command Prompt + Git Bash)
#
#  Run in PowerShell:
#
#      irm https://raw.githubusercontent.com/humafyre/GitWrapper/main/uninstall.ps1 | iex
#
#  Removes the cmd.exe AutoRun entry, the Git Bash ~/.bashrc / ~/.zshrc
#  blocks and the %USERPROFILE%\.gitwrapper folder. Your personal shorthand files
#  (.gitwrapper_aliases.doskey / .gitwrapper_aliases.sh) are kept.
#
#  If you installed to another folder, set $env:GITWRAPPER_DIR first.
# =============================================================================

# Runs in its own scope and never calls "exit" (which would close the window).
& {
    $ErrorActionPreference = 'Stop'

    function Write-Step([string]$Text) { Write-Host "==> $Text" -ForegroundColor Cyan }
    function Write-Warn([string]$Text) { Write-Host "    warning: $Text" -ForegroundColor Yellow }

    function Test-GitWrapperDir([string]$Path) {
        (Test-Path -LiteralPath (Join-Path $Path 'cmd\gitwrapper-init.cmd')) -and
        (Test-Path -LiteralPath (Join-Path $Path 'bash\git-aliases.sh'))
    }

    # Git Bash's bash.exe (never WSL's C:\Windows\System32\bash.exe).
    # Keep in sync with install.ps1.
    function Find-GitBash($Git) {
        $candidates = New-Object System.Collections.Generic.List[string]
        if ($Git) {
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

    $dir = if ($env:GITWRAPPER_DIR) { $env:GITWRAPPER_DIR } else { Join-Path $HOME '.gitwrapper' }
    $dir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($dir).TrimEnd('\', '/')

    Write-Host ''
    if (-not (Test-GitWrapperDir $dir)) {
        Write-Host "GitWrapper is not installed in $dir - nothing to do."
        Write-Host 'If you installed it somewhere else, set $env:GITWRAPPER_DIR to that folder and run this again.'
        return
    }

    # --- 1. Command Prompt (cmd.exe) ------------------------------------------
    Write-Step 'Removing GitWrapper from Command Prompt (cmd.exe)'
    try {
        $register = [scriptblock]::Create([IO.File]::ReadAllText((Join-Path $dir 'cmd\register.ps1')))
        & $register -Uninstall
    }
    catch {
        Write-Warn "Could not update the registry: $($_.Exception.Message)"
        Write-Warn "$dir was kept. Double-click $(Join-Path $dir 'cmd\uninstall.cmd'), then run this uninstaller again."
        return
    }

    # --- 2. Git Bash -------------------------------------------------------------
    $git  = Get-Command git -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    $bash = Find-GitBash $git
    if ($bash) {
        Write-Step 'Removing GitWrapper from Git Bash'
        $oldPath = $env:PATH
        $oldHome = $env:HOME
        try {
            $gitRoot  = Split-Path -Parent (Split-Path -Parent $bash)
            $env:PATH = (Join-Path $gitRoot 'usr\bin') + ';' + $env:PATH
            if (-not $env:HOME) { $env:HOME = $HOME }
            & $bash ((Join-Path $dir 'bash\register.sh') -replace '\\', '/') --uninstall
            if ($LASTEXITCODE -ne 0) { Write-Warn "bash exited with code $LASTEXITCODE" }
        }
        finally {
            $env:PATH = $oldPath
            $env:HOME = $oldHome
        }
    }

    # --- 3. Files ----------------------------------------------------------------
    Write-Step "Deleting $dir"
    $here = (Get-Location).ProviderPath
    if ($here -and ($here -eq $dir -or $here.StartsWith($dir + '\', [StringComparison]::OrdinalIgnoreCase))) {
        Set-Location $HOME
    }
    Remove-Item -LiteralPath $dir -Recurse -Force

    Write-Host ''
    Write-Host 'GitWrapper has been uninstalled.' -ForegroundColor Green
    Write-Host '  Close any open Command Prompt / Git Bash windows to finish.'
    foreach ($f in @((Join-Path $HOME '.gitwrapper_aliases.doskey'), (Join-Path $HOME '.gitwrapper_aliases.sh'))) {
        if (Test-Path -LiteralPath $f) { Write-Host "  Your personal shorthands were kept: $f" }
    }
    Write-Host ''
}
