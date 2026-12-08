# Shortcuts loaded by the PowerShell profile.
#
# Set-Alias can only give a command another name. A shortcut that passes
# arguments, such as a folder to go to, has to be a function.

# --- Folders ---

function df { Set-Location "$HOME\.dotfiles" }
# GetFolderPath finds these folders even when OneDrive has moved them.
function doc { Set-Location ([Environment]::GetFolderPath('MyDocuments')) }
function dt { Set-Location ([Environment]::GetFolderPath('Desktop')) }
function dl { Set-Location "$HOME\Downloads" }
function appdata { Set-Location "$HOME\AppData" }
function .. { Set-Location .. }
function ... { Set-Location ..\.. }
function .... { Set-Location ..\..\.. }
function ..... { Set-Location ..\..\..\.. }
# Make a folder, if it does not exist yet, and go into it.
function mkcd($path) { Set-Location -LiteralPath (New-Item -ItemType Directory -Path $path -Force).FullName }


# --- Shell ---

# Start a fresh PowerShell in the same folder and close the old one when it exits.
# A function that runs ". $PROFILE" would lose new functions when it returns.
function reload { pwsh -NoLogo; exit }

# Listings with eza, which scoop/install.ps1 installs.
# The built-in ls alias would win over the function, so remove it first.
Remove-Item Alias:ls -ErrorAction SilentlyContinue
function ls { eza --all --group-directories-first @args }
function lsa { eza --long --all --group-directories-first @args }
function lt { eza --tree --group-directories-first @args }

# Show what a command name runs.
Set-Alias -Name which -Value Get-Command


# --- Programs ---

# Open a folder in File Explorer, or a file in its default app.
function open($path = '.') { Invoke-Item $path }

Set-Alias -Name g -Value git
