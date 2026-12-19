#Requires -Version 7.0

# Installs applications with winget. Safe to run again. Do not run as administrator.

$ErrorActionPreference = 'Stop'

# Keep in alphabetical order by app name, not by the publisher in the package ID.
$packages = @(
    '7zip.7zip'
    'Amazon.Games'
    'Brave.Brave'
    'Google.Chrome'
    'Anthropic.Claude'
    'ElectronicArts.EADesktop'
    'EpicGames.EpicGamesLauncher'
    'Mozilla.Firefox'
    'GOG.Galaxy'
    '9WZDNCRFJ3TJ' # Netflix (Microsoft Store)
    'XP8CLZL93F5Z4P' # NVIDIA App (Microsoft Store)
    'Playnite.Playnite'
    'Plex.Plex'
    '9PFXXSHC64H3' # Raycast (Microsoft Store)
    'RockstarGames.Launcher'
    'Valve.Steam'
    '9N1SV6841F0B' # Tubi (Microsoft Store)
    'Ubisoft.Connect'
    'Microsoft.VisualStudioCode'
    'VideoLAN.VLC'
)

# Carry on after a failure, so that one package does not block the rest.
$failed = @()
foreach ($id in $packages) {
    # winget list exits with a nonzero code when the package is not installed.
    winget list --id $id --exact | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "$id is already installed."
        continue
    }

    # Microsoft Store IDs have no dot. winget repository IDs always do.
    $source = $id.Contains('.') ? 'winget' : 'msstore'
    winget install --id $id --exact --source $source
    if ($LASTEXITCODE -ne 0) {
        $failed += $id
    }
}

if ($failed) {
    throw "These did not install: $($failed -join ', '). See the messages above."
}
