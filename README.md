# Windows Dotfiles

Setup, software installation and dotfiles for a Windows 11 gaming machine.

Run all commands in PowerShell from Windows Terminal, which Windows 11 includes. Do not run PowerShell as administrator. If an installer asks for permission, approve the prompt.

## Update Windows

1. Open **Settings > Windows Update** and install all updates. Restart until no updates remain.
2. Install the latest driver for your graphics card from [NVIDIA](https://www.nvidia.com/en-us/drivers/), [AMD](https://www.amd.com/en/support/download/drivers.html) or [Intel](https://www.intel.com/content/www/us/en/download-center/home.html).
3. Open **Microsoft Store > Downloads** and update all apps. This step updates [WinGet](https://learn.microsoft.com/en-us/windows/package-manager/winget/), the Windows package manager.

## Install Git

```powershell
winget install --id Git.Git --exact --source winget
```

Close the terminal and open it again, so that it can find the `git` command.

## Clone the dotfiles project

[Generate SSH Key](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent?platform=windows) and add it to GitHub [profile](https://github.com/settings/keys).

Then clone this repo.

```powershell
git clone git@github.com:devert/dotfiles-windows "$HOME\.dotfiles"
cd "$HOME\.dotfiles"
```

## Install Scoop

[Scoop](https://scoop.sh/) is a package manager for command-line tools. It installs them in your user folder.

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
```

## Install PowerShell 7

Windows 11 includes an older version, Windows PowerShell 5.1.

```powershell
winget install --id Microsoft.PowerShell --exact --source winget
```

Restart Windows Terminal. Press `Ctrl+,` to open its settings. Select **Startup** and set **Default profile** to **PowerShell**.
