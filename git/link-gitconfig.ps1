#Requires -Version 7.0

# Symlinks the Git config in this folder to your home folder, where Git reads it from.
# Creating a symlink requires Developer Mode (or an administrator terminal).

[CmdletBinding()]
param(
    [string]$Destination = (Join-Path $HOME '.gitconfig')
)

$ErrorActionPreference = 'Stop'

$source = Join-Path $PSScriptRoot '.gitconfig'
if (-not (Test-Path -LiteralPath $source)) {
    throw "File not found: $source"
}

$existing = Get-Item -LiteralPath $Destination -Force -ErrorAction SilentlyContinue
if ($existing -and $existing.LinkType -eq 'SymbolicLink' -and $existing.Target -eq $source) {
    Write-Host "Already linked: $Destination -> $source"
    return
}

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
