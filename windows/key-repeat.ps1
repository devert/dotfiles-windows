#Requires -Version 7.0

# Sets a faster key repeat than Windows Settings offers, using the timing behind Filter Keys.
# Applies right away, for the current user. Do not run as administrator.
# Safe to run again. To tweak the timing, change the two values below and rerun.

$ErrorActionPreference = 'Stop'

$delayMs = 150 # How long a key is held before it starts repeating.
$repeatMs = 15 # Time between repeats.

Add-Type -Namespace Dotfiles -Name Keyboard -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)]
public struct FILTERKEYS
{
    public uint cbSize;
    public uint dwFlags;
    public uint iWaitMSec;
    public uint iDelayMSec;
    public uint iRepeatMSec;
    public uint iBounceMSec;
}

[DllImport("user32.dll", SetLastError = true)]
public static extern bool SystemParametersInfo(uint action, uint param, ref FILTERKEYS value, uint winIni);
'@

$filterKeys = [Dotfiles.Keyboard+FILTERKEYS]::new()
$filterKeys.cbSize = [System.Runtime.InteropServices.Marshal]::SizeOf($filterKeys)
# On (0x1) and available (0x2). The keyboard shortcut flag is left out, so that holding
# Right Shift in a game cannot toggle Filter Keys or open its prompt.
$filterKeys.dwFlags = 0x3
# The wait and bounce times stay at 0, so key presses are not delayed.
$filterKeys.iDelayMSec = $delayMs
$filterKeys.iRepeatMSec = $repeatMs

# 0x33 sets Filter Keys. 0x3 saves the setting and tells running programs.
if (-not [Dotfiles.Keyboard]::SystemParametersInfo(0x33, $filterKeys.cbSize, [ref]$filterKeys, 0x3)) {
    throw "Could not set the key repeat. Windows error $([System.Runtime.InteropServices.Marshal]::GetLastPInvokeError())."
}

Write-Host "Key repeat: $delayMs ms delay, then every $repeatMs ms."
