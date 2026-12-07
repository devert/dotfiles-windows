#Requires -Version 7.0

# Installs the font files (.ttf, .otf and .ttc) in the files folder next to this script, and in
# its subfolders, for the current user.
# Needs no administrator rights. Safe to run again. Do not run as administrator.

$ErrorActionPreference = 'Stop'

$fontDirectory = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
$sourceDirectory = Join-Path $PSScriptRoot 'files'
$registryPath = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'

Add-Type -Namespace Dotfiles -Name Fonts -MemberDefinition @'
[DllImport("gdi32.dll", CharSet = CharSet.Unicode)]
public static extern int AddFontResource(string path);

[DllImport("user32.dll", CharSet = CharSet.Unicode)]
public static extern IntPtr SendMessageTimeout(IntPtr window, uint message, UIntPtr wParam, IntPtr lParam, uint flags, uint timeout, out UIntPtr result);
'@

New-Item -ItemType Directory -Path $sourceDirectory -Force | Out-Null
$files = Get-ChildItem -Path $sourceDirectory -File -Recurse | Where-Object Extension -In '.ttf', '.otf', '.ttc'
if (-not $files) {
    Write-Host "No font files found in $sourceDirectory. Add .ttf, .otf or .ttc files and run this again."
    return
}

New-Item -ItemType Directory -Path $fontDirectory -Force | Out-Null
if (-not (Test-Path $registryPath)) {
    New-Item -Path $registryPath -Force | Out-Null
}

$installed = 0
foreach ($file in $files) {
    $target = Join-Path $fontDirectory $file.Name

    if ((Test-Path $target) -and (Get-FileHash $target).Hash -eq (Get-FileHash $file.FullName).Hash) {
        Write-Host "$($file.Name) is already installed."
        continue
    }

    Copy-Item -LiteralPath $file.FullName -Destination $target -Force

    # Windows lists a font by name and type. The file name is close enough for it to find the file.
    $type = $file.Extension -eq '.otf' ? 'OpenType' : 'TrueType'
    New-ItemProperty -Path $registryPath -Name "$($file.BaseName) ($type)" -Value $target -PropertyType String -Force | Out-Null

    # Makes the font available to the current session without signing out.
    [Dotfiles.Fonts]::AddFontResource($target) | Out-Null
    Write-Host "Installed $($file.Name)."
    $installed++
}

if ($installed -gt 0) {
    # Tell running programs that the fonts changed (WM_FONTCHANGE to all windows).
    $result = [UIntPtr]::Zero
    [Dotfiles.Fonts]::SendMessageTimeout([IntPtr]0xFFFF, 0x1D, [UIntPtr]::Zero, [IntPtr]::Zero, 0x2, 1000, [ref]$result) | Out-Null
}

Write-Host "Done. $installed installed, $($files.Count - $installed) already present."
