Invoke-Expression (& { (zoxide init powershell | Out-String) })

# Use the repo path: $PSScriptRoot is the folder of the profile symlink, not of this file.
. "$HOME\.dotfiles\powershell\aliases.ps1"

# Color folder names in listings without the default blue background.
$PSStyle.FileInfo.Directory = "`e[34;1m"
