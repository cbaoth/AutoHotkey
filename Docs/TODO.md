# TODOs & Ideas

## AutoHotkey Scripts

### Virtual desktops

The old `DesktopSwitcher.ahk` / `VirtualDesktop.ahk` (copied from the AHK board / pmb6tz) were removed
(unused, broken or depending on the missing `VirtualDesktopAccessor.dll`, see git history).
Ideas worth re-implementing without third-party DLLs (work IT):

- Show the target desktop name as tooltip on `Win-a/s`. Names are readable from the registry
  (`HKCU\...\Explorer\VirtualDesktops`: `CurrentVirtualDesktop`, `Desktops\{GUID}\Name`), no COM needed.
- Go to / move window to desktop by number (`Win-1..9`). Needs `IVirtualDesktopManagerInternal`,
  whose IIDs/vtables change between Windows builds, so likely high maintenance.
- Sticky border flickers on focus changes (apps/DWM reset `DWMWA_BORDER_COLOR`, the script re-applies it).
  Flicker-free alternative: own click-through overlay window that follows the target (like PowerToys
  "Always On Top" does), tracking move/resize/z-order via `SetWinEventHook`.
- Custom window switcher (all desktops, filter, "move to current desktop" modifier), only if the
  PowerToys Command Palette window search turns out to be insufficient.

### Sway key parity (follow-ups)

Done (see `Incl\Modes.ahk`, `AutoHotkey.ahk`, `Incl\Extend.ahk`): `Win-a/s` desktop prev/next (+Shift: take window along),
`Win-Alt-p` sticky, `Win-Alt-g` maximize toggle, `Win-x` window mode, `Win-Esc` system mode, `Win-Shift-Space` run mode
(was `Win-r`), `Ext-r` = Super. Not done yet, taken from `dotfiles/docs/reference/sway-window-management.md` and
`40-keybindings.conf`:

- All modes (`Win-x`, `Win-Esc`, `Win-Shift-Space`, `Win-/`, `Win-d`) use the overlay (`ModeOverlay` in `Modes.ahk`).
  Untested so far: system mode `X` `S` `H` `R` `D`, `A` (30 min auto-off). `Win-d` (display) is motoko-only and only
  does the scale so far (resolution, refresh rate, color depth, presets are listed as TODO in `Display.ahk`).
- Window mode resize is anchored like sway (edge touching the screen stays, otherwise centered). If that feels wrong
  for FancyZones layouts, consider choosing the anchor by mouse position (like the `Win-RButton` resize).
- System mode extras `1-4` / `g` / `t` are only active on `motoko` (`ModeIsMotoko`), `p` everywhere. Revisit when the new work notebook arrives.
- `Win-Tab` / `Win-Shift-Tab`: cycle all windows of the current desktop (generalize `SwitchWindowsSameApp`). Low priority,
  native `Win-Tab` / `Alt-Tab` do for now.
- Window layout keys: first decide between FancyZones (PowerToys) and the Dell tool. Then bind directional focus
  `Win-Alt-a/w/r/s` and snap/move `Win-Alt-Shift-a/w/r/s`, possibly as aliases of the native `Win-Alt-<arrows>` if those work with the chosen tool.
- Maximize: only windows with a maximize box are touched (`WinToggleMaximize`). A real "borderless fullscreen" for windowed games
  (old center + resize idea) is not planned. Do not force sizes on shell windows (Start menu glitches).
- `Win-1..9` / `Win-Shift-1..9`: go to / move window to desktop by number (see "Virtual desktops").
- `Win-z` / `Win-Shift-z`: minimize / restore as scratchpad stand-in.
- `Win-Alt-/`: media play/pause (sway has it, `KeyMap.ahk` has `Win-Alt-Space`), undecided. Native `Win-l` stays as it is
  (not overridable, no `Win-l` hotkey needed).
- `Win-F3`: ssh to peer (sway has F1/F2/F3), `Win-Alt-Return`: floating terminal (free), `Win-MButton`: close window.
- `Win-Alt-x` arrange windows mode, `Win-x g/G` floating geometry save/restore (sway has both).
- Hyper run-or-raise: `SC056 & w/e/o/...` (the ISO key is dead on purpose, see `KeyMap.ahk`; revisit now that linux has a full Hyper set).
- `Win-Space` -> PowerToys Command Palette (sway: launcher), taskbar auto-hide toggle (sway `mod+b`).
- Decide whether `Alt-F4` should stay (sway disabled it to avoid accidental closes).
- Idea: "mouse control via keyboard" as its own on/off mode, independent of Extend (rarely needed). The Extend mouse keys
  were removed (2026-12-08, same on linux); `w g d b k m , .` are swallowed in Extend and free for reassignment.
- Extend positional under any layout: hotkeys in `Incl\Extend.ahk` use key names, which AHK resolves through the active
  layout, so under QWERTY Extend sits on the wrong keys. Switching every Extend hotkey to scan codes (`*SC010::` etc.)
  makes it positional, as keyd will be on linux. Mechanical rewrite, outputs need no change (`^z`, NumPad VKs and
  `{Text}` symbols are layout-independent). Low priority until QWERTY is used more on Windows.
- `Ext-/`: on linux it is Compose (`Multi_key`), and stays that way (user, 2026-12-08). Here it is not bound, so it
  types a plain `/`, which is redundant and breaks the "unassigned Extend keys are swallowed" rule. Check whether a
  Compose key is possible on Windows (e.g. WinCompose, or a small AHK sequence table) and implement and test it in
  `Incl\Extend.ahk`. If not feasible, swallow the key. Compose is rarely used, so swallowing is an acceptable outcome.
- AltGr dead-key layer review (both systems, see dotfiles `docs/TODO.md`): list what the Windows Colemak layout puts on
  AltGr / AltGr+Shift, keep what is used (umlauts, ß), re-map the rest to useful symbols (arrows, code/typography).
  DreymaR's Colemak[eD] dead keys as input. Windows note: AltGr is always LCtrl+RAlt (layout flag, not this script),
  so AltGr shortcuts in apps are Ctrl+Alt shortcuts. A distinct AltGr modifier does not exist on Windows; AltGr
  hotkeys here can send an unused shortcut instead (e.g. Greenshot, Chrome extensions).

### Emoji picker

`Win+.` (native emoji panel) no longer works since `NoWinKeys` is set via
`Tools\toggle_windows_hotkeys_in_registry.cmd`. Synthetic `Win+.` (`SendInput`) is blocked as well, and
`ms-inputapp:` does not open the panel. Nice to have, only if cheap: small AHK GUI (search edit + ListView,
paste selected emoji via clipboard) fed by a bundled Unicode `emoji-test.txt` (CLDR names).

### Windows hotkeys: selective disabling

`NoWinKeys` disables all `Win+<key>` combos globally and works reliably, so keep it for now. Revisit only if it
stops working (stricter company policies, changes on the Microsoft side): remove `NoWinKeys` and disable single
hotkeys via `HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced\DisabledHotkeys` instead (string of
letters, e.g. `EDR`; keys other than letters such as `Win+.` stay native). Past experiments with
selective disabling were problematic, so test carefully.

...

## Tools

### Nice to have

- Harden batch files by accepting unix style command-line options like `-h` in addition to `/h`
