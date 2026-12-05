#Requires -Version 7.0

# Stops Ctrl+Shift+Alt+Win on its own from opening Microsoft 365 Copilot. Windows reads those
# four keys, which kanata sends as Hyper, as the Office key. Applies to the current user.
# Safe to run again. Do not run as administrator.

$ErrorActionPreference = 'Stop'

# The Office key opens an ms-officeapp: link. Point that link at a program that does nothing.
$key = 'HKCU:\Software\Classes\ms-officeapp\Shell\Open\Command'
if (-not (Test-Path -LiteralPath $key)) {
    New-Item -Path $key -Force | Out-Null
}
Set-ItemProperty -LiteralPath $key -Name '(default)' -Value 'rundll32'

Write-Host 'The Office key no longer opens Microsoft 365 Copilot.'
