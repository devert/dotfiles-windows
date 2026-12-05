#Requires -Version 7.0

# Symlinks the VS Code user settings in this folder to where VS Code reads them from.
# Creating a symlink requires Developer Mode (or an administrator terminal).

[CmdletBinding()]
param(
    [string]$Destination = (Join-Path $env:APPDATA 'Code\User\settings.json')
)

$ErrorActionPreference = 'Stop'

$source = Join-Path $PSScriptRoot 'settings.json'
if (-not (Test-Path -LiteralPath $source)) {
    throw "File not found: $source"
}

$existing = Get-Item -LiteralPath $Destination -Force -ErrorAction SilentlyContinue
if ($existing -and $existing.LinkType -eq 'SymbolicLink' -and $existing.Target -eq $source) {
    Write-Host "Already linked: $Destination -> $source"
    return
}

# The folder does not exist until VS Code has run once.
New-Item -ItemType Directory -Path (Split-Path $Destination) -Force | Out-Null

# Keep whatever is there now, under a name that cannot collide with an earlier backup.
$backup = $null
if ($existing) {
    $backup = "$Destination.$(Get-Date -Format 'yyyyMMdd-HHmmss').bak"
    Move-Item -LiteralPath $Destination -Destination $backup
}

try {
    New-Item -ItemType SymbolicLink -Path $Destination -Target $source | Out-Null
}
catch {
    if ($backup) {
        Move-Item -LiteralPath $backup -Destination $Destination
    }
    throw "Could not create the symlink. Turn on Developer Mode in Windows Settings (search for 'Developer Mode'), then run this script again. $_"
}

if ($backup) {
    Write-Host "Previous file saved to $backup"
}
Write-Host "Linked: $Destination -> $source"
