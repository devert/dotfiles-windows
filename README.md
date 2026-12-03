# Windows Dotfiles

Setup, software installation and dotfiles for a Windows 11 gaming machine.

Run all commands in PowerShell from Windows Terminal, which Windows 11 includes. Do not run PowerShell as administrator. If an installer asks for permission, approve the prompt.

## Update Windows

1. Open **Settings > Windows Update** and install all updates. Restart until no updates remain.
2. Install the latest driver for your graphics card from [NVIDIA](https://www.nvidia.com/en-us/drivers/), [AMD](https://www.amd.com/en/support/download/drivers.html) or [Intel](https://www.intel.com/content/www/us/en/download-center/home.html).
3. Open **Microsoft Store > Downloads** and update all apps. This step updates [WinGet](https://learn.microsoft.com/en-us/windows/package-manager/winget/), the Windows package manager.

## Install PowerShell 7

Install this first. The remaining steps and the scripts in this repo need PowerShell 7, and Windows 11 includes only the older Windows PowerShell 5.1.

```powershell
winget install --id Microsoft.PowerShell --exact --source winget
```

Restart Windows Terminal. Press `Ctrl+,` to open its settings. Select **Startup**, set **Default profile** to **PowerShell** and save. Then open a new tab.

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

The script installs Scoop, then [zoxide](https://github.com/ajeetdsouza/zoxide), which the PowerShell profile uses. The first command makes sure PowerShell can run local scripts.

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

```powershell
& "$HOME\.dotfiles\scoop\install.ps1"
```

## Link the PowerShell profile and config

Turn on Developer Mode (search for **Developer Mode** in Windows Settings), which lets you create symlinks without administrator rights. Then run the script.

```powershell
& "$HOME\.dotfiles\powershell\link-profile.ps1"
```

The script links the profile and `powershell.config.json`. An existing file is renamed to a `.bak` file next to it. Restart the terminal to load the linked files.

## Link the Git config

With Developer Mode still on, run the script.

```powershell
& "$HOME\.dotfiles\git\link-gitconfig.ps1"
```

An existing `.gitconfig` is renamed to a `.bak` file next to it.

## Install Claude

With Developer Mode still on, run the script. It installs Claude Desktop, then links the Claude Code settings.

```powershell
& "$HOME\.dotfiles\claude\install.ps1"
```

An existing `settings.json` is renamed to a `.bak` file next to it.
