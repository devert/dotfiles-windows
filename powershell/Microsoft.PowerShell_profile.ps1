Invoke-Expression (& { (zoxide init powershell | Out-String) })

# Color folder names in listings without the default blue background.
$PSStyle.FileInfo.Directory = "`e[34;1m"
