#Requires -Version 7.0

# Symlinks the VS Code user settings and keybindings in this folder to where VS Code reads them from.
# Creating a symlink requires Developer Mode (or an administrator terminal).

[CmdletBinding()]
param(
    [string]$DestinationFolder = (Join-Path $env:APPDATA 'Code\User')
)

$ErrorActionPreference = 'Stop'

# The folder does not exist until VS Code has run once.
New-Item -ItemType Directory -Path $DestinationFolder -Force | Out-Null

foreach ($name in 'settings.json', 'keybindings.json') {
    $source = Join-Path $PSScriptRoot $name
    $destination = Join-Path $DestinationFolder $name

    if (-not (Test-Path -LiteralPath $source)) {
        throw "File not found: $source"
    }

    $existing = Get-Item -LiteralPath $destination -Force -ErrorAction SilentlyContinue
    if ($existing -and $existing.LinkType -eq 'SymbolicLink' -and $existing.Target -eq $source) {
        Write-Host "Already linked: $destination -> $source"
        continue
    }

    # Keep whatever is there now, under a name that cannot collide with an earlier backup.
    $backup = $null
    if ($existing) {
        $backup = "$destination.$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
        Move-Item -LiteralPath $destination -Destination $backup
    }

    try {
        New-Item -ItemType SymbolicLink -Path $destination -Target $source | Out-Null
    }
    catch {
        if ($backup) {
            Move-Item -LiteralPath $backup -Destination $destination
        }
        throw "Could not create the symlink. Turn on Developer Mode in Windows Settings (search for 'Developer Mode'), then run this script again. $_"
    }

    if ($backup) {
        Write-Host "Previous file saved to $backup"
    }
    Write-Host "Linked: $destination -> $source"
}
