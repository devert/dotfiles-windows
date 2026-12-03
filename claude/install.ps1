#Requires -Version 7.0

# Installs Claude Desktop, then links the Claude Code settings. Safe to run again.
# Linking requires Developer Mode. Do not run as administrator.

$ErrorActionPreference = 'Stop'

# winget list exits with a nonzero code when the package is not installed.
winget list --id Anthropic.Claude --exact | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host 'Claude Desktop is already installed.'
}
else {
    winget install --id Anthropic.Claude --exact --source winget
    if ($LASTEXITCODE -ne 0) {
        throw 'Claude Desktop did not install. See the messages above.'
    }
}

& (Join-Path $PSScriptRoot 'link-settings.ps1')
