' linecount.bas: the number of lines in each .bas file of a folder. Usage: RUN "linecount.bas", "A:/"
Option Explicit
Dim String d$, f$, l$, names$(200)
Dim Integer n, i, c
Dim String home$ = Cwd$
d$ = MM.CmdLine$
If d$ = "" Then d$ = "A:/"
ChDir d$
f$ = Dir$("*.bas", FILE)
Do While f$ <> "" And n < 200
  names$(n) = f$
  n = n + 1
  f$ = Dir$()
Loop
For i = 0 To n - 1
  c = 0
  Open names$(i) For Input As #1
  Do While Not Eof(#1)
    Line Input #1, l$
    c = c + 1
  Loop
  Close #1
  Print "#LC " + Str$(c) + " " + d$ + names$(i)
Next i
ChDir home$
End
