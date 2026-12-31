# Mighty Mouse

Use your mouse from the keyboard in Omarchy. Press a shortcut and Mighty Mouse puts short labels on every button and link in the focused window: type a label to click it. When an app doesn't share its buttons, a lettered grid lets you click anywhere. Scroll mode finds each scrollable section of a page so you can pick which one to scroll, search mode finds buttons by name, pointer mode drives the real pointer with H J K L, and VIM mode selects text in browsers and edits in text editors with VIM keys.

![Mighty Mouse labels on an app](preview.png)

Built for Omarchy 4.6. It runs inside the Omarchy shell as a bar widget plus an overlay.

## Install

```bash
omarchy plugin add https://github.com/jledesma44/omarchy-mighty-mouse.git --enable
~/.config/omarchy/plugins/jledesma44.mighty-mouse/bin/setup
```

Run `setup` in a terminal: it may ask for your password to install packages. It:

1. Installs `python-gobject`, `at-spi2-core`, `jq` and `wl-clipboard` if they're missing, and `wlrctl` from the AUR (used to click and scroll).
2. Adds one line to `~/.config/hypr/bindings.lua` that loads the plugin's keybinds. The line skips loading if the plugin folder is gone, so removing the plugin can't break Hyprland. A backup of the file goes to `~/.local/state/mighty-mouse/`.
3. Turns on accessibility (AT-SPI), which is how apps tell Mighty Mouse where their buttons are.
4. Asks whether to add `--force-renderer-accessibility` to the flags files of Chrome, Chromium and Brave, so labels work inside web pages.
5. Enables the plugin and reloads Hyprland. If the reload reports a new config error, setup undoes everything it changed in this run.

Setup only adds its own exact lines and never rewrites anything else in those files. Edits go through `bin/edit-line`, which writes a staged copy and swaps it in, follows symlinks (so dotfiles managers keep working), and refuses to write if the file changed in the meantime.

Then close and reopen any apps that were already running, so they start sharing their buttons.

`setup --yes` skips the questions; `setup --no-browser-flags` leaves browser flags alone.

## Update

```bash
omarchy plugin update jledesma44.mighty-mouse --yes
omarchy restart shell
hyprctl reload
```

The last two matter: without them, the shell and the shortcuts can keep running the old version. The bar disappears for a moment; your windows stay open.

## Use it

| Shortcut | Mode |
|---|---|
| `Super` `;` | Labels on the focused window |
| `Super` `'` | Scroll mode |
| `Super` `.` | Search mode |
| `Super` `P` | Pointer mode |
| `Super` `N` | VIM mode |

Press another mode's shortcut to switch straight to it, or the same one again to close. `Esc` closes from any mode.

Switching to another app or workspace, or opening a new app, closes the mode too, so it never carries over. Pointing at or clicking another window in pointer mode keeps it open.

You can change every shortcut in the settings panel.

### Labels and grid

| Key | Action |
|---|---|
| Label letters | Click that item |
| `Ctrl` on the last letter | Open it in a new tab (middle-click) |
| `Tab` | Switch between labels and the grid |
| Grid letters, then `Q`–`C` | Pick a cell, then the part of it to click; `Space` clicks its centre |
| `Shift` with a click key | Right-click |
| `/` | Search the labelled items |
| `Backspace` | Go back a step |
| `Esc` | Close |

If an app shares nothing (a terminal, a game), the grid opens straight away.

With **Click Automatically** switched to **Focus Only** (settings, Clicking tab), typing a label only selects the item; `Space` or `Enter` clicks it, and `Ctrl` with either opens it in a new tab. `Y` copies the link to the clipboard and closes the mode.

### Scroll mode

Every scrollable section gets an outline and a number. Section 1, usually the whole page, is selected first.

| Key | Action |
|---|---|
| `J` / `K` | Scroll down / up |
| `H` / `L` | Scroll left / right |
| `D` / `U` | Bigger jump down / up |
| `G` / `g` | Bottom / top |
| `Tab` or `1`–`9` | Pick another section |
| `Esc`, `Enter` or `Space` | Done; the pointer goes back where it was |

### Search mode

Type part of a button's or link's name. `Tab` and `Shift` `Tab` move between matches, `Enter` clicks, `Ctrl` `Enter` opens in a new tab, `Shift` `Enter` right-clicks.

### Pointer mode

| Keys | Action |
|---|---|
| Hold `D` + `H` `J` `K` `L` | Move the pointer |
| Add `S` | Slower, for precise positioning |
| Add `F` | Faster |
| `V` | Left-click (`Ctrl` for middle-click) |
| `N` | Right-click |
| Hold `V` + `H` `J` `K` `L` | Select text (add `S` for slower, `F` for faster) |
| `Y` | Copy the selected text to the clipboard |
| Hold `C` + `J`/`K` | Scroll down / up |
| Hold `C` + `H`/`L` | Scroll left / right |
| `Esc`, `Enter` or `Super` `P` | Leave pointer mode |

To copy text, move the pointer to where it starts, hold `V` and move to the end, then press `Y`. A caption beside the text shows the start of what was copied, and the text is deselected. Browsers and other apps need accessibility on for that; of the terminals, it works in kitty, foot and Ghostty.

Pointer mode keeps the cursor visible while it's open, and closes itself if a menu or panel takes the keyboard.

### VIM mode

Works in browsers and text editors, and does something different in each.

**In a browser**, every piece of text on the page gets a label. Type one to place a cursor there.

| Keys | Action |
|---|---|
| `H` `J` `K` `L` | Move the cursor; the page scrolls when it reaches the edge |
| Hold `V` + `H` `J` `K` `L` | Select text |
| `Y` | Copy the selection and close |
| `Esc` | Close |

The page itself isn't clicked or changed. Browsers need accessibility on, as for labels.

**In a text editor** (VS Code, LibreOffice, Obsidian, Kate, gedit and others), it starts in normal mode. Terminals, and so Neovim, are left out.

| Keys | Action |
|---|---|
| `H` `J` `K` `L` | Move the cursor |
| `I` | Insert mode: type as usual. `Esc` goes back to normal |
| Hold `V` + `H` `J` `K` `L` | Select text |
| `Shift` `V`, then `J` / `K` | Select whole lines |
| `Y` | Copy the selection |
| `X` or `D` | Cut the selection |
| `N` | Back to normal mode, dropping the selection |
| `Esc` in normal mode | Close |

Outside insert mode, a thicker cursor in your theme's accent color marks your place, so you can tell the modes apart. This needs accessibility on, and in some apps a bit more:

- **VS Code:** set `"editor.accessibilitySupport": "on"` in its settings.
- **Obsidian and other Electron apps:** start them with `--force-renderer-accessibility` (see the table of apps below).

Without it, the keys still work but the cursor looks the same in every mode.

## Settings

Click the mouse icon on the bar (right-click it to show labels). Use `H`/`L` to change tab, `J`/`K` to pick a row, and `Space` or `Enter` to change it.

- **General:** launch at login, and accessibility.
- **Clicking:** the clicking shortcut, and whether typing a label clicks it right away or only selects it (Focus Only).
- **Scrolling:** the scroll shortcut and scroll speed.
- **Search**, **Pointer** and **VIM:** their shortcuts.

Settings are saved in `~/.config/omarchy/mighty-mouse.json`.

## Which apps work

| Apps | Labels |
|---|---|
| Qt and GTK apps (Folio, settings windows, file managers) | Yes |
| Firefox | Yes, including web pages |
| Chrome, Chromium, Brave | Yes, with `--force-renderer-accessibility` (setup can add it) |
| Electron apps (Obsidian, Spotify, VS Code…) | Yes, when started with `--force-renderer-accessibility`. Add it to the app's flags file, e.g. `~/.config/obsidian/user-flags.conf` or `~/.config/spotify-flags.conf` |
| Terminals, games | No; use the grid or pointer mode |

## Troubleshooting

- **Only the grid shows up:** the app started before accessibility was on. Close and reopen it. If it still happens, check the Accessibility toggle in settings.
- **A Chromium-based app shows only its toolbar:** it needs `--force-renderer-accessibility` (see above), then a restart.
- **The keybinds don't work:** run `setup` again, then `hyprctl configerrors`.

## Uninstall

```bash
~/.config/omarchy/plugins/jledesma44.mighty-mouse/bin/uninstall
omarchy plugin remove jledesma44.mighty-mouse
```

`uninstall` removes only the exact keybind line and the browser flags that setup recorded adding, and asks whether to turn accessibility off and delete your settings. Packages stay installed.

## What it runs

Plugins run unsandboxed inside the Omarchy shell. Mighty Mouse only runs its own scripts in `bin/`, plus `hyprctl`, `wlrctl`, `gsettings`, `busctl`, `wl-paste`, `wl-copy` and `omarchy-notification-send`. It makes no network requests, needs no root access after setup, and reads the screen only through the accessibility tree of the focused window. It never reads the contents of password fields, text boxes or other editable areas; those are labelled by their accessible name or description only. The exceptions are the copy and cut keys in pointer and VIM mode, which put the text you have selected on the clipboard.

## Changelog

### 1.8.0

- New **VIM mode** (`Super` `N`). In a browser, pick any text by its label, select with `V` + `H` `J` `K` `L` and copy with `Y`. In a text editor, move, type, select, copy and cut with VIM keys. A thicker cursor in your theme's accent color shows when you're not in insert mode.

### 1.7.2

- Search mode no longer closes an open dropdown menu either. This needs a US keyboard layout; with other layouts, search works as before.

### 1.7.1

- Clicking mode no longer closes an open dropdown menu. Open a menu, start clicking mode again and pick an item inside it.

### 1.7.0

- Clicking mode with Focus Only: press `Y` on a selected link to copy its address to the clipboard.

### 1.6.4

- Settings: **Click Automatically** is now capitalized like the other setting names.

### 1.6.3

- Settings: **Launch at Login** is now capitalized like the other setting names.

### 1.6.2

- Settings: **Scroll Speed** is now capitalized like the shortcut names.

### 1.6.1

- Settings: the shortcut names are now capitalized the same way on every tab.

### 1.6.0

- Settings: each tab now has a bold heading, such as **Pointer Mode**.

### 1.5.1

- Fixed `Y` saying "No text is selected" in LibreOffice. Editors that don't share their selection are now asked to copy it themselves, which needs accessibility on for editors other than LibreOffice.

### 1.5.0

- Pointer mode deselects the text after `Y` copies it, and the "Copied" caption now appears beside the text instead of at the bottom of the screen.

### 1.4.0

- Every mode now closes by itself when you switch to another app or workspace, or open a new app. Shortcuts such as `Super` + arrow keys now move between windows while a mode is open.

### 1.3.0

- Pointer mode can select and copy text: hold `V` and use `H` `J` `K` `L` to select, then press `Y` to copy it to the clipboard. The left button now stays down for as long as you hold `V`, so dragging works too.

### 1.2.0

- Settings: the main shortcut moved from the General tab to the Clicking tab, as **Clicking Keybind**.
- Settings: **Launch at login** and **Accessibility** show ON or OFF beside their names, and **Click automatically** reads **Focus Only** when it's switched off. Their descriptions are clearer.

### 1.1.0

- Switch modes directly: pressing another mode's shortcut goes straight to it, without pressing `Esc` first. Pressing the current mode's shortcut closes Mighty Mouse, now in every mode.
- Pointer mode now clicks with `V` and right-clicks with `N`, without holding `D`. Holding `D` as well still works.

### 1.0.5

- Pointer mode now scrolls with `C` + `H` `J` `K` `L`, without holding `D`. Some keyboards can't register `D`, `C` and a direction key at the same time. Holding `D` as well still works.

### 1.0.4

- Fixed pointer mode not triggering hover states. Links and buttons now highlight and the cursor changes shape, as with a physical mouse. Pointer mode now sends real mouse motion instead of repositioning the cursor.

## License

MIT
