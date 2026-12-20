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

# Each name is both the Scoop package and the command it provides.
$tools = 'eza', 'fzf', 'starship', 'zoxide'

foreach ($tool in $tools) {
    if (Get-Command $tool -ErrorAction SilentlyContinue) {
        Write-Host "$tool is already installed."
        continue
    }

    scoop install $tool
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "$tool did not install. See the messages above."
    }
}
