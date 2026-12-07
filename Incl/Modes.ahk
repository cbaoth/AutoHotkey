; Modes.ahk: Sway-style mode keys (same keys as in the linux sway config)
;
;   Win-x            window mode: close, kill, resize (a/s/w/r = left/right/up/down, WASD positions)
;   Win-Esc          system mode: lock, reload, sign-out, keep-awake, suspend/hibernate/reboot/shutdown
;   Win-Shift-Space  run mode: run dialog, editor, shells, password manager (was Win-r)
;
; A mode shows an overlay (fixed at the bottom of the monitor of the active window, click-through, never
; takes the focus) with a timeout bar, and collects keys with ONE InputHook for the whole time it is open,
; so no key can slip through to the focused window between two key presses. Unknown keys are swallowed
; (the mode stays open), Esc or the timeout close it.
; Dangerous actions (sign-out, reboot, shutdown) ask for a confirmation like on sway: the same key again
; or Enter confirms, Esc or the timeout cancels.
; Windows-only extras (power profiles, GPU monitor, ...) live on keys that sway does not use.
; Reference: dotfiles home/.config/sway/config.d/40-keybindings.conf (Meta Modes)
;
; A mode is described by a spec object:
;   title, kind ("normal" blue, "danger" yellow, "confirm" red), lines (Array of text lines),
;   onKey(char) and optionally onEnter. Both return "stay" (keep the mode open), "done" (close it),
;   a Func (close the mode, then call it; its result may be another spec) or another spec (shown next).

;; {{{ = Config ==============================================================
global MODE_TIMEOUT := 5 ; sec, like $mode_timeout_secs on sway
global MODE_ACCENTS := Map("normal", "7AA2F7", "danger", "E0AF68", "confirm", "F7768E")
;; }}} = END: Config =========================================================

;; {{{ = Engine ==============================================================
class ModeOverlay {
  __New(spec) {
    accent := MODE_ACCENTS.Has(spec.kind) ? MODE_ACCENTS[spec.kind] : MODE_ACCENTS["normal"]
    ; E0x08000000 = never activated, E0x20 = click-through
    this.gui := Gui("+AlwaysOnTop -Caption +ToolWindow +Border +E0x08000020")
    this.gui.BackColor := "1A1B26"
    this.gui.MarginX := 18
    this.gui.MarginY := 12
    this.gui.SetFont("s11 bold c" accent, "Segoe UI")
    this.gui.Add("Text", "w620", spec.title)
    this.gui.SetFont("s10 norm cC0CAF5", "Segoe UI")
    for line in spec.lines
      this.gui.Add("Text", "w620 y+4", line)
    this.bar := this.gui.Add("Progress", "w620 h4 y+10 -Theme Background2A2B3D c" accent, 100)
    this.gui.Show("Hide AutoSize")
    ; Bottom center of the monitor of the active window (fixed, does not follow the mouse)
    MonitorGetWorkArea(ModeMonitorOf(WinExist("A")), &l, &t, &r, &b)
    this.gui.GetPos(, , &w, &h)
    WinMove(l + (r - l - w) // 2, b - h - Round(24 * A_ScreenDPI / 96), , , this.gui)
    this.gui.Show("NA")
  }

  ;; fraction: 1 = full timeout left, 0 = expired
  SetProgress(fraction) {
    this.bar.Value := Round(Max(0, Min(1, fraction)) * 100)
  }

  Destroy() {
    this.gui.Destroy()
  }
}

ModeMonitorOf(hwnd) {
  try {
    WinGetPos(&x, &y, &w, &h, hwnd)
    cx := x + w // 2
    cy := y + h // 2
    loop MonitorGetCount() {
      MonitorGet(A_Index, &l, &t, &r, &b)
      if (cx >= l && cx < r && cy >= t && cy < b)
        return A_Index
    }
  }
  return MonitorGetPrimary()
}

;; Wait (briefly) until Win is released, otherwise keys like Win-a/s would still trigger the desktop hotkeys
ModeWaitWinRelease() {
  KeyWait("LWin", "T1")
  KeyWait("RWin", "T1")
}

ModeRun(spec) {
  while IsObject(spec)
    spec := ModeRunOnce(spec)
}

;; Show one spec until a key decides, then return what comes next (another spec or "")
ModeRunOnce(spec) {
  static active := false
  if active
    return ""
  active := true
  total := MODE_TIMEOUT * 1000
  deadline := A_TickCount + total
  decided := false
  result := "done"
  ov := 0
  ih := 0

  OnChar(hook, char) {
    if decided
      return
    r := spec.onKey.Call(char)
    if (IsObject(r) || r = "done") {
      decided := true
      result := r
      hook.Stop()
    } else {
      deadline := A_TickCount + total ; any known key restarts the timeout
    }
  }

  Tick() {
    remain := deadline - A_TickCount
    if (remain <= 0) {
      ih.Stop()
      return
    }
    ov.SetProgress(remain / total)
  }

  try {
    ov := ModeOverlay(spec) ; shown at once, keys are only collected after the hotkey's Win is released
    ModeWaitWinRelease()
    deadline := A_TickCount + total
    ih := InputHook("", "{Escape}{Enter}")
    ih.OnChar := OnChar
    ih.Start()
    SetTimer(Tick, 50)
    ih.Wait()
    if (!decided && ih.EndReason = "EndKey" && ih.EndKey = "Enter" && spec.HasOwnProp("onEnter"))
      result := spec.onEnter
  } finally {
    SetTimer(Tick, 0)
    if ih
      ih.Stop()
    if ov
      ov.Destroy()
    active := false
  }
  if (result is Func) {
    ; A failed or cancelled action (e.g. a rejected elevation prompt) only gets a short hint
    try {
      return result.Call()
    } catch as e {
      ToolTip("Action failed or was cancelled:`n" StrSplit(e.Message, "`n")[1])
      RemoveToolTipDelay(3)
      return ""
    }
  }
  return IsObject(result) ? result : ""
}

;; Confirmation spec: the same key again or Enter runs action (a Func), Esc or the timeout cancel
ModeConfirmSpec(title, key, action) {
  return {title: title, kind: "confirm"
    , lines: ["Confirm: [" key "] again or [Enter]", "Cancel: [Esc] · timeout"]
    , onKey: (k) => (k == key ? action : "stay")
    , onEnter: action}
}
;; }}} = END: Engine =========================================================

;; {{{ = Helpers =============================================================
ScService(action, name) {
  try {
    if (A_IsAdmin) {
      RunWait(A_ComSpec ' /c sc ' action ' ' name ' & timeout 3')
    } else {
      RunWait('*RunAs ' A_ComSpec ' /c sc ' action ' ' name ' & timeout 3')
    }
  } catch as e {
    MsgBox("Failed to " action " service '" name "':`n`n" type(e) " in " e.What ", which was called at line " e.Line)
    return -1
  }
  return 0
}

;; Resize a window by a delta in px (not for maximized/minimized windows), like sway's `resize`:
;; an edge that touches the work area stays put, with both or neither edge touching it the window
;; resizes around its center (per axis).
ModeResizeWindow(hwnd, dw, dh) {
  SetWinDelay(-1) ; no 100 ms pause after each move
  if !WinExist(hwnd) || WinGetMinMax(hwnd) != 0
    return
  WinGetPos(&x, &y, &w, &h, hwnd)
  MonitorGetWorkArea(ModeMonitorOf(hwnd), &l, &t, &r, &b)
  nw := Max(w + dw, 100)
  nh := Max(h + dh, 100)
  WinMove(x + ModeAnchorShift(x, w, nw - w, l, r), y + ModeAnchorShift(y, h, nh - h, t, b), nw, nh, hwnd)
}

;; How far the window start moves for a size change delta on one axis (lo/hi = work area bounds)
ModeAnchorShift(pos, size, delta, lo, hi) {
  static tolerance := 16 ; frames have invisible borders
  atLo := pos <= lo + tolerance
  atHi := pos + size >= hi - tolerance
  if (atLo && !atHi)
    return 0
  if (atHi && !atLo)
    return -delta
  return -delta // 2
}

;; Lock, then suspend (hibernate = 0 or 1), like sway
ModeSuspend(hibernate) {
  DllCall("LockWorkStation")
  Sleep(500)
  ; Args: bHibernate, bForce, WakeupEventsDisabled
  ; https://learn.microsoft.com/en-us/windows/win32/api/powrprof/nf-powrprof-setsuspendstate
  ; Hibernate might need one time enabling via: powercfg.exe /hibernate on
  DllCall("PowrProf\SetSuspendState", "int", hibernate, "int", 0, "int", 0)
}

ModeReloadScript() {
  ToolTip("Restarting ..")
  Sleep(250)
  Reload()
}

;; Power profiles, GPU monitor and Cold Turkey only exist on the home workstation
ModeIsMotoko() {
  return StrLower(A_ComputerName) = "motoko"
}
;; }}} = END: Helpers ========================================================

;; {{{ = Window Mode (Win-x) =================================================
#HotIf !WinActive("ahk_exe msrdc.exe")

#x::WindowMode()

WindowMode() {
  hwnd := WinExist("A") ; the window the mode acts on, even if focus changes meanwhile
  ModeRun({title: "Window", kind: "normal"
    , lines: ["General: [c]lose · force-[k]ill", "Resize: [a] [s] [w] [r], [Shift] 10 px steps"]
    , onKey: WindowModeKey.Bind(hwnd)})
}

WindowModeKey(hwnd, key) {
  switch key {
    case "c": return () => WinClose(hwnd)
    case "k": return () => WinKill(hwnd)
    ; Resize keys stay in the mode (repeatable): a = shrink width, s = grow width, w = grow height, r = shrink height
    case "a": ModeResizeWindow(hwnd, -100, 0)
    case "s": ModeResizeWindow(hwnd, 100, 0)
    case "w": ModeResizeWindow(hwnd, 0, 100)
    case "r": ModeResizeWindow(hwnd, 0, -100)
    case "A": ModeResizeWindow(hwnd, -10, 0)
    case "S": ModeResizeWindow(hwnd, 10, 0)
    case "W": ModeResizeWindow(hwnd, 0, 10)
    case "R": ModeResizeWindow(hwnd, 0, -10)
  }
  return "stay"
}
;; }}} = END: Window Mode ====================================================

;; {{{ = System Mode (Win-Esc) ===============================================
#Esc::SystemMode()

SystemMode() {
  ModeRun(SystemModeSpec())
}

SystemModeSpec() {
  lines := ["Session: [l]ock · reload-[c]onfigure · sign-out [X]"
    , "Awake: keep-[a]wake · 30 min [A]uto-off"
    , "Power: [S]uspend · [H]ibernate · [R]eboot · shut[D]own"]
  lines.Push(ModeIsMotoko()
    ? "Windows: power profile [1] ultra · [2] high · [3] balanced · [4] saver · [p] list · [g]pu usage · cold-[t]urkey restart"
    : "Windows: [p] list power profiles")
  return {title: "System", kind: "danger", lines: lines, onKey: SystemModeKey}
}

SystemModeKey(key) {
  switch key {
    case "l": return () => DllCall("LockWorkStation")
    case "c": return ModeReloadScript
    case "X": return ModeConfirmSpec("Sign out?", "X", () => Shutdown(0))
    case "a": return () => stayAwakeToggle()
    case "A": return () => stayAwakeToggle(30)
    case "S": return () => ModeSuspend(0)
    case "H": return () => ModeSuspend(1)
    case "R": return ModeConfirmSpec("Reboot?", "R", () => Shutdown(2))
    case "D": return ModeConfirmSpec("Shut down?", "D", () => Shutdown(9))
    ; Windows-only: p lists the power schemes (then back to the mode)
    case "p": return () => (RunWait(A_ComSpec ' /c powercfg /list & timeout 5'), SystemModeSpec())
  }
  if ModeIsMotoko() {
    switch key {
      case "1", "2", "3", "4": return () => activatePowerSchemeByLevel(key)
      case "g": return () => RunWait(A_ComSpec ' /c nvidia-smi --query-gpu=utilization.gpu,memory.used --format=csv -l 1')
      ; Restart Cold Turkey service (e.g. in case WMI Provider Host is eating all CPU), starts even if stop failed
      case "t": return () => (ScService("stop", "Power_a17007"), ScService("start", "Power_a17007"))
    }
  }
  return "stay"
}
;; }}} = END: System Mode ====================================================

;; {{{ = Run Mode (Win-Shift-Space) ==========================================
;; Replaces the former Win-r sequence (Win-r is free, sway has no use for it). Also takes over the
;; keyboard layout switch that Windows binds to Win-Shift-Space.
#+Space::RunMode()

RunMode() {
  ModeRun({title: "Run", kind: "normal"
    , lines: ["Apps: [e] vs-code · [k] keepassxc"
      , "Shell: [r] run dialog · [p] powershell · [P] as admin · [c] cmd · [C] as admin"]
    , onKey: RunModeKey})
}

RunModeKey(key) {
  home := EnvGet("USERPROFILE")
  switch key {
    case "r": return () => ComObject("Shell.Application").FileRun()
    case "e": return () => focusOrRun("code.exe")
    case "k": return () => focusOrRun("C:\Program Files\KeePassXC\KeePassXC.exe")
    case "p": return () => Run('powershell.exe -NoExit -Command Set-Location "' home '"')
    case "P": return () => Run('*RunAs powershell.exe -NoExit -Command Set-Location "' home '"')
    case "c": return () => Run(A_ComSpec ' /K cd /d "' home '"')
    case "C": return () => Run('*RunAs "' A_ComSpec '" /K cd /d "' home '"')
  }
  return "stay"
}
;; }}} = END: Run Mode =======================================================

;; {{{ = Keys Mode (Win-/) ===================================================
#/::KeysMode()

KeysMode() {
  ModeRun({title: "Keys", kind: "normal"
    , lines: ["Caps lock: [c] on · [C] off", "Other: [p] print screen"]
    , onKey: KeysModeKey})
}

KeysModeKey(key) {
  switch key {
    case "c": return () => SetCapsLockState("On")
    case "C": return () => SetCapsLockState("Off")
    case "p": return () => SendInput("{PrintScreen}")
  }
  return "stay"
}
;; }}} = END: Keys Mode ======================================================

#HotIf !WinActive("ahk_exe msrdc.exe")
