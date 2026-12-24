# Returns a file holding a tool's setup script, so the tool does not have to generate it at every
# start. The file name includes the program's timestamp, so an update creates a new file.
function Get-CachedInit([string]$Name, [scriptblock]$Generate) {
    $exe = @(Get-Command $Name -CommandType Application -ErrorAction Stop)[0].Source

    # A Scoop shim stays the same across updates, so check the program it points to.
    $shim = [IO.Path]::ChangeExtension($exe, '.shim')
    if ((Test-Path -LiteralPath $shim) -and (Get-Content -LiteralPath $shim -Raw) -match 'path = "([^"]+)"') {
        $exe = $Matches[1]
    }

    $folder = "$env:LOCALAPPDATA\powershell-init-cache"
    $file = "$folder\$Name-$((Get-Item -LiteralPath $exe).LastWriteTimeUtc.Ticks).ps1"
    if (-not (Test-Path -LiteralPath $file)) {
        New-Item -ItemType Directory -Path $folder -Force | Out-Null
        Remove-Item "$folder\$Name-*.ps1"
        & $Generate | Set-Content -LiteralPath $file
    }
    $file
}

# Starship draws the prompt. It must load before zoxide, which wraps the prompt to track folders.
. (Get-CachedInit starship { starship init powershell --print-full-init })
. (Get-CachedInit zoxide { zoxide init powershell })

# Use the repo path: $PSScriptRoot is the folder of the profile symlink, not of this file.
. "$HOME\.dotfiles\powershell\aliases.ps1"

# Without UTF-8, a prompt redrawn by a key handler (such as Ctrl+R) shows ? for its symbols.
[Console]::OutputEncoding = [Text.Encoding]::UTF8

# fzf prompt, Monokai Pro colors and layout.
$env:FZF_DEFAULT_OPTS = @'
--prompt='❯ '
--color=fg:-1,fg+:-1,bg:-1,bg+:#373539
--color=hl:#78dce8,hl+:#ff6188,info:#727072,marker:#fc9867
--color=prompt:#a9dc76,spinner:#fc9867,pointer:#ff6188,header:#727072
--color=border:#727072,label:#fcfcfa,query:#fcfcfa
--info=right
--height=~40%
'@

# How long fzf waits after Esc, in milliseconds, to see if more of a key sequence follows.
$env:ESCDELAY = 10

# Ctrl+R searches command history with fzf, starting from what is already typed.
Set-PSReadLineKeyHandler -Chord Ctrl+r -BriefDescription FzfHistory -ScriptBlock {
    $line = $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)

    # Newest first, without repeats.
    $history = [string[]][Microsoft.PowerShell.PSConsoleReadLine]::GetHistoryItems().CommandLine
    [array]::Reverse($history)
    $seen = [Collections.Generic.HashSet[string]]::new()
    $history = $history.Where({ $seen.Add($_) })

    # Separate entries with NUL so that multiline commands stay in one piece.
    # Start fzf as a process: piped to from a key handler, it ignores --height in Rex.
    $info = [Diagnostics.ProcessStartInfo]::new((Get-Command fzf -CommandType Application)[0].Source)
    '--read0', '--scheme=history', '--height=40%', '--reverse', "--query=$line" |
        ForEach-Object { $info.ArgumentList.Add($_) }
    $info.RedirectStandardInput = $info.RedirectStandardOutput = $true
    $info.StandardInputEncoding = $info.StandardOutputEncoding = [Text.UTF8Encoding]::new($false)

    # Draw the list over the input line, so that only one prompt symbol shows.
    [Console]::SetCursorPosition(0, [Console]::CursorTop)
    $fzf = [Diagnostics.Process]::Start($info)
    $fzf.StandardInput.Write($history -join "`0")
    $fzf.StandardInput.Close()
    $selected = $fzf.StandardOutput.ReadToEnd()
    $fzf.WaitForExit()

    # fzf scrolls the screen when the prompt is near the bottom, so find the prompt again from
    # where fzf left the cursor. The Starship prompt starts two rows above the input line.
    [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt($null, [Math]::Max(0, [Console]::CursorTop - 2))
    if ($selected) {
        [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
        [Microsoft.PowerShell.PSConsoleReadLine]::Insert($selected.TrimEnd())
    }
}

# Ctrl+K clears the screen and scrollback like `clear`, keeping what is already typed.
Set-PSReadLineKeyHandler -Chord Ctrl+k -BriefDescription ClearHost -ScriptBlock {
    Clear-Host
    # Redraw the prompt and input on the first row.
    [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt($null, 0)
}

# Color folder names in listings without the default blue background.
$PSStyle.FileInfo.Directory = "`e[34;1m"
