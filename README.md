# AutoHotkey Scripts

## AutoHotkey.ahk

**Source: [AutoHotkey.ahk](AutoHotkey.ahk)**

Core AHK script.

All included scripts assume the following parameter settings:

```autohotkey
SetTitleMatchMode, RegEx ; Match window names, ahk_class, ahk_exec, etc. using regex
```

All AHK scripts listed below are included _(referenced)_ in this core script. In addition the following key-bings are defined _(excerpt)_:

| Active | Key | Action | Description |
| ------ | --- | ------ | ----------- |
| ✅ | `Win-Return` | Open Terminal | Runs one of _(first available)_: [Terminus](https://eugeny.github.io/terminus/), [Hyper](https://hyper.is/), [ConEmu](http://www.9bis.net/kitty/), Powershell _(open home directory)_. |
| ✅ | `Win-Shift-Return` | Run Powershell as Admin | Runs Powershell as Administrator. |
| ✅ | `Win-F1-4` | SSH | Focus / launch various SSH sessions ([KITTY](http://www.9bis.net/kitty/)). |
| ✅ | `Win-b` | Browser | Focus / launch browser ([Chrome](https://www.google.de/chrome/)). |
| ✅ | `Win-e` _(US: k)_ | Editor | Focus / launch editor ([VS Code](https://code.visualstudio.com/)). |
| ✅ | `Win-Shift-e` _(US: K)_ | Paste to Editor | Copy selection, paste into editor _(newline)_, and switch back to original window. |
| ✅ | `Win-m` | Mail | Focus / launch mail client (Outlook). |
| ✅ | `Win-w` | Web Search | Web search for current text selection. |
| ✅ | `Win-Shift-f` _(US: e)_ | Explorer | Windows "Explorer" Run window explorer _(default: `Win-e`)_. Default bindings disabled. |
| ✅ | `Win-Shift-s` _(US: d)_ | Show Desktop | Windows "Show Desktop" _(default: `Win-d`)_. Default bindings disabled. |
| ✅ | `Win-Shift-r` _(US: s)_ | Run | Windows "Run Dialog" _(default: `Win-r`)_. Default bindings `Win-s` (US: r) disabled, starts [Keypirinha](http://keypirinha.com/) instead _(app setting)_. |
| ✅ | `Win-F9` | Move Window | Move active window to 100x100 of second screen. |
| ✅ | `Win-LeftAlt-F9` | Move Window | Move active window negative by window decoration _(center window content, e.g. hide decoration for game in windowed mode)._ |

## KeyMap.ahk

**Source: [KeyMap.ahk](Incl/KeyMap.ahk)**

Some basic key(re-)maps. Note that my default keyboard layout is [Colemak](https://colemak.com):

![Colemak layout](Docs/images/colemak-layout.png)

Keybiding excerpts _(some disabled in my current setup)_:

| Active | Key | Action | Description |
| ------ | --- | ------ | ----------- |
| ✅ | `XButton1` _(Mouse 4)_ | `PageUp` | Faster paging than mouse-wheel. Replaces prev./next _(usually useless)_ binding. |
| ✅ | `XButton2` _(Mouse 5)_ | `PageDown` | _See above ..._ |
| ✅ | `Win-Alt-Space` | `MediaKey: Pause` | Easier media key access _(also useful if dedicated keys not available)_. |
| ✅ | `Win-Alt-Up/Comma` | `MediaKey: Previous Track` | _See above ..._ |
| ✅ | `Win-Alt-Down/Period` | `MediaKey: Next Track` | _See above ..._ |
| ✅ | `Win-Alt-0` | `MediaKey: Toggle Mute` | _See above ..._ |
| ✅ | `Win-Alt-Dash` _(-)_ | `MediaKey: Lower Volume` | _See above ..._ |
| ✅ | `Win-Alt-=` _(+)_ | `MediaKey: Raise Volume` | _See above ..._ |
| ✅ | `Win-x, Win-c` | Close current window | Same as Alt-F4 |
| ✅ | `Win-x, Win-k` | Kill current window (process) | Easily kill app if not responding |
| ✅ | `CapsLock` _(hold)_ | Extend layer | Navigation, editing and home-row modifiers from the home position, see [Extend.ahk](Incl/Extend.ahk). Mirrors the XKB/sway setup in my dotfiles. |
| ✅ | `CapsLock+AltGr` _(hold)_ | Extend2 (NumPad) | NumPad on the right hand (`7 8 9 / l u y / n e i / m`), nav block on the left (`w a r s` arrows), see [Extend.ahk](Incl/Extend.ahk). For NumPad shortcuts (Explorer tree `Num+ - *`, Blender) without a NumPad. |
| ✅ | `Shift` | CapsLock off | Any Shift press turns an accidentally enabled CapsLock off _(XKB `shift:breaks_caps` on linux)_; CapsLock itself is `Extend-Esc`. |
| ✅ | `Extend-/` | Compose | Then a sequence from the X11 Compose table, e.g. `- >` → `→`, `" a` → `ä`, `- - -` → `—` _(subset, see [Extend.ahk](Incl/Extend.ahk); `Multi_key` on linux)_. |
| ❌ | `SC056` _(DE: `<>\|`)_ | _(dead)_ | Hyper on linux, but Windows has no Hyper - left unmapped on purpose so no muscle memory builds up around a key that behaves differently per platform. |
| ❌ | `[ ]` | `( )` | Classic lisp hacker / emacs mapping, but also practical in daily life, since `( )` is more commonly used than `[ ]` even though dedicated keys exist for the latter. |
| ✅ | `AltGr-n/e` | `( )` | Home-row access to brackets _(`j/k` on US layout)_. |
| ✅ | `AltGr-N/E` | `[ ]` | Home-row access to brackets _(`J/K` on US layout)_. |
| ✅ | `AltGr-i/o` | `{ }` | Home-row access to brackets _(`l/;` on US layout)_. |

Additional _(currently disabled)_ mappings exist for:

- German umlauts accessible on default german keyboard positions + `AltGr` (e.g. `AltGr-;` → `ö`) or like on common international layout _(AltGr)_ position (e.g. `AltGr-p` → `ö`).
  - The latter is already the case with the international US Colemak layout.
- `CapsLock` → `Backspace`
  - Was the default with the Colemak layout, now replaced by the Extend layer _(`Backspace` moved to `Extend-o`)_.
- `CapsLock` → `Control`
  - Old hacker mapping _(e.g. from emacs users)_ but no longer preferred by me. Ctrl already easily accessible but `backspace` requires leaving home-row, so I prefer `backspace` instead.

## WindowTracking.ahk

**Source: [WindowTracking.ahk](Incl/WindowTracking.ahk)**

A script that tracks window details, like window id, class, process id, process executable and process name, in global variables allowing visualization in a tooltip and copy-to-clipboad. Intended to be used as a Windows / AutoHotkey development tool.

By pressing `Win-F8` the mouse cursor monitoring mode is activated. While active, a tooltip like the following will be shown and updated whenever the mouse cursor focuses on a new window:

![Window tracking tooltip](Docs/images/windowtracking_tooltip_1.png)

Instead of following the mouse cursor it's also possible to update the tooltip whenever the active window changes _(e.g. on alt-tab)_.

The script includes a blacklist that ignores windows like windows task-bar/-choose, desktop, the AHK tooltip itself and other windows that usually doesn't want to capture. These blacklisted windows are still captured, but in a separate set of variables (single last blacklisted window only).

By pressing `Win-Shift-F8` the active window monitoring mode is activated, additionally showing details of the last blacklisted window:

![Window tracking tooltip with blacklisted window](Docs/images/windowtracking_tooltip_2.png)

The hotkeys `Win-(Alt-)F8` toggle the tooltip _(on/off)_. While active the tooltip will update either every time the mouse curser hovers above a new window (`Win-F8`, `track_active = false`) or whenever a new window is activated (`Win-Alt-F8`, `track_active = true`).

```autohotkey
; win-F8 -> toggle mouse hover tooltip without blacklisted windows
#F8::_toggleShowTrackedWindows() ; clipboard on close, show final tt 5sec
;#F8::_toggleShowTrackedWindows(,,0,0) ; no clipboard, close immediate
;#F8::_toggleShowTrackedWindows(,,2) ; always clipboard (each change)

; win-shift_F8 -> toggle active window tooltip with blacklisted windows
#+F8::_toggleShowTrackedWindows(true, true) ; bl + clipboard on close, show final tt 5sec
;#+F8::_toggleShowTrackedWindows(true, true, 0, 0) ; bl + no clipboard, close immediate
;#F8::_toggleShowTrackedWindows(true, true, 2) ; bl + always clipboard (each change)
```

Per default the tooltip content is copied to the clipboard when monitoring is stopped _(toggle off)_. Alternatively it is possible to continuously update the clipboard _(on every window change)_ or to not update the clipboard at all. See the code documentation of `_toggleShowTrackedWindows` and the examples above.

The clipboard text contains the same information as the tooltip but in a slightly simplified/cleaner format using `\t` as column delimiter:

```text
ACTIVE WINDOW:
active_id	0x831b5a
active_title	README.adoc - dotfiles - Visual Studio Code
active_class	Chrome_WidgetWin_1
active_pid	343836
active_procname	Code.exe
PREVIOUS WINDOW:
previous_id	0xd61bb4
previous_title	AutoHotkey Community - Index page - Firefox Developer Edition
previous_class	MozillaWindowClass
previous_pid	172388
previous_procname	firefox.exe
```

## XMouseClipboard.ahk

**Source: [XMouseClipboard.ahk](Incl/XMouseClipboard.ahk)**

This script tries to provide the "copy on selection" and "middle-click paste" features known from X Windows.

### Middle-click Paste

Allows middle-click (`MButton`) paste in most apps, with "click-through" (`~`) support _(for apps that treat middle-click in a special way, e.g. navigation in 3D/CAD apps)_, and special rules for individual apps like e.g. KITTY/Putty/Firefox _(`MButton` paste configurable)_ or common terminals (`Ctrl-Shift-v`).

| Key | Function |
| --- | -------- |
| `MButton` | Paste text into the current app (key binding depending on app, default `Ctrl-v`, terminals usually `Ctrl-Shift-v`, etc.) |
| `Shift-MButton` | Same as above but enclose the pasted text into double-quotes `"{Clipboard}"`. |

### Copy on Selection

This one is a bit tricky. For now the script is not able to identify whether a text window / editor is active (with a text selection) or not. It is only able to identify that a _drag_ action was performed with the mouse. Since there are any number of possible drag actions that could be performed, intentionally _(e.g. drag-drop file)_ or unintentionally _(e.g. drag slightly when clicking an action button)_ this approach is not very reliable. In addition, in many cases it is not desired that a selected text is automatically copied to the clipboard _(e.g. select text to override / compare it with the clipboard content)_. That's why this feature is currently disabled (in my scripts), it would need additional work an restrictions _(e.g. terminal windows only)_ to be usable in an acceptable manner. Since most windows terminals already support copy on selection out of the box, there is currently no immediate need for this feature.

## ConfineMouse.ahk

**Source: [ConfineMouse.ahk](Incl/ConfineMouse.ahk)**

This scripts confines the mouse to a window's screen area, either of the window currently below the mouse cursor _(default)_ or the active window. The confinement area can optionally be reduced by a fixed margin to exclude the window decoration.

Mouse cursor confinement is sometimes desired when working in a mouse-heavy application or games _(e.g. in windowed mode)_, especially in a multi-screen environment. The scripts helps avoiding exiting the working area and prevent unwanted clicks _(e.g. taskbar, different app, etc.)_.

| Key | Function |
| --- | -------- |
| `Win-F11` | Toggle window confinement to the window currently below the mouse cursor with a fixed margin, excluding the window decoration. |
| `Win-Alt-F11` | Same as above but confined to the full window size, include decoration. |

## SendToWindow.ahk

**Source: [SendToWindow.ahk](Incl/SendToWindow.ahk)**

This script sends a sequence of keys to the current window _(optional)_, switches to a target window, sends another key sequence _(optional)_, and finally switches back to the previous window.

| Key | Function |
| --- | -------- |
| `Win-Alt-e` | Copy _(text only)_ to clipboard, switch to code editor, paste text switch back. |
| `Win-Alt-Shift-e` | Copy _(text only)_ to clipboard, switch to code editor, press `End, Return, Home` _(add newline, home to avoid auto-indent)_ and paste text. |
| `Win-Alt-;` | Switch to [mpv](https://mpv.io/)/netflix/youtube an pause playback _(using space)_ |

The following (configurable) steps are executed in sequence:

- Optionally clear the clipboard (`clipboard_mode > 0`)
- Optionally send a series of keys (`source_keys`) to the active window
- Optionally wait for the clipboard (`clipboard_mode > 0`)
- Optionally stop if clipboard dose contain something other than text (`clipboard_mode == 0`)
- Switch to the `target_window`
- Optionally send a series of keys (`target_keys`) to the target window
- Switch back to the previously active window

### Hotkey Examples

Note that the default parameters are set to copy text only (`clipboard_mode = 1`) using `Ctrl-c` (`source_keys = "^c"`) and `Ctrl-v` (`target_keys = "^v"`).

```autohotkey
;; copy text only to Notepad++ (no fancy stuff)
_sendToWindow("ahk_class i)^Notepad\+\+$")

;; copy text only to emacs using Ctrl-y to paste
_sendToWindow("ahk_class i)^Emacs$",, "^y")

;; switch to mpv/netflix/youtube an pause playback (using space)
_sendToWindow("^(.* mpv|Netflix .*|.* YouTube .*)$", "", "{Space}", 0)

;; copy to KITTY SSH session (host 10.0.23.12) using Shift-Insert, finally press Return
_sendToWindow("i)10.0.23.12.*ssh.*Kitty",, "+{Insert}{Return}")

;; copy to WordPad into a new line and add newline after pasting, copy non-text too (e.g. images)
_sendToWindow("ahk_class WordPadClass",, "{End}{Return}^v{Return}", 2)
```

## Games

Some game specific hotkeys and functions.

### Path of Exile

**Source: [PathOfExile.ahk](Incl/Games/PathOfExile.ahk)**

Requires functions from [Commons.ahk](Incl/Commons.ahk)

| Key | Function |
| --- | -------- |
| `` ` `` _(hyphon)_ | Panic button. Use all flasks in random order with random intermittent delay. |
| `ctrl-h` | Enter the hideout _(if possible, e.g. from cities/camps)_. |

### Skyrim

**Source: [Skyrim.ahk](Incl/Games/Skyrim.ahk)**

| Key | Function |
| --- | -------- |
| `Win-[` | Load **Riften Honeyside** house using console command _(considered a cheat, no official fast travel)_ |
| `Win-]` | Load **Riften Thieves Guild Headquarters** using console command _(considered a cheat, no official fast travel)_ |

### Divinity Original Sin

**Source: [Divinity.ahk](Incl/Games/Divinity.ahk)**

### Diablo III

**Source: [Diablo3.ahk](Incl/Games/Diablo3.ahk)**

### Diablo II Resurrected

**Source: [Diablo2Resurrected.ahk](Incl/Games/Diablo2Resurrected.ahk)**

### Grim Dawn

**Source: [GrimDawn.ahk](Incl/Games/GrimDawn.ahk)**
