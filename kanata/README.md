# Kanata

Key remappings for [kanata](https://github.com/jtroo/kanata), defined in [`kanata.kbd`](kanata.kbd). To install, see the [main README](../README.md#remap-keys-with-kanata).

## Keys

| Keys | Action |
| --- | --- |
| Tap Caps Lock | Esc |
| Hold Caps Lock | Hyper (Ctrl+Shift+Alt+Win) |
| Hyper + Space | Raycast |
| Hyper + T | Windows Terminal |
| Hyper + B | Chrome |
| Hyper + C | VS Code |
| Hyper + G | Game mode (Raycast) |
| Hyper + H, J, K, L | Left, Down, Up, Right arrow |
| Left Alt + Q | Close window (Alt+F4) |
| Left Alt + W | Close tab or document (Ctrl+W) |
| Left Alt + M | Minimize window (Alt+Space, then N) |

## Sequences

Hold Caps Lock, tap O (open), release Caps Lock, then type a category and an app (or just C for Claude or P for Plex), with no more than a second between keys.

| Keys | Action |
| --- | --- |
| Hyper + O, then C | Claude |
| Hyper + O, then P | Plex |
| Hyper + O, then B, C | Chrome |
| Hyper + O, then B, E | Edge |
| Hyper + O, then B, F | Firefox |

Sequences need no Raycast hotkeys. They start the program directly, so a browser that is already open gets a new window or tab.

## Window management

Hold Caps Lock, tap W (window), then press the key within a second. Caps Lock can stay held or be released.

| Keys | Action |
| --- | --- |
| Hyper + W, then H | Left half |
| Hyper + W, then J | Snap down (Win+Down) |
| Hyper + W, then K | Snap up (Win+Up) |
| Hyper + W, then L | Right half |
| Hyper + W, then F | Maximize |

H, J, K and L send Windows Snap shortcuts. Maximize sends Alt+Space then X, which needs an app with the standard window menu and an English system. To add one, add an alias for the key combination and a line to the `window` layer. List the key in `defsrc` if it is not there.

## Raycast hotkeys

Raycast opens the apps and runs commands, using hotkeys that you set in its settings: hold Caps Lock and press the key while Raycast records. A new hotkey needs no change to the kanata config, but O, W, H, J, K and L are taken. The dotfiles do not store these hotkeys.

## Running programs

The config sets `danger-enable-cmd`, so it can run programs. Check changes to it before you load them.

## Change the config

- **Add a kanata action to a Hyper key:** list the key in `defsrc`, add an alias for it, then add the key and alias to the `hyper` layer.
- **Add a sequence:** add its keys under `defseq` and, under the same name in `defvirtualkeys`, the program it starts.
- **Apply changes:** check the file with the command below, then choose **Reload config** from kanata's tray icon. Kanata notifies you about the reload. Error notifications are off, so run the check to see why a reload failed.

```powershell
& "$HOME\scoop\apps\kanata\current\kanata_windows_tty_winIOv2_cmd_allowed_x64.exe" --cfg "$HOME\.dotfiles\kanata\kanata.kbd" --check
```

## Quit kanata

Choose to quit from the tray icon, or hold the physical Left Ctrl + Space + Esc.

Some anti-cheat systems object to key remappers, so quit kanata before you play those games.
