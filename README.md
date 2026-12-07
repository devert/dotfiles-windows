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

## Install 1Password

```powershell
winget install --id AgileBits.1Password --exact --source winget
```

Open 1Password and sign in.

## Install Git

```powershell
winget install --id Git.Git --exact --source winget
```

Close the terminal and open it again, so that it can find the `git` command.

## Clone the dotfiles project

[Generate SSH Key](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent?platform=windows) and add it to GitHub [profile](https://github.com/settings/keys).

### Save the SSH key passphrase

The Windows SSH agent remembers your key, so you don't have to enter the passphrase for each push or pull.

Open PowerShell as administrator (this step is the exception) and start the agent.

```powershell
Set-Service ssh-agent -StartupType Automatic
```

```powershell
Start-Service ssh-agent
```

Close that window. In a normal terminal, add your key and enter the passphrase. Change the path if you gave the key another name.

```powershell
ssh-add "$HOME\.ssh\id_ed25519"
```

Git uses the agent once you [link the Git config](#link-the-git-config) after cloning, which points Git to the Windows version of SSH. The clone itself still asks for the passphrase.

### Clone the repo

```powershell
git clone git@github.com:devert/dotfiles-windows "$HOME\.dotfiles"
cd "$HOME\.dotfiles"
```

### Link the Git config

Turn on Developer Mode (search for **Developer Mode** in Windows Settings), which lets you create symlinks without administrator rights. Then run the script.

```powershell
& "$HOME\.dotfiles\git\link-gitconfig.ps1"
```

An existing `.gitconfig` is renamed to a `.bak` file next to it.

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

With Developer Mode still on, run the script.

```powershell
& "$HOME\.dotfiles\powershell\link-profile.ps1"
```

The script links the profile and `powershell.config.json`. An existing file is renamed to a `.bak` file next to it. Restart the terminal to load the linked files.

## Install apps with WinGet

The script installs apps with winget. The list is at the top of [`winget/install.ps1`](winget/install.ps1). Approve any installer prompts.

```powershell
& "$HOME\.dotfiles\winget\install.ps1"
```

## Speed up key repeat

The script sets a 150 ms delay and a repeat every 15 ms, which is faster than Windows Settings allows. It uses the timing behind Filter Keys.

```powershell
& "$HOME\.dotfiles\windows\key-repeat.ps1"
```

To change the timing, edit the two values at the top of [`windows/key-repeat.ps1`](windows/key-repeat.ps1) and run it again. To go back to the ordinary Windows repeat, turn off **Filter keys** in **Settings > Accessibility > Keyboard**.

## Remap keys with kanata

[Kanata](https://github.com/jtroo/kanata) remaps keys. The script installs it with Scoop and starts it at sign-in.

```powershell
& "$HOME\.dotfiles\kanata\install.ps1"
```

See the [kanata README](kanata/README.md) for the key mappings and how to change them.

## Stop Hyper from opening Copilot

Windows reads Ctrl+Shift+Alt+Win, which kanata sends as Hyper, as the Office key. Pressed on their own, those keys open Microsoft 365 Copilot. The script turns that off.

```powershell
& "$HOME\.dotfiles\windows\disable-office-key.ps1"
```

To undo it, delete the registry key that the script adds.

```powershell
Remove-Item -LiteralPath 'HKCU:\Software\Classes\ms-officeapp\Shell' -Recurse
```

## Link the VS Code settings and keybindings

With Developer Mode still on, run the script. It links `settings.json` and `keybindings.json`.

```powershell
& "$HOME\.dotfiles\vscode\link-settings.ps1"
```

An existing `settings.json` or `keybindings.json` is renamed to a `.bak` file next to it.

## Link the Claude Code settings

With Developer Mode still on, run the script.

```powershell
& "$HOME\.dotfiles\claude\link-settings.ps1"
```

An existing `settings.json` is renamed to a `.bak` file next to it.

## Install fonts

Put the font files (`.ttf`, `.otf` or `.ttc`) in the `fonts\files` folder or any subfolder of it (the script creates `files` on first run), then run the script. Git ignores that folder, so the font files are never committed. The script installs them for your user only, so it needs no administrator rights. Programs that are already open may need a restart to show the new fonts.

```powershell
& "$HOME\.dotfiles\fonts\install.ps1"
```
