; Extend.ahk: DreymaR-style "Extend" layer, CapsLock held = layer modifier
;
; Reference: https://dreymar.colemak.org/layers-extend.html (Extend1, positional)
; Docs and diagrams: Docs/extend/README.md (update Docs/extend/keymap.yaml
; and re-render the SVGs when changing the layers).
; Letters below are COLEMAK letters, i.e. what the key types on this system.
;
;  +------+------+------+------+------+------+------+------+------+------+------+------+------+
;  |Esc   |F1    |F2    |F3    |F4    |F5    |F6    |F7    |F8    |F9    |F10   |F11   |F12   |
;  | Caps | Play | Prev | Next | Stop | Mute | Vol- | Vol+ | Media| Home | Srch | File | Calc |
;  +======+======+======+======+======+======+======+======+======+======+======+======+======+
;  |`     |1     |2     |3     |4     |5     |6     |7     |8     |9     |0     |-     |=     |
;  |      | F1   | F2   | F3   | F4   | F5   | F6   | F7   | F8   | F9   | F10  | F11  | F12  |
;  +------+------+------+------+------+------+------+------+------+------+------+------+------+
;  |Tab   |Q     |W     |F     |P     |G     |J     |L     |U     |Y     |;     |[     |]     |
;  |      | Esc  |      | BrBck| BrFwd|      | PgUp | Home | Up   | End  | Del  | Esc  | Ins  |
;  +------+------+------+------+------+------+------+------+------+------+------+------+------+
;  |Caps+ |A     |R     |S     |T     |D     |H     |N     |E     |I     |O     |'     |\     |
;  | EXT  | Alt  | Super| Shift| Ctrl |      | PgDn | Left | Down | Right| Back | Menu | BrFav|
;  +------+------+------+------+------+------+------+------+------+------+------+------+------+
;  |      |Z     |X     |C     |V     |B     |K     |M     |,     |.     |/     |Spc   |Entr  |
;  |      | Undo | Cut  | Copy | Paste|      |      |      |      |      |Compse| Enter| PrtSc|
;  +------+------+------+------+------+------+------+------+------+------+------+------+------+
;
; The home row modifiers (A/R/S/T = Alt/Super/Shift/Ctrl) are real modifier presses, so
; they chord with the rest of the layer: Ext-T+N = Ctrl-Left, Ext-S+T+N =
; Ctrl-Shift-Left, Ext-A+4 = Alt-F4, Ext-R+N = Win-Left, ...
;
; Extend2 (Ext+AltGr held, in either order): DreymaR's NumPad layer, with the
; nav block moved to the left hand. Keys it does not define fall back to Extend1.
;
;  +------+------+------+------+------+------+------+------+------+------+------+------+------+
;  |`     |1     |2     |3     |4     |5     |6     |7     |8     |9     |0     |-     |=     |
;  |      |  !   |  @   |  #   |  $   |  %   |  ^   | KP7  | KP8  | KP9  | KP-  | KP*  |  =   |
;  +------+------+------+------+------+------+------+------+------+------+------+------+------+
;  |Tab   |Q     |W     |F     |P     |G     |J     |L     |U     |Y     |;     |[     |]     |
;  |      | Home | Up   | End  | Del  | Esc  | PgUp | KP4  | KP5  | KP6  | KP+  |  (   |  )   |
;  +------+------+------+------+------+------+------+------+------+------+------+------+------+
;  |Caps+ |A     |R     |S     |T     |D     |H     |N     |E     |I     |O     |'     |\     |
;  |AltGr | Left | Down | Right| Back |      | PgDn | KP1  | KP2  | KP3  | KPEnt|  '   |  :   |
;  +------+------+------+------+------+------+------+------+------+------+------+------+------+
;  |      |Z     |X     |C     |V     |B     |K     |M     |,     |.     |/     |Spc   |Entr  |
;  |      | Undo | Cut  | Copy | Paste|      |  ,   | KP0  | KP0  | KP.  | KP/  | Spc  | KPEnt|
;  +------+------+------+------+------+------+------+------+------+------+------+------+------+
;
; Extend2 has no home row modifiers (A/R/S/T are arrows/BackSpace there), so
; modifiers come from the physical keys: Shift, Win, RCtrl and LAlt pass
; through (Win+Ext2-S = Win-Right, Shift+Ext2-A = select left). LCtrl cannot:
; AltGr itself is LCtrl+RAlt, and the two are indistinguishable.
; KP= has no Windows key code, Ext2-= types a plain "=".
;
; The Extend key is grabbed by scan code (SC03A), so it works no matter whether
; the active Windows layout maps that key to CapsLock or to BackSpace.
;
; Keys left blank above are swallowed (no output), the former mouse keys
; included, so they can be reassigned without retraining. Same on linux.
;
; Ext-/ is Compose, as Multi_key on linux: release Extend, then type a
; sequence from the stock X11 table, e.g. - > = →, " a = ä, - - - = —.
; Only the subset in EXT_COMPOSE below; anything else aborts silently, as
; does Esc or a 5 s pause.

;; {{{ = Config ==============================================================
;; No tap action: XKB cannot do tap-hold, so the linux side has CapsLock as a
;; pure Extend key and BackSpace on Ext-o. Keep both platforms identical.
global EXT_TAP := ""             ; sent on a short tap of the Extend key ("" = off)
global EXT_TAP_TIMEOUT := 250    ; ms, longer presses are never treated as a tap

;; Compose sequences (Ext-/), copied from the X11 en_US.UTF-8 Compose table
;; (libx11 nls/en_US.UTF-8/Compose.pre) so linux muscle memory carries over.
;; Case-sensitive. Must stay prefix-free, as in X11: no sequence may be the
;; start of a longer one ("--" is only a prefix of "--." and "---").
global EXT_COMPOSE := Map(
  "->", "→", "<-", "←", "=>", "⇒", "=<", "⇐",
  "..", "…", "--.", "–", "---", "—", ".-", "·",
  "/=", "≠", "=/", "≠", "<=", "≤", ">=", "≥",
  "xx", "×", ":-", "÷", "-:", "÷", "+-", "±", "-+", "±",
  "oo", "°", "12", "½", "^2", "²", "^3", "³", "mu", "µ",
  "C=", "€", "=C", "€", "c=", "€", "=c", "€",
  "oc", "©", "OC", "©", "or", "®", "OR", "®", "tm", "™", "TM", "™",
  "so", "§", "os", "§",
  "<<", "«", ">>", "»",
  ',"', "„", '<"', "“", '>"', "”", ",'", "‚", "<'", "‘", ">'", "’",
  "ss", "ß",
  '"a', "ä", 'a"', "ä", '"o', "ö", 'o"', "ö", '"u', "ü", 'u"', "ü",
  '"A', "Ä", 'A"', "Ä", '"O', "Ö", 'O"', "Ö", '"U', "Ü", 'U"', "Ü",
  "'e", "é", "e'", "é", "``e", "è", "e``", "è", "^e", "ê", "e^", "ê",
  "'a", "á", "a'", "á", "``a", "à", "a``", "à",
  ",c", "ç", "c,", "ç", "~n", "ñ", "n~", "ñ"
)
;; }}} = END: Config =========================================================

;; {{{ = State & Helpers =====================================================
global EXT_DOWN_TICK := 0        ; 0 = Extend key not held
global EXT_USED := false         ; any layer key used during this hold?
global EXT_MODS := Map()         ; modifiers currently held by the layer

;; Send a key sequence, keeping all currently held modifiers ({Blind})
ExtSend(keys) {
  global EXT_USED
  EXT_USED := true
  SendInput("{Blind}" keys)
}

;; Press/release a modifier, ignoring auto-repeat while the key stays down
ExtMod(mod, down) {
  global EXT_USED, EXT_MODS
  EXT_USED := true
  if (down) {
    if (!EXT_MODS.Has(mod)) {
      EXT_MODS[mod] := true
      SendInput("{" mod " down}")
    }
  } else if (EXT_MODS.Has(mod)) {
    EXT_MODS.Delete(mod)
    ; Mask the release, otherwise a lone Win tap opens the Start menu
    if (mod = "LWin")
      SendInput("{Blind}{vkE8}")
    SendInput("{" mod " up}")
  }
}

;; Extend2: send a key with the physically held modifiers, minus AltGr's
;; LCtrl+RAlt. {Blind} cannot do this, it only excludes Ctrl/Alt as a whole.
Ext2Send(keys) {
  global EXT_USED
  EXT_USED := true
  mods := ""
  if GetKeyState("Shift", "P")
    mods .= "+"
  if GetKeyState("LWin", "P") || GetKeyState("RWin", "P")
    mods .= "#"
  if GetKeyState("RCtrl", "P")
    mods .= "^"
  if GetKeyState("LAlt", "P")
    mods .= "!"
  SendInput(mods keys)
}

;; Extend2: type a character, with all modifiers released
Ext2Text(chars) {
  global EXT_USED
  EXT_USED := true
  SendInput("{Text}" chars)
}

;; Release everything the layer may still hold (on Extend key release)
ExtRelease() {
  global EXT_MODS
  for mod in EXT_MODS.Clone()
    ExtMod(mod, false)
}

;; Compose (Ext-/): read a sequence from EXT_COMPOSE, type its character.
;; Sent as {U+nnnn}, so characters that sit on AltGr in the layout (ß) do not
;; arrive as Ctrl+Alt shortcuts.
ExtCompose() {
  global EXT_USED, EXT_COMPOSE
  EXT_USED := true
  seq := ""
  loop {
    ToolTip("Compose: " seq)
    ih := InputHook("L1 T5", "{Esc}")
    ih.Start(), ih.Wait()
    if (ih.EndReason != "Max")
      break
    seq .= ih.Input
    if EXT_COMPOSE.Has(seq) {
      ToolTip()
      SendInput(Format("{U+{:04X}}", Ord(EXT_COMPOSE[seq])))
      return
    }
    if !ExtComposeIsPrefix(seq)
      break
  }
  ToolTip()
}

ExtComposeIsPrefix(seq) {
  global EXT_COMPOSE
  for key in EXT_COMPOSE
    if (StrLen(key) > StrLen(seq) && SubStr(key, 1, StrLen(seq)) == seq)
      return true
  return false
}
;; }}} = END: State & Helpers ================================================

;; {{{ = Extend Key (CapsLock) ===============================================
*SC03A:: { ; tap -> EXT_TAP, hold -> Extend layer
  global EXT_DOWN_TICK, EXT_USED
  if (EXT_DOWN_TICK = 0) { ; ignore auto-repeat
    EXT_DOWN_TICK := A_TickCount
    EXT_USED := false
  }
}

*SC03A up:: {
  global EXT_DOWN_TICK, EXT_USED
  held := A_TickCount - EXT_DOWN_TICK
  EXT_DOWN_TICK := 0
  ExtRelease()
  if (!EXT_USED && held <= EXT_TAP_TIMEOUT && EXT_TAP != "")
    SendInput("{Blind}" EXT_TAP)
}

;; Shift turns CapsLock off (XKB shift:breaks_caps on linux): a CapsLock that
;; got on by accident is undone by any Shift press, no need to remember Ext-Esc.
~*LShift::
~*RShift:: {
  if GetKeyState("CapsLock", "T")
    SetCapsLockState("AlwaysOff")
}
;; }}} = END: Extend Key =====================================================

;; {{{ = Extend2 Layer (NumPad) ==============================================
;; Must come before Extend1: when both #HotIf conditions hold, the variant
;; defined first wins.
#HotIf !WinActive("ahk_exe msrdc.exe") && GetKeyState("SC03A", "P") && GetKeyState("RAlt", "P")

*1::Ext2Text("!")
*2::Ext2Text("@")
*3::Ext2Text("#")
*4::Ext2Text("$")
*5::Ext2Text("%")
*6::Ext2Text("^")
*7::Ext2Send("{Numpad7}")
*8::Ext2Send("{Numpad8}")
*9::Ext2Send("{Numpad9}")
*0::Ext2Send("{NumpadSub}")
*-::Ext2Send("{NumpadMult}")
*=::Ext2Text("=")

*q::Ext2Send("{Home}")
*w::Ext2Send("{Up}")
*f::Ext2Send("{End}")
*p::Ext2Send("{Delete}")
*g::Ext2Send("{Esc}")
*j::Ext2Send("{PgUp}")
*l::Ext2Send("{Numpad4}")
*u::Ext2Send("{Numpad5}")
*y::Ext2Send("{Numpad6}")
*;::Ext2Send("{NumpadAdd}")
*[::Ext2Text("(")
*]::Ext2Text(")")

*a::Ext2Send("{Left}")
*r::Ext2Send("{Down}")
*s::Ext2Send("{Right}")
*t::Ext2Send("{BackSpace}")
*h::Ext2Send("{PgDn}")
*n::Ext2Send("{Numpad1}")
*e::Ext2Send("{Numpad2}")
*i::Ext2Send("{Numpad3}")
*o::Ext2Send("{NumpadEnter}")
*'::Ext2Text("'")
*\::Ext2Text(":")

*z::Ext2Send("^z")
*x::Ext2Send("^x")
*c::Ext2Send("^c")
*v::Ext2Send("^v")
*k::Ext2Text(",")
*m::Ext2Send("{Numpad0}")
*,::Ext2Send("{Numpad0}")
*.::Ext2Send("{NumpadDot}")
*/::Ext2Send("{NumpadDiv}")

*Space::Ext2Send("{Space}")
*Enter::Ext2Send("{NumpadEnter}")

*d::
*b:: { ; unassigned: swallow the key
}
;; }}} = END: Extend2 Layer ==================================================

;; {{{ = Extend Layer ========================================================
#HotIf !WinActive("ahk_exe msrdc.exe") && GetKeyState("SC03A", "P")

;; {{{ - Function Row: Multimedia --------------------------------------------
*Esc::SetCapsLockState(GetKeyState("CapsLock", "T") ? "AlwaysOff" : "AlwaysOn")
*F1::ExtSend("{Media_Play_Pause}")
*F2::ExtSend("{Media_Prev}")
*F3::ExtSend("{Media_Next}")
*F4::ExtSend("{Media_Stop}")
*F5::ExtSend("{Volume_Mute}")
*F6::ExtSend("{Volume_Down}")
*F7::ExtSend("{Volume_Up}")
*F8::ExtSend("{Launch_Media}")
*F9::ExtSend("{Browser_Home}")
*F10::ExtSend("{Browser_Search}")
*F11::ExtSend("{Launch_App1}")
*F12::ExtSend("{Launch_App2}")
;; }}} - END: Function Row ---------------------------------------------------

;; {{{ - Number Row: F# keys -------------------------------------------------
*1::ExtSend("{F1}")
*2::ExtSend("{F2}")
*3::ExtSend("{F3}")
*4::ExtSend("{F4}")
*5::ExtSend("{F5}")
*6::ExtSend("{F6}")
*7::ExtSend("{F7}")
*8::ExtSend("{F8}")
*9::ExtSend("{F9}")
*0::ExtSend("{F10}")
*-::ExtSend("{F11}")
*=::ExtSend("{F12}")
;; }}} - END: Number Row -----------------------------------------------------

;; {{{ - Navigation & Editing ------------------------------------------------
*q::ExtSend("{Esc}")
*f::ExtSend("{Browser_Back}")
*p::ExtSend("{Browser_Forward}")
*j::ExtSend("{PgUp}")
*l::ExtSend("{Home}")
*u::ExtSend("{Up}")
*y::ExtSend("{End}")
*;::ExtSend("{Delete}")
*[::ExtSend("{Esc}")
*]::ExtSend("{Insert}")

*h::ExtSend("{PgDn}")
*n::ExtSend("{Left}")
*e::ExtSend("{Down}")
*i::ExtSend("{Right}")
*o::ExtSend("{BackSpace}")
*'::ExtSend("{AppsKey}")
*\::ExtSend("{Browser_Favorites}")
*/::ExtCompose()

*z::ExtSend("^z")
*x::ExtSend("^x")
*c::ExtSend("^c")
*v::ExtSend("^v")

*Space::ExtSend("{Enter}")
*Enter::ExtSend("{PrintScreen}")
;; }}} - END: Navigation & Editing -------------------------------------------

;; {{{ - Home Row Modifiers --------------------------------------------------
*a::ExtMod("LAlt", true)
*a up::ExtMod("LAlt", false)
*r::ExtMod("LWin", true)
*r up::ExtMod("LWin", false)
*s::ExtMod("LShift", true)
*s up::ExtMod("LShift", false)
*t::ExtMod("LCtrl", true)
*t up::ExtMod("LCtrl", false)
;; }}} - END: Home Row Modifiers ---------------------------------------------

;; {{{ - Unassigned ----------------------------------------------------------
;; Former mouse keys and `, free for reassignment. Swallowed so Extend never
;; types a character (noop on linux). Extend2 falls through to these.
*SC029::  ; ` by scan code (a backtick is AHK's escape character)
*w::
*g::
*d::
*b::
*k::
*m::
*,::
*.:: { ; unassigned: swallow the key
}
;; }}} - END: Unassigned -----------------------------------------------------

#HotIf !WinActive("ahk_exe msrdc.exe")
;; }}} = END: Extend Layer ===================================================
