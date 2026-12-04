#Requires -Version 7.0

# Installs kanata with Scoop and starts it at sign-in with the config in this folder.
# Safe to run again. Do not run as administrator.

$ErrorActionPreference = 'Stop'

if (-not (Get-Command scoop -ErrorAction SilentlyContinue)) {
    throw 'Scoop is not installed. Run scoop\install.ps1 first.'
}

# The config runs programs, which needs this build. The winget package does not include it.
$exeName = 'kanata_windows_gui_winIOv2_cmd_allowed_x64.exe'
$exe = Join-Path (Split-Path (Get-Command scoop).Source -Parent | Split-Path -Parent) "apps\kanata\current\$exeName"

if (-not (Test-Path -LiteralPath $exe)) {
    if (-not (scoop bucket list | Where-Object Name -EQ 'extras')) {
        scoop bucket add extras
    }
    scoop install extras/kanata
    if (-not (Test-Path -LiteralPath $exe)) {
        throw 'kanata did not install. See the messages above.'
    }
}

$config = Join-Path $PSScriptRoot 'kanata.kbd'
$shortcutPath = Join-Path ([Environment]::GetFolderPath('Startup')) 'Kanata.lnk'

$shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcutPath)
$shortcut.TargetPath = $exe
$shortcut.Arguments = "--cfg `"$config`""
$shortcut.WorkingDirectory = $PSScriptRoot
$shortcut.Save()
Write-Host "Kanata starts at sign-in: $shortcutPath"

# Start it now, unless it is already running.
if (Get-Process -Name 'kanata*' -ErrorAction SilentlyContinue) {
    Write-Host 'Kanata is already running. Quit it from the tray and start it again to load changes.'
}
else {
    # Start through Explorer. Kanata attaches to the console of the process that starts it,
    # so started from here it would stop when this terminal closes.
    Start-Process -FilePath explorer.exe -ArgumentList "`"$shortcutPath`""
}
