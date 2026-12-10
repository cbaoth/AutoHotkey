# Extend layer

DreymaR's [Extend](https://dreymar.colemak.org/layers-extend.html) layer:
hold **CapsLock** for navigation, editing, media keys and home-row
modifiers, without leaving the home position. Hold **CapsLock + AltGr** for
**Extend2**, a NumPad.

- Source: [Incl/Extend.ahk](../../Incl/Extend.ahk) (AutoHotkey v2)
- Linux counterpart: keyd in the dotfiles repo
  (`setup/files/keyd/extend.conf`, `docs/setup/extend-layer.md`). Both
  behave the same wherever possible; differences are listed
  [below](#windows-vs-linux).

Legend in the diagrams: the big label is what the key does, the small
top-left label is the Colemak letter on that key. Gray-text keys pass through
unchanged; dark empty keys are **swallowed** (they do nothing, so Extend never
types a letter).

## Extend1 (CapsLock held)

![Extend1](extend1.svg)

| Group | Keys (Colemak) | Function |
| ----- | -------------- | -------- |
| Navigation | `J L U Y` / `H N E I` | PgUp Home ↑ End / PgDn ← ↓ → |
| Editing | `O` `;` `]` | Backspace, Delete, Insert |
| | `Z X C V` | Undo, Cut, Copy, Paste (Ctrl+Z/X/C/V) |
| | `Space` | Enter |
| Home-row modifiers | `A R S T` | Alt, Win, Shift, Ctrl (held) |
| Commands | `Q` `[` | Esc |
| | `F P` | Browser back, forward |
| | `'` `\` | Menu key, browser favorites |
| | `Enter` | Print Screen |
| | `/` | Compose, see [below](#compose) |
| | `Esc` | Toggle CapsLock |
| F-keys | `1`…`0 - =` | F1…F12 |
| Media | `F1`…`F12` | Play, Prev, Next, Stop, Mute, Vol−, Vol+, Media, Browser Home, Search, My Computer, Calculator |

The **home-row modifiers** are real modifier presses, so they chord with the
rest of the layer, and physical modifiers pass through:

- `Ext+T+N` → Ctrl+Left (previous word), `Ext+S+T+N` → Ctrl+Shift+Left (select it)
- `Ext+T+O` → Ctrl+Backspace (delete previous word)
- `Ext+A+4` → Alt+F4, `Ext+R+N` → Win+Left
- `Shift+Ext+N` selects, `Shift+Ext+Z` → Ctrl+Shift+Z (redo)

## Extend2 (CapsLock + AltGr held, either order)

![Extend2](extend2.svg)

A NumPad on the right hand (`7 8 9` / `L U Y` / `N E I` / `M ,` = 0), the
nav block on the left hand (`W A R S` arrows). The NumPad keys send real
NumPad key codes, so NumPad shortcuts work without a NumPad:

- Explorer folder tree: `Num+` expand, `Num−` collapse, `Num*` expand all
  below the selected node.
- 3D/CAD tools (e.g. Blender's NumPad views).

Extend2 has no home-row modifiers (`A R S T` are arrows and Backspace there).
Physical **Shift, Win, RCtrl and LAlt** pass through (`Win+Ext2+S` = Win+Right,
`Shift+Ext2+A` selects). **LCtrl does not**: Windows reports AltGr itself as
LCtrl+RAlt, and the two cannot be told apart. Keys not defined in Extend2
(F-row) fall through to Extend1.

## Compose

`Ext+/`, release Extend, then type a sequence; the character is sent as
Unicode. Esc, a sequence that matches nothing, or a 5 s pause aborts silently.
The sequences are a subset of the X11 `en_US.UTF-8` Compose table, so Linux
muscle memory carries over (`Multi_key` there). Case-sensitive.

| Sequence | Result | | Sequence | Result |
| -------- | ------ | --- | -------- | ------ |
| `- >` `< -` | → ← | | `" a` `" o` `" u` | ä ö ü (also `a "` …, capitals) |
| `= >` `= <` | ⇒ ⇐ | | `s s` | ß |
| `. .` | … | | `' e` `` ` e `` `^ e` | é è ê |
| `- - .` `- - -` | – — | | `' a` `` ` a `` | á à |
| `. -` | · | | `, c` `~ n` | ç ñ |
| `/ =` `< =` `> =` | ≠ ≤ ≥ | | `< <` `> >` | « » |
| `x x` `: -` `+ -` | × ÷ ± | | `, "` `< "` `> "` | „ “ ” |
| `o o` `^ 2` `^ 3` | ° ² ³ | | `, '` `< '` `> '` | ‚ ‘ ’ |
| `1 2` `m u` | ½ µ | | `o c` `o r` `t m` | © ® ™ |
| `C =` `s o` | € § | | | |

The full list (with all variants) is `EXT_COMPOSE` in
[Incl/Extend.ahk](../../Incl/Extend.ahk); it must stay prefix-free.

## CapsLock

- The CapsLock key is the Extend key only, it never toggles CapsLock and has
  no tap action (`EXT_TAP := ""`, as on Linux).
- `Ext+Esc` toggles CapsLock.
- Any **Shift** press turns an accidentally enabled CapsLock off.

## How it works

- The Extend key is grabbed by scan code (`SC03A`), so it works whether the
  Windows layout maps that key to CapsLock or to Backspace.
- The layers are `#HotIf GetKeyState("SC03A", "P")` blocks; Extend2 adds
  `GetKeyState("RAlt", "P")` and is defined first, so it wins when both apply.
- Hotkeys use **key names**, which AutoHotkey resolves through the active
  Windows layout. The diagrams assume Colemak; under QWERTY Extend sits on the
  QWERTY letters instead (Linux/keyd is positional). Switching to scan codes
  is in [TODO.md](../TODO.md).
- Remote Desktop (`msrdc.exe`) is excluded, so the remote side gets plain keys.

## Windows vs Linux

| | Windows (AutoHotkey) | Linux (keyd) |
| --- | --- | --- |
| Positional under QWERTY | no (key names) | yes |
| Extend2 + LCtrl | not possible (AltGr = LCtrl+RAlt) | works |
| Ext2 `=` | types `=` (Windows has no KP= key) | KP= |
| Compose | the subset above | full X11 table |
| Terminal: Ext+C/V | Ctrl+C/V | Ctrl+C/V (SIGINT in foot) |

## Diagrams

The SVGs are generated with
[keymap-drawer](https://github.com/caksoylar/keymap-drawer) from
[keymap.yaml](keymap.yaml) (layers, colors) and
[physical-layout.json](physical-layout.json) (ISO board; `LAYOUT` with F-row,
`LAYOUT_60` without). The Colemak base diagram in the main README comes from
[../images/colemak.yaml](../images/colemak.yaml) the same way. After changing
`Extend.ahk`, update `keymap.yaml` and re-render from this folder:

``` powershell
# Windows, one-time venv
python -m venv $env:TEMP\kd-venv
& $env:TEMP\kd-venv\Scripts\pip install keymap-drawer
# render (PYTHONIOENCODING: the arrows break the cp1252 console otherwise)
$env:PYTHONIOENCODING = 'utf-8'
foreach ($l in 'Extend1', 'Extend2') {
  & $env:TEMP\kd-venv\Scripts\keymap draw keymap.yaml -s $l -o "$($l.ToLower()).svg"
}
# Colemak base diagram
& $env:TEMP\kd-venv\Scripts\keymap draw ..\images\colemak.yaml -o ..\images\colemak-layout.svg
```

``` shell
# Linux/WSL with uv
for l in Extend1 Extend2; do
  uvx --from keymap-drawer keymap draw keymap.yaml -s "$l" -o "${l,,}.svg"
done
uvx --from keymap-drawer keymap draw ../images/colemak.yaml -o ../images/colemak-layout.svg
```
