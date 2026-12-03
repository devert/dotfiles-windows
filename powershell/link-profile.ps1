#Requires -Version 7.0

# Symlinks the PowerShell profile and config in this folder to where PowerShell loads them from.
# Creating a symlink requires Developer Mode (or an administrator terminal).

[CmdletBinding()]
param(
    # $PROFILE follows a redirected Documents folder, such as one in OneDrive.
    [string]$DestinationFolder = (Split-Path $PROFILE.CurrentUserCurrentHost)
)

$ErrorActionPreference = 'Stop'

$files = 'Microsoft.PowerShell_profile.ps1', 'powershell.config.json'

New-Item -ItemType Directory -Path $DestinationFolder -Force | Out-Null

foreach ($name in $files) {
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
