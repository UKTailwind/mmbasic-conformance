' REQ: FILE
' DIALECT: cmm2
' COVERS: SAVE-CONTEXT LOAD-CONTEXT
' SAVE CONTEXT [CLEAR] and LOAD CONTEXT [KEEP] (CMM2, from 8.00.00RC7). Up to 8.00.00RC7 LOAD CONTEXT gave the globals each
' other's places, so in a loop NEXT added to another variable, and LOOP tested one: a FOR or DO ended early, an array or a
' string was spoilt, or the board restarted.
' The places settle at the first LOAD, so the GOSUB mix changes them about before each loop: without it all of this passes on
' the old firmware.
' Nothing may be reported between SAVE and LOAD CONTEXT: the ct_ counters are globals too, and go back with the rest.
Type pt
  x As Integer
  n As String Length 12
End Type
Option Explicit
Option Default None
ct_begin "context"
Dim Integer a = 100, b = 200, c = 300, i, j, n, m(5), h(9), k(2, 3), h0, h1, got
Dim Float q = 2.5, r(4), t
Dim String s$ = "a string longer than sixteen", d$ Length 8 = "short", w$(3) Length 20, x$, u$
Dim p As pt, pp(3) As pt
Const cn = 77, cs$ = "constant"
setvars

' --- the values: every kind of variable, changed after the save, comes back
Save Context
a = 1 : h(9) = 1 : k(2, 3) = 1 : q = 1 : r(4) = 1 : s$ = "1" : d$ = "1" : w$(3) = "1" : p.x = 1 : p.n = "1" : pp(3).x = 1 : pp(3).n = "1"
Load Context
ct_eq_s "every kind of variable has its saved value", all$(), want$()

' --- one that went, one of another size, one that came
Save Context
Erase h, s$, k
Dim Integer h(20), late = 5
Dim Float k = 1.5
Load Context
ct_eq_s "erased or made again another size: as saved", all$(), want$()
ct_eq_i "an array's size is the saved one", Bound(h()), 9
On Error Skip
i = late
ct_err "a global made after the save has gone", "declared"

' --- loops: the counter, and what lies around it
GoSub mix
For i = 1 To 4
  Save Context
  Load Context
  Inc n
Next i
ct_eq_i "FOR with an integer: four times", n * 10 + i, 45
ct_eq_s "and nothing else changed", all$(), want$()
GoSub mix
For t = 1 To 3 Step 0.5
  Save Context
  Load Context
  Inc n
Next t
ct_eq_i "FOR with a float and STEP: five times", n, 5
GoSub mix
For i = 1 To 3
  For j = 3 To 1 Step -1
    Save Context
    Load Context
    Inc n
  Next j
Next i
ct_eq_i "FOR in a FOR: nine times", n * 100 + i * 10 + j, 940
GoSub mix
For m(2) = 1 To 3
  Save Context
  Load Context
  Inc n
Next m(2)
ct_eq_i "FOR with an array's element", n * 10 + m(2), 34
GoSub mix
For p.x = 1 To 3
  Save Context
  Load Context
  Inc n
Next p.x
ct_eq_i "FOR with a structure's member", n * 10 + p.x, 34
p.x = 5
GoSub mix
For i = 1 To 5
  Save Context
  i = 4
  Load Context
  Inc n
Next i
ct_eq_i "FOR goes on from the saved value", n, 5
GoSub mix
i = 1
Do While i <= 4
  Save Context
  Load Context
  Inc i : Inc n
  If n > 20 Then Exit Do
Loop
ct_eq_i "DO WHILE", n * 10 + i, 45
GoSub mix
i = 1
Do Until i > 4
  Save Context
  Load Context
  Inc i : Inc n
  If n > 20 Then Exit Do
Loop
ct_eq_i "DO UNTIL", n * 10 + i, 45
GoSub mix
i = 1
Do
  Save Context
  Load Context
  Inc i : Inc n
  If n > 20 Then Exit Do
Loop Until i > 4
ct_eq_i "LOOP UNTIL", n * 10 + i, 45
ct_eq_s "and nothing else changed after all of these", all$(), want$()

' --- SAVE CONTEXT CLEAR: the globals go, a loop that is running does not lose its counter
GoSub mix
For i = 1 To 4
  Save Context Clear
  Load Context
  Inc n
Next i
ct_eq_i "SAVE CONTEXT CLEAR in a FOR", n * 10 + i, 45
GoSub mix
i = 1
Do While i <= 4
  Save Context Clear
  Dim Integer other(3), another = 9, i = 100            ' (other variables in the places that are free now)
  Load Context
  Inc i : Inc n
  If n > 20 Then Exit Do
Loop
ct_eq_i "SAVE CONTEXT CLEAR in a DO, and other variables made", n * 10 + i, 45
GoSub mix
For i = 1 To 4
  Save Context Clear
  Dim Integer other(3), another = 9, i = 100
  Load Context
  Inc n
Next i
ct_eq_i "the same in a FOR", n * 10 + i, 45
ct_eq_s "and nothing else changed", all$(), want$()

' --- a FOR whose counter is in the memory that goes has ended
GoSub mix
For m(1) = 1 To 3
  Save Context Clear
  Load Context
  On Error Skip
Next m(1)
ct_err "NEXT after SAVE CONTEXT CLEAR took its array", "FOR"
ct_eq_s "and nothing was written there", all$(), want$()

' --- SUBs: locals, a parameter that is a global, STATIC
GoSub mix
insub n
ct_eq_i "in a SUB, a local FOR and the caller's global", n, 3
got = count() : got = count()
Save Context
got = count()
Load Context
got = count()
ct_eq_i "STATIC goes back with the rest", got, 3

' --- where a variable that they would delete is still being used: errors, and nothing has been deleted
On Error Skip
Kill "A:/.vars"
On Error Clear
got = infun(1)
ct_eq_s "SAVE CONTEXT CLEAR in a FUNCTION", u$, "Invalid in a function"
got = 0
On Error Skip
Open "A:/.vars" For Input As #1
If MM.Errno = 0 Then got = 1 : Close #1
On Error Clear
ct_eq_i "and nothing was saved", got, 0
Save Context
got = infun(2)
ct_eq_s "LOAD CONTEXT in a FUNCTION", u$, "Invalid in a function"
m(1) = infun(3)
ct_eq_i "SAVE CONTEXT alone is allowed in one", m(1), 3
withpar n, m()
ct_true "SAVE CONTEXT CLEAR in a SUB that was given a global", Instr(u$, "in use by a subroutine") > 0
Save Context
Dim Integer late(3) = (1, 2, 3, 4)
withpar2 late()
ct_true "LOAD CONTEXT that would delete a SUB's argument", Instr(u$, "LATE is in use by a subroutine") > 0
ct_eq_i "and it is still there", late(3), 4
Erase late
Kill "A:/.vars"                                         ' (not LOAD CONTEXT: these were reported after the SAVE)
ct_eq_s "all the others are as they were", all$(), want$()

' --- KEEP
Save Context
a = 1
Load Context Keep
If a <> 100 Then ct_fail "KEEP: loaded", Str$(a)       ' (reported only if wrong: the next LOAD takes the counters back)
a = 2
Load Context
ct_eq_i "KEEP: loaded, and loaded again", a, 100
On Error Skip
Load Context
ct_err "without KEEP it can be loaded once", "No context"

' --- a file that is not right changes nothing
Save Context
cut "A:/.vars", 600
a = 101
On Error Skip
Load Context
ct_err "a file cut short", "Invalid context"
ct_eq_i "and the variables are as they were", a, 101
a = 100
ct_eq_s "all of them", all$(), want$()
Kill "A:/.vars"
Open "A:/.vars" For Output As #1
Print #1, "this is not a context file at all"
Close #1
On Error Skip
Load Context
ct_err "a file of something else", "Invalid context"
Kill "A:/.vars"

' --- the memory
For i = 1 To 2
  Save Context : Load Context
Next i
h0 = MM.Info(HEAP)
For i = 1 To 20
  Save Context : Load Context
Next i
h1 = MM.Info(HEAP)
ct_eq_i "twenty more take no memory", h1, h0
For i = 1 To 20
  Save Context Clear : Load Context
Next i
h1 = MM.Info(HEAP)
ct_eq_i "nor twenty with CLEAR", h1, h0
On Error Skip
Kill "A:/.vars"
On Error Clear
ct_end
End

' a, b, c, i, j, n, t and m made again, each where another of them was
mix:
  Erase a, b, c, i, j, n, t, m
  Dim Integer a = 100, b = 200, c = 300, i, j, n, m(5)
  Dim Float t
Return

Sub setvars
  h(0) = 5 : h(9) = 99 : k(2, 3) = 23 : r(4) = 4.25 : w$(3) = "w three" : p.x = 5 : p.n = "five" : pp(3).x = 33 : pp(3).n = "p three"
End Sub

Function all$()
  all$ = Str$(a) + " " + Str$(b) + " " + Str$(c) + " " + Str$(h(0)) + " " + Str$(h(9)) + " " + Str$(k(2, 3)) + " " + Str$(q) + " " + Str$(r(4))
  all$ = all$ + " " + s$ + " " + d$ + " " + w$(3) + " " + Str$(p.x) + " " + p.n + " " + Str$(pp(3).x) + " " + pp(3).n + " " + Str$(cn) + " " + cs$
End Function

Function want$()
  want$ = "100 200 300 5 99 23 2.5 4.25 a string longer than sixteen short w three 5 five 33 p three 77 constant"
End Function

Sub insub(z As Integer)
  Local Integer v, was
  For v = 1 To 3
    was = z
    Save Context
    Load Context
    z = was + 1
  Next v
End Sub

Function infun(way As Integer) As Integer
  On Error Skip 3
  If way = 1 Then Save Context Clear
  If way = 2 Then Load Context
  If way = 3 Then Save Context
  u$ = MM.ErrMsg$
  On Error Clear
  infun = way
End Function

Sub withpar(z As Integer, y() As Integer)
  On Error Skip
  Save Context Clear
  u$ = MM.ErrMsg$
  On Error Clear
End Sub

Sub withpar2(y() As Integer)
  On Error Skip
  Load Context
  u$ = MM.ErrMsg$
  On Error Clear
End Sub

Function count() As Integer
  Static Integer sc
  Inc sc
  count = sc
End Function

' the first bytes% of a file
Sub cut(f$, bytes%)
  Local Integer v
  Local String ch$
  Open f$ For Input As #1
  Open "A:/ct_cut.tmp" For Output As #2
  For v = 1 To bytes% \ 100
    ch$ = Input$(100, #1)
    Print #2, ch$;
  Next v
  Close #1, #2
  Kill f$
  Rename "A:/ct_cut.tmp" As f$
End Sub
