' REQ: DISPLAY CMD:MODE
' REQ picomite: CMD:TILE
' DIALECT: any
' COVERS: MODE CLS PIXEL( MM.INFO(-MODE
' PicoMite: for the VGA and HDMI builds (the ones with TILE), where a program may change the mode: on an LCD build
' MODE is "Invalid in a program". CMM2: MODE mode, depth. The mode is put back at the end.
Option Explicit
On Error Skip
Option Console Serial
On Error Clear
ct_begin "modes"
Dim Integer i, w0, h0, bad, m = &HFFFFFF
Dim Integer cols(7) = (RGB(BLACK), RGB(RED), RGB(GREEN), RGB(BLUE), RGB(YELLOW), RGB(CYAN), RGB(255, 0, 255), RGB(WHITE))
Dim String s$

w0 = MM.HRes : h0 = MM.VRes
If ct_family$ = "cmm2" Then
  s$ = Str$(MM.Info(MODE))                 ' "1.8": mode 1, 8 bits a pixel
  Mode 2, 16
  Pause 5000                               ' (a monitor's time to find the new picture)
  ct_eq_i "mode 2 is 640 wide", MM.HRes, 640
  ct_eq_i "mode 2 is 400 high", MM.VRes, 400
  ct_eq_s "MM.INFO(MODE) is the mode and its depth", Str$(MM.Info(MODE)), "2.16"
Else
  Mode 2
  ct_eq_i "mode 2 is 320 wide", MM.HRes, 320
  ct_eq_i "mode 2 is 240 high", MM.VRes, 240
EndIf
bad = 0
For i = 0 To 7
  Pixel 20 + i, 20, cols(i)
  If (Pixel(20 + i, 20) And m) <> (cols(i) And m) Then bad = bad + 1
Next i
ct_eq_i "mode 2: the eight pure colours read back as written", bad, 0
CLS RGB(BLUE)
ct_eq_i "mode 2: cls in a colour", Pixel(100, 100) And m, RGB(BLUE) And m
CLS
If ct_family$ = "cmm2" Then
  Pause 5000
  Mode 7, 8
  Pause 5000
  ct_eq_i "mode 7 is 320 wide", MM.HRes, 320
  ct_eq_i "mode 7 is 240 high", MM.VRes, 240
  Mode Int(Val(s$)), Val(Mid$(s$, Instr(s$, ".") + 1))
  Pause 5000
  ct_eq_s "the first mode and depth are back", Str$(MM.Info(MODE)), s$
Else
  Mode 1
EndIf
ct_eq_i "back to the first width", MM.HRes, w0
ct_eq_i "back to the first height", MM.VRes, h0
On Error Skip
Mode 99
ct_err "a mode that does not exist", ""

CLS
ct_end
End
