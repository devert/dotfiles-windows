#Requires -Version 7.0

# Installs Scoop, then the command-line tools these dotfiles use. Safe to run again.
# Do not run as administrator.

$ErrorActionPreference = 'Stop'

if (Get-Command scoop -ErrorAction SilentlyContinue) {
    Write-Host 'Scoop is already installed.'
}
else {
    Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
    if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
        throw 'Scoop did not install. See the messages above.'
    }
}

if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Write-Host 'zoxide is already installed.'
}
else {
    scoop install zoxide
    if (-not (Get-Command zoxide -ErrorAction SilentlyContinue)) {
        throw 'zoxide did not install. See the messages above.'
    }
}
