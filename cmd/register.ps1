<#
.SYNOPSIS
    Registers (or removes) GitWrapper in cmd.exe's AutoRun registry value.

.DESCRIPTION
    cmd.exe runs the command stored in

        HKEY_CURRENT_USER\Software\Microsoft\Command Processor\AutoRun

    every time it starts. This script puts a call to gitwrapper-init.cmd in
    that value. An existing AutoRun command (Anaconda, Clink, ...) is kept.
    Only the current user is affected; administrator rights are not needed.
    Running it again is safe: an older GitWrapper entry (e.g. from a previous
    folder) is replaced, never duplicated.

    Called by cmd\install.cmd, cmd\uninstall.cmd and the one-line installers
    (install.ps1 / install.sh in the repository root).

.PARAMETER Uninstall
    Remove GitWrapper from AutoRun instead of adding it.

.PARAMETER InitScript
    Full path of gitwrapper-init.cmd. Defaults to the one next to this file.
    Needed only when this script is run as a script block (no file path).

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File register.ps1

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File register.ps1 -Uninstall
#>
[CmdletBinding()]
param(
    [switch]$Uninstall,
    [string]$InitScript
)

$ErrorActionPreference = 'Stop'

$subKey     = 'Software\Microsoft\Command Processor'
$initScript = if ($InitScript) { $InitScript } else { Join-Path $PSScriptRoot 'gitwrapper-init.cmd' }

# The parentheses let this entry sit safely next to other AutoRun commands
# joined with "&" (an IF without them would swallow everything after it).
$entry      = '(if exist "{0}" call "{0}")' -f $initScript

# Matches a GitWrapper entry from any install location.
$entryRegex = '\(if exist "[^"]*\\gitwrapper-init\.cmd" call "[^"]*\\gitwrapper-init\.cmd"\)'

$key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($subKey)
try {
    $hasValue = $key.GetValueNames() -contains 'AutoRun'
    $current  = ''
    $kind     = [Microsoft.Win32.RegistryValueKind]::String
    if ($hasValue) {
        $current = [string]$key.GetValue('AutoRun', '',
            [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
        if ($key.GetValueKind('AutoRun') -eq [Microsoft.Win32.RegistryValueKind]::ExpandString) {
            $kind = [Microsoft.Win32.RegistryValueKind]::ExpandString
        }
    }

    # Everything in AutoRun that is not ours, with our "&" separator removed.
    $others = $current
    $others = $others -replace "$entryRegex\s*&\s*", ''
    $others = $others -replace "\s*&\s*$entryRegex", ''
    $others = $others -replace $entryRegex, ''
    $others = $others.Trim()

    Write-Host ''
    if ($Uninstall) {
        if ($others -eq $current.Trim()) {
            Write-Host 'GitWrapper was not registered in cmd.exe AutoRun. Nothing to do.' -ForegroundColor Yellow
        }
        elseif ($others) {
            $key.SetValue('AutoRun', $others, $kind)
            Write-Host 'GitWrapper removed from cmd.exe AutoRun (other AutoRun commands kept).' -ForegroundColor Green
        }
        else {
            $key.DeleteValue('AutoRun')
            Write-Host 'GitWrapper removed from cmd.exe AutoRun (AutoRun value deleted).' -ForegroundColor Green
        }
    }
    else {
        if (-not (Test-Path -LiteralPath $initScript)) {
            throw "Cannot find $initScript"
        }
        $new = if ($others) { "$entry & $others" } else { $entry }
        $key.SetValue('AutoRun', $new, $kind)
        Write-Host 'GitWrapper registered in cmd.exe AutoRun.' -ForegroundColor Green
        if ($others) {
            Write-Host 'Your existing AutoRun command was kept and still runs after GitWrapper.'
        }
        if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
            Write-Warning ('git was not found on PATH. Install Git for Windows and choose ' +
                '"Git from the command line and also from 3rd-party software".')
        }
    }

    Write-Host ''
    Write-Host "Registry key : HKEY_CURRENT_USER\$subKey"
    if ($key.GetValueNames() -contains 'AutoRun') {
        Write-Host ("AutoRun      : " + $key.GetValue('AutoRun', '',
            [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames))
    }
    else {
        Write-Host 'AutoRun      : (not set)'
    }
}
finally {
    $key.Close()
}
