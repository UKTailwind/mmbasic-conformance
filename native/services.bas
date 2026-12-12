' REQ: LOADER FILE
' DIALECT: any
' COVERS: RUN
' TIME: 180
' The services a loadable program calls, each group tested by a section of svctest.app (native/svctest.c). The
' program prints its own results (the lines numbered a1, a2 ...) and adds a line for each section it finishes to
' svctest.res, which is read here.
' AUX: out/@CTFAMILY@/svctest.app
Option Explicit
ct_begin "services"
Dim Integer res_p, res_f, res_s

On Error Skip
Kill "svctest.res"
On Error Clear

section "time", 6
section "memory", 12
section "maths", 15
section "files", 45
section "video", 8
section "audio", 0
section "input", 6
' two free pins, then SDA and SCL for I2C2, then RX, TX and SCK for SPI, then an analogue pin
' (a CMM2's buses have fixed pins: I2C2 on GP14/15, SPI on GP18-20, COM1 on GP0/1; PWM is GP2-5's, GP26 is analogue)
If ct_family$ = "cmm2" And ct_free%("GP0,GP1,GP2,GP3,GP14,GP15,GP18,GP19,GP20,GP26") Then
  section "io 2 3 14 15 20 19 18 26", 21
ElseIf ct_family$ <> "cmm2" And ct_free%("GP0,GP1,GP6,GP7,GP4,GP3,GP2,GP43") Then
  section "io 0 1 6 7 4 3 2 43", 24
Else
  ct_skip "svctest io", "the profile does not list the pins as free (GP0-GP4, GP6, GP7, GP43; a CMM2: GP0-GP3, GP14, GP15, GP18-GP20, GP26)"
EndIf
section "net", 2

Kill "svctest.res"
ct_end
End

Sub section(a$, least%)
  Local String name$ = a$
  If Instr(a$, " ") > 0 Then name$ = Left$(a$, Instr(a$, " ") - 1)
  ct_run "svctest.app", a$
  If MM.Errno <> 0 Then
    ct_fail "svctest " + name$, "RUN gave [" + Left$(MM.ErrMsg$, 80) + "]"
    On Error Clear
    Exit Sub
  EndIf
  lookup name$
  If res_p < 0 Then
    ct_fail "svctest " + name$, "it did not finish"
  ElseIf res_f > 0 Or res_p < least% Then
    ct_fail "svctest " + name$, "pass=" + Str$(res_p) + " fail=" + Str$(res_f) + " wanted at least " + Str$(least%)
  Else
    ct_ok "svctest " + name$ + ": finished, nothing failed"
  EndIf
End Sub

Sub lookup(name$)
  Local String l$
  Local Integer i
  res_p = -1 : res_f = 0 : res_s = 0
  On Error Skip
  Open "svctest.res" For Input As #9
  If MM.Errno <> 0 Then
    On Error Clear
    Exit Sub
  EndIf
  Do While Not Eof(#9)
    Line Input #9, l$
    If Left$(l$, Len(name$) + 1) = name$ + " " Then
      l$ = Mid$(l$, Len(name$) + 2)
      res_p = Val(l$)
      i = Instr(l$, " ")
      l$ = Mid$(l$, i + 1)
      res_f = Val(l$)
      i = Instr(l$, " ")
      res_s = Val(Mid$(l$, i + 1))
    EndIf
  Loop
  Close #9
End Sub
