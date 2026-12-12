' probe.bas: what the station is, for the runner's capability set. One "#CT CAP name=value" a line; a value of 0
' or nothing means the station does not have it. Each question is asked under ON ERROR SKIP, so that a firmware
' that does not know the question answers nothing rather than stopping.
Option Explicit
Dim String v$
Dim Integer n

Print "#CT CAP DEVICE=" + MM.Device$
Print "#CT CAP VER=" + Str$(MM.Ver)

n = 0
On Error Skip
n = MM.HRes
Print "#CT CAP DISPLAY=" + Str$(n)
Print "#CT CAP HRES=" + Str$(n)
n = 0
On Error Skip
n = MM.VRes
Print "#CT CAP VRES=" + Str$(n)

n = 0
On Error Skip
n = MM.Info(PSRAM SIZE)
Print "#CT CAP PSRAM=" + Str$(n)

n = 0
On Error Skip
n = MM.Info(CPUSPEED)
Print "#CT CAP CPUSPEED=" + Str$(n)

' the SD card: by writing to it. (MM.INFO(SDCARD) says "Ready" only once the card has been used since start-up.)
On Error Skip
Open "B:/ct_probe.tmp" For Output As #1
If MM.Errno = 0 Then
  Close #1
  Kill "B:/ct_probe.tmp"
  Print "#CT CAP SD=1"
Else
  Print "#CT CAP SD=0"
EndIf
On Error Clear

v$ = ""
On Error Skip
v$ = MM.Info(IP ADDRESS)
If v$ <> "" And v$ <> "0.0.0.0" Then
  Print "#CT CAP WIFI=" + v$
Else
  Print "#CT CAP WIFI=0"
EndIf

' the MATH commands for neural networks (SIGMOID, TANH, SOFTMAX, V_OUTER, CONV2D, POOL; CMM2 branch nn-math,
' December 2026): a firmware without them gives a syntax error here
Dim Float ct_p1(1), ct_p2(1)
On Error Clear
On Error Skip
Math Sigmoid ct_p1(), ct_p2()
If MM.Errno = 0 Then Print "#CT CAP MATHNN=1" Else Print "#CT CAP MATHNN=0"

On Error Clear
Print "#CT CAP FILE=1"
End
