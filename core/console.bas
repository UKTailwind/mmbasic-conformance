' REQ: none
' DIALECT: any
' COVERS: INPUT LINE-INPUT INKEY$ ON-KEY
' The runner types the ANSWER of the same name when it sees "#CT ASK name".
' ANSWER name: Fred
' ANSWER nums: 12, 3.5
' ANSWER line: hello, world
' ANSWER key: x\
' ANSWER onkey: z\
Option Explicit
ct_begin "console"
Dim Integer n, t0, hit
Dim Float x
Dim String s$, k$

Print "#CT ASK name"
Input s$
ct_eq_s "INPUT of a string", s$, "Fred"

Print "#CT ASK nums"
Input "two numbers"; n, x
ct_eq_i "INPUT with a prompt: the integer", n, 12
ct_eq_f "INPUT with a prompt: the float", x, 3.5, 1e-12

Print "#CT ASK line"
Line Input "a line: ", s$
ct_eq_s "LINE INPUT keeps the comma", s$, "hello, world"

' what is left in the input after a line has been typed and taken
Pause 300
k$ = ""
Do
  s$ = Inkey$
  If s$ <> "" Then k$ = k$ + Str$(Asc(s$)) + " "
Loop Until s$ = ""
ct_eq_s "nothing is left in the input after a typed line", k$, ""
ct_eq_s "INKEY$ with nothing typed", Inkey$, ""
Print "#CT ASK key"
t0 = Timer
k$ = ""
Do While k$ = "" And Timer - t0 < 3000
  k$ = Inkey$
Loop
ct_eq_s "INKEY$ returns the key", k$, "x"

hit = 0
On Key keyed
Print "#CT ASK onkey"
t0 = Timer
Do While hit = 0 And Timer - t0 < 3000 : Loop
On Key 0
ct_eq_i "ON KEY calls its sub", hit, 1
ct_eq_s "the key is there for the sub to read", k$, "z"

ct_end
End

Sub keyed
  hit = 1
  k$ = Inkey$
End Sub
