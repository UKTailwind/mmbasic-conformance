' testcard.bas: the picture for the human check (the plan's tier 5), shown by `mmct.py card STATION`.
' What a person confirms: the eight bars are white, yellow, cyan, green, magenta, red, blue and black from the left;
' the grey steps run from black to white; the white frame touches all four edges of the glass; the circle is round;
' the text is sharp and names this station. With "tone" in the command line a quiet tone plays for a second.
' Then it waits (60 s, or the seconds given after "wait") for a key and reports it: press one on the board's own
' keyboard.
Option Explicit
On Error Skip
Option Console Serial
On Error Clear
Dim Integer w = MM.HRes, h = MM.VRes, i, bw, t0, secs = 60
Dim Integer c(7) = (RGB(WHITE), RGB(YELLOW), RGB(CYAN), RGB(GREEN), RGB(MAGENTA), RGB(RED), RGB(BLUE), RGB(BLACK))
Dim String a$ = LCase$(MM.CmdLine$), k$
If Instr(a$, "wait ") > 0 Then secs = Val(Mid$(a$, Instr(a$, "wait ") + 5))

CLS RGB(BLACK)
bw = w \ 8
For i = 0 To 7
  Box i * bw, 0, bw, h \ 3, 0, c(i), c(i)
Next i
bw = w \ 16
For i = 0 To 15
  Box i * bw, h \ 3, bw, h \ 8, 0, RGB(i * 17, i * 17, i * 17), RGB(i * 17, i * 17, i * 17)
Next i
Box 0, 0, w, h, 1, RGB(WHITE)
Circle w \ 2, h * 3 \ 4, h \ 8, 1, 1, RGB(WHITE)
Line w \ 2 - h \ 8, h * 3 \ 4, w \ 2 + h \ 8, h * 3 \ 4, 1, RGB(WHITE)
Line w \ 2, h * 3 \ 4 - h \ 8, w \ 2, h * 3 \ 4 + h \ 8, 1, RGB(WHITE)
Text w \ 2, h \ 3 + h \ 8 + 6, MM.Device$, "CT", 1, 1, RGB(WHITE), RGB(BLACK)
Text w \ 2, h \ 3 + h \ 8 + 8 + MM.FontHeight, "MMBasic " + Str$(MM.Ver) + "   " + Str$(w) + " x " + Str$(h), "CT", 1, 1, RGB(YELLOW), RGB(BLACK)
Text w \ 2, h - 3, "press a key", "CB", 1, 1, RGB(GREEN), RGB(BLACK)

If Instr(a$, "tone") > 0 Then
  On Error Skip 3
  Play Volume 30, 30
  Play Tone 440, 440, 1000
  Print "#CT TONE"
  On Error Clear
EndIf
Print "#CT CARD " + Str$(w) + "x" + Str$(h)
Do While Inkey$ <> "" : Loop
t0 = Timer
Do While k$ = "" And Timer - t0 < secs * 1000
  k$ = Inkey$
Loop
If k$ = "" Then
  Print "#CT KEY none"
Else
  Print "#CT KEY " + Str$(Asc(k$))
EndIf
On Error Skip
Play Volume 100, 100
CLS
End
