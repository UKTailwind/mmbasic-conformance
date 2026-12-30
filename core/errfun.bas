' DIALECT: any
' COVERS: ON-ERROR SUB FUNCTION MM.ERRNO
' ON ERROR given by a FUNCTION, in a statement that began without it, and an error later in that same statement. The
' error went back to a place that the statement had never set, and restarted the board (Colour Maximite 2, RC7 and
' before; found by reading, 30 Dec 2026). It is a module of its own because a firmware with the fault stops here.
Option Explicit
Option Default Float
ct_begin "errfun"
Dim Integer i, n, cnt, calls, g = 77
Dim Float x
Dim String s$

' --- IGNORE and SKIP n in the FUNCTION: the rest of the statement is given up, and the program goes on after it
On Error Abort
x = 5
x = ign() + Asc(1)
n = MM.Errno <> 0
On Error Abort
ct_eq_i "IGNORE in a FUNCTION: the error after it is noted", n, 1
ct_eq_i "the statement did nothing", x, 5
x = skp(5) + Asc(1)
n = MM.Errno <> 0
On Error Abort
ct_eq_i "SKIP 5 in a FUNCTION: the error after it is noted", n, 1
ct_eq_i "that statement did nothing", x, 5
x = ign() + 3
On Error Abort
ct_eq_i "with no error the statement is done", x, 4

' --- the same as a SUB's argument, in another FUNCTION's argument, in an IF and in a loop
cnt = 0
twoargs ign(), "x" + 1
On Error Abort
ct_eq_i "as a SUB's argument: the SUB did not run", cnt, 0
x = plus(plus(ign(), 1), Asc(1))
On Error Abort
ct_eq_i "inside two FUNCTIONs' arguments", x, 4
n = 1
If ign() + Asc(1) Then n = 2
On Error Abort
ct_eq_i "in a one-line IF: its THEN is not run", n, 1
n = 0
If zero() Then
  n = 1
ElseIf Asc(1) Then
  n = 2
EndIf
On Error Abort
ct_eq_i "in an ELSEIF after it: that arm is run, not the one before", n, 2
n = 0 : calls = 0
For i = 1 To 200
  x = 5
  x = plus(ign(), Asc(1))
  If MM.Errno <> 0 And x = 5 Then n = n + 1
  On Error Abort
Next i
ct_eq_i "200 times in a loop", n, 200
ct_eq_i "and the FUNCTION was called once each time", calls, 200

' --- inside a SUB and a FUNCTION: their locals are there, and each returns once
cnt = 0
n = 0 : insub 3
ct_eq_i "in a SUB: its locals are there", n, 10
ct_eq_i "it returned once", cnt, 1
ct_eq_i "in a FUNCTION's body", infun(4), 11
inlocal
ct_eq_i "in a LOCAL's LENGTH: the LOCAL did not run a second time", Instr(LCase$(s$), "already"), 0
GoSub one
ct_eq_i "a GOSUB returns once after it", cnt, 2
ct_eq_i "the variables are there after it", g, 77

' --- ABORT in a FUNCTION, in a statement that began under IGNORE; and one that puts SKIP on and off itself
On Error Ignore
x = abo() + 2
ct_eq_i "ABORT in a FUNCTION: its value is right", x, 3
On Error Abort
x = tidy() + 2
ct_eq_i "a FUNCTION that skips its own error", x, 6
s$ = Mid$("abcdef", tidy(), 1)
ct_eq_s "and as an argument", s$, "d"
ct_end
End

one:
cnt = cnt + 1
Return

Sub insub(v)
  Local Integer q = 7
  x = ign() + Asc(1)
  On Error Abort
  n = q + v
  cnt = cnt + 1
End Sub

Sub inlocal
  Local String c Length ign(), d Length g - 100
  s$ = MM.ErrMsg$
  On Error Abort
End Sub

Sub twoargs(u, v)
  cnt = cnt + u + v
End Sub

Function infun(v)
  Local Integer q = 7
  x = ign() + Asc(1)
  On Error Abort
  infun = q + v
End Function

Function zero()
  On Error Ignore
  zero = 0
End Function

Function ign()
  calls = calls + 1
  On Error Ignore
  ign = 1
End Function

Function skp(k)
  On Error Skip k
  skp = 1
End Function

Function abo()
  abo = 1
  On Error Abort
End Function

Function tidy()
  On Error Skip
  Error "inner"
  On Error Abort
  tidy = 4
End Function

Function plus(u, v)
  plus = u + v
End Function
