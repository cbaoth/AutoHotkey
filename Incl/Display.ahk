; Display.ahk: ;; Some display & graphics related hotkeys

;; SetDPI must be in PATH: https://github.com/imniko/SetDPI
global DP_SETDPI := "SetDpi.exe"

;; {{{ = Hotkeys =============================================================
;; Win-d: display mode (overlay, see Modes.ahk). Only on motoko (needs SetDpi.exe and the dedicated GPU).
;; Changes the display with the mouse pointer in it.
;; TODO more settings (not implemented yet, each with a [key] in the mode once they work):
;; - resolution: 3840 × 2160 [16:9 4K UHD], 3840 × 1600 [24:10 UW4K/WQHD+], 2560 × 1440 [16:9 (W)QHD/1440p]
;;   (https://www.autohotkey.com/boards/viewtopic.php?t=65908)
;; - refresh rate: 60 / 120 / 144 Hz (potentially in combination with the resolution)
;; - output color depth: 8 bpc [24-bit True Color], 10 bpc [30-bit Deep Color]
;; - presets per host (e.g. Regular [3840 × 2160 @120Hz 100%])
#HotIf ModeIsMotoko() && !WinActive("ahk_exe msrdc.exe")
#d::DisplayMode()

DisplayMode() {
  ModeRun({title: "Display", kind: "normal"
    , lines: ["Scale: [1] 100% · [2] 125% · [3] 150% · [4] 175% · [5] 200% · [6] 225%"]
    , onKey: DisplayModeKey})
}

DisplayModeKey(key) {
  static scales := Map("1", 100, "2", 125, "3", 150, "4", 175, "5", 200, "6", 225)
  if scales.Has(key)
    return () => Run(DP_SETDPI " " scales[key])
  return "stay"
}
#HotIf !WinActive("ahk_exe msrdc.exe")
;; }}} = END: Hotkeys ========================================================

; MWAGetMonitorMouseIsIn() ; we didn't actually need the "Monitor = 0"
; {
; 	; get the mouse coordinates first
; 	Coordmode, Mouse, Screen	; use Screen, so we can compare the coords with the sysget information`
; 	MouseGetPos, Mx, My

; 	SysGet, MonitorCount, 80	; monitorcount, so we know how many monitors there are, and the number of loops we need to do
; 	Loop, %MonitorCount%
; 	{
; 		SysGet, mon%A_Index%, Monitor, %A_Index%	; "Monitor" will get the total desktop space of the monitor, including taskbars

; 		if ( Mx >= mon%A_Index%left ) && ( Mx < mon%A_Index%right ) && ( My >= mon%A_Index%top ) && ( My < mon%A_Index%bottom )
; 		{
; 			ActiveMon := A_Index
; 			break
; 		}
; 	}
; 	return ActiveMon
; }

;; Get ID of the display with the mouse pointer in it
; dpGetDisplayIdByMousePosition() {
;     CoordMode, Mouse, Screen
;     hCB := RegisterCallback("dpEP", "F", 4, 0)
;     MouseGetPos %x, %y
;     if DllCall("user32\EnumDisplayMonitors", "Ptr", 0, "Ptr", 0, "Ptr", hCB, "UInt", 0) {
;         r := DllCall("user32\MonitorFromPoint", "Int", x, "Int", y, "UInt", 2)	; MONITOR_DEFAULTTONEAREST
;         Loop, Parse, hList, `n
;             if A_LoopField == r
;                 idx := A_Index
;     }
;     msgbox, hMonitor=%r%`nidx=%idx%`n`n%hList%
;     return
; }

; dpEP(hM, hDC, pRect, arg) {
;     Global hList
;     if !hM
;         return False
;     hList .= hM "`n"
;     return True
; }

; dp_current_scale := 100 ; scale value you are currently in
; dp_next_scale := 125 ; scale value you want to switch to next
; dp_is_scaled := 0

; ; Ctrl + Win + F1 toggles main monitor between 2 scale values
; ^#F1::
; {
;     global is_scaled
;     global next_scale
;     global current_scale

;     if(is_scaled == 0)
;     {
;         Run "SetDpi.exe " next_scale
;     }
;     else
;     {
;         Run "SetDpi.exe " current_scale
;     }
;     is_scaled := !is_scaled
; }

; ; Ctrl + Win + F2 sets 2nd monitor to a scale of 150
; ^#F2::
; {
;     Run "SetDpi.exe 150 2"
; }
