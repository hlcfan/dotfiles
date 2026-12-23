# macOS shortcuts on Omarchy

These files give Hyprland, Ghostty, Firefox, Chrome, and Chromium the macOS Command and Option shortcuts. The Alt key beside the space bar is Command, which Linux calls Super. The Windows key is Option, which Linux calls Alt.

I last tested them on 2026-12-23 with Hyprland 0.57.2, Ghostty 1.4.0, Firefox 162, and Chrome and Chromium 159.

## Install

1. Run `./install.sh` from this folder. The script links each file into place and adds one line to both `hyprland.lua` and the Ghostty `config`. If it replaces a file with different contents, it keeps a copy that ends in `.bak.<date>`.
2. Run `hyprctl reload`, then `hyprctl configerrors`. The second command prints nothing when the config is valid.
3. Run `omarchy restart terminal` to reload Ghostty.
4. Restart Firefox.

## Files

| File | Linked from | What it does |
| --- | --- | --- |
| `hypr/macos.lua` | `~/.config/hypr/` | Swaps Alt and Super, moves the Omarchy shortcuts that used Command, and translates keys for Chrome and Chromium |
| `ghostty/macos-keybindings` | `~/.config/ghostty/` | Defines the Command shortcuts in Ghostty |
| `firefox/user.js` | The Firefox profile | Sets `ui.key.accelKey` to 91, which makes Command the main shortcut key |
| `firefox/customKeys.json` | The Firefox profile | Moves tab switching to Command and a number, and keeps zoom on Ctrl |
| `gtk-3.0/gtk.css` | `~/.config/gtk-3.0/` | Adds Command and Option text movement to Firefox and other GTK 3 apps |

## Omarchy shortcuts that moved

| Action | Old | New |
| --- | --- | --- |
| Switch to workspace 1 to 10 | Super+number | Alt+number |
| Focus a window | Super+arrow | Super+Ctrl+Alt+arrow |
| Swap windows | Super+Shift+arrow | Super+Ctrl+Alt+Shift+arrow |
| Next workspace | Super+Tab | Alt+Right or Super+Ctrl+Alt+Tab |
| Previous workspace | Super+Shift+Tab | Alt+Left or Super+Ctrl+Alt+Shift+Tab |
| Close, float, full screen, pop out | Super+W, T, F, O | Super+Ctrl+Shift+W, T, F, O |
| Workspace layout, scratchpad, last notification | Super+L, S, comma | Super+Ctrl+Shift+L, S, comma |
| Activity, editor, maps | Super+Shift+T, N, S | Super+Shift+Alt+T, N, S |

Super+Tab now switches windows. Super+Q still closes the window, and Super+0 still opens workspace 10.

Two shortcuts are additions. Alt+Shift+number moves the window to that workspace and follows it, like Super+Shift+number. Alt+C opens the clipboard manager, like Super+Ctrl+V.

In this section, Alt is the Windows key and Super is the key beside the space bar.

## How each app gets its shortcuts

Ghostty and Firefox receive the real Command keys and handle them. Chrome and Chromium hardcode Ctrl on Linux, so `macos.lua` sends them the matching Ctrl shortcut while one of them has focus.

Every other app gets only Command+C, V, X, and A, which Omarchy already translates to Ctrl. To send an app the real keys instead, set up its own Command shortcuts first. Then add its window class to `native_apps` in `macos.lua`.

Firefox, Chrome, and Chromium accept only Ctrl+click for opening a link in a new tab. `macos.lua` turns Command+click into Ctrl+click in all three. Command+drag still moves the window, once the pointer has moved 10 pixels.

## Known limits

- Omarchy keeps Command+K, J, G, M, I, 0, plus, and minus, so apps never see them.
- Apps never see Alt+number, Alt+Shift+number, Alt+C, Alt+Left, or Alt+Right. To move by word, press Ctrl+Left or Ctrl+Right. In tmux, those Alt keys no longer switch windows.
- Most Ctrl shortcuts in Firefox stop working. Ctrl+Tab and zoom still work.
- A website that has its own Ctrl shortcuts, such as Ctrl+B for bold, may ignore Command in Firefox.
- `macos.lua` sets `kb_options`, which replaces the value in `input.lua`. Change both if you change one.
- If you edit shortcuts in `about:keyboard`, Firefox may replace the link to `customKeys.json` with a regular file. Copy that file back here to keep the change.

## Uninstall

1. Remove `require("hypr.macos")` from `~/.config/hypr/hyprland.lua` and run `hyprctl reload`.
2. Remove `config-file = ?macos-keybindings` from `~/.config/ghostty/config` and run `omarchy restart terminal`.
3. Close Firefox and delete `user.js` and `customKeys.json` from its profile folder.
4. Open Firefox, reset `ui.key.accelKey` in `about:config`, and restart Firefox.
5. Delete `~/.config/gtk-3.0/gtk.css`.
