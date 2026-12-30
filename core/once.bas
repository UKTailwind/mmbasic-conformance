' REQ: none
' DIALECT: any
' COVERS: READ DIM LOCAL STATIC MID$ BYTE BIT TIME$ PAUSE ERASE REDIM
' A FUNCTION in an argument is called once. Statements that had to know what an argument was before they used it (one
' element or a whole array, there already or not) worked it out twice, and READ a(NextOne()) filled the wrong element
' (30 Dec 2026). fn() counts its calls; the graphics commands are in cap/oncedraw.bas.
Option Explicit
ct_begin "once"
Dim Integer cnt, i, j, ticks, kept
Dim Float x, t
Dim String s$, u$

' --- values stored in an element
Dim Integer ia(6), ib(6), i2(3, 3)
Dim Float fa(6)
Dim String sa$(6) Length 12
cnt = 0 : ia(fn(1)) = fn(2) : ct_eq_i "assignment to an element", cnt, 2
cnt = 0 : i2(fn(1), fn(2)) = 5 : ct_eq_i "assignment, two indices", cnt, 2
cnt = 0 : Inc ia(fn(1)), fn(2) : ct_eq_i "INC", cnt, 2
cnt = 0 : Read ia(fn(2)) : ct_eq_i "READ an integer element", cnt, 1
ct_eq_i "READ fills the element asked for", ia(2), 11
cnt = 0 : Read fa(fn(1)), s$, sa$(fn(3)), i2(fn(1), fn(3)) : ct_eq_i "READ four, three of them elements", cnt, 4
ct_eq_s "READ gives each its own value", Str$(fa(1)) + s$ + sa$(3) + Str$(i2(1, 3)), "1.5pqrs22"
Data 11, 1.5, "pq", "rs", 22
cnt = 0
Read ib(nextone())
ct_eq_i "READ a(NextOne())", ib(1) * 10 + ib(2), 330
Data 33
sa$(1) = "abcdef"
cnt = 0 : Mid$(sa$(fn(1)), fn(2), fn(2)) = txt$("XY") : ct_eq_i "MID$ of an element", cnt, 4
ct_eq_s "MID$ changes the element asked for", sa$(1), "aXYdef"
cnt = 0 : Byte(sa$(fn(1)), fn(2)) = fn(65) : ct_eq_i "BYTE of an element", cnt, 3
ct_eq_s "BYTE changes the element asked for", sa$(1), "aAYdef"
cnt = 0 : Bit(ia(fn(1)), fn(2)) = fn(1) : ct_eq_i "BIT of an element", cnt, 3
s$ = "abcdefgh"
On Error Skip
Mid$(s$, 5, 3) = cut$()
ct_err "MID$ of a string that its value made shorter", ""

' --- declarations
cnt = 0
Dim Integer d1(fn(3))
ct_eq_i "DIM a(fn())", cnt, 1
ct_eq_i "DIM a(fn()): its size", Bound(d1()), 3
cnt = 0
Dim Integer d2(fn(3), fn(2)) = (1,2,3,4,5,6,7,8,9,10,11,12)
ct_eq_i "DIM with two sizes and values", cnt, 2
ct_eq_i "DIM with two sizes: the last value", d2(3, 2), 12
cnt = 0
Dim String d3$(fn(2)) Length fn(4)
ct_eq_i "DIM a$(fn()) LENGTH fn()", cnt, 2
d3$(2) = "1234"
On Error Skip
d3$(2) = "12345"
ct_err "DIM a$(fn()) LENGTH fn(): its length", ""
cnt = 0
Dim d4(fn(2)) As Integer, d5 Length fn(9) As String, d6(cnt + 1)
ct_eq_i "DIM of three, AS and without", cnt * 100 + Bound(d6()), 203
i = 4
Dim Integer d7(i * 2 - 1)
ct_eq_i "DIM with an expression", Bound(d7()), 7
cnt = 0 : mklocal fn(3) : ct_eq_i "LOCAL", cnt, 4
cnt = 0 : stat : ct_eq_i "STATIC, the first time", cnt, 1
cnt = 0 : stat : ct_eq_i "STATIC, the second", cnt, 1
ct_eq_i "STATIC keeps its values", kept, 2
statn 3
statn 2
On Error Ignore
statn 9
ct_err "a STATIC array cannot grow", ""
On Error Abort
cnt = 0 : ReDim d1(fn(4)) : ct_eq_i "REDIM", cnt, 1
cnt = 0 : ReDim Preserve d1(fn(6)) : ct_eq_i "REDIM PRESERVE", cnt, 1

' --- the clock and PAUSE
u$ = Time$
cnt = 0 : Time$ = txt$(u$) : ct_eq_i "TIME$ = a string", cnt, 1
cnt = 0 : Time$ = fn(0) : ct_eq_i "TIME$ = a number", cnt, 1
SetTick 10, tk
cnt = 0 : t = Timer
Pause fn(60)
t = Timer - t
SetTick 0, 0
ct_eq_i "PAUSE that interrupts cut short", cnt, 1
ct_true "interrupts came during it", ticks > 2
ct_true "and it was as long as it should be", t >= 59 And t < 75

' --- calls, and a few functions
cnt = 0 : byv fn(1), ia(fn(2)) : ct_eq_i "a SUB's arguments, BYVAL", cnt, 2
cnt = 0 : byr ia(fn(2)) : ct_eq_i "a SUB's argument, BYREF", cnt, 1
cnt = 0 : i = fn(fn(fn(2))) : ct_eq_i "one inside another", cnt, 3
cnt = 0 : s$ = Mid$(txt$("abcdef"), fn(2), fn(3)) + Left$(sa$(fn(1)), fn(1)) : ct_eq_i "string functions", cnt, 5
cnt = 0 : i = Instr(txt$("abc"), txt$("c")) : ct_eq_i "INSTR", cnt, 2
cnt = 0 : i = Max(fn(1), fn(5), fn(2)) : ct_eq_i "MAX", cnt, 3
cnt = 0 : s$ = Str$(fn(5), fn(3), fn(1)) : ct_eq_i "STR$", cnt, 3
cnt = 0 : s$ = Field$(txt$("a,b,c"), fn(2), txt$(",")) : ct_eq_i "FIELD$", cnt, 3
cnt = 0 : i = Choice(fn(1), fn(2), fn(3)) : ct_true "CHOICE", cnt = 2 Or cnt = 3
cnt = 0 : Select Case fn(2) : Case 1 : i = 1 : Case 2 : i = 2 : Case 3 : i = 3 : End Select
ct_eq_i "SELECT CASE", cnt * 10 + i, 12
cnt = 0 : j = 0 : For i = fn(1) To fn(3) Step fn(1) : Inc j : Next i
ct_eq_i "FOR", cnt * 10 + j, 33

' --- ERASE and REDIM where something may still be using the variable
Dim Integer big(5) = (1, 2, 3, 4, 5, 6), other(2)
On Error Ignore
i = takes()
ct_err "ERASE in a FUNCTION", ""
On Error Abort
On Error Ignore
i = resizes()
ct_err "REDIM in a FUNCTION", ""
On Error Abort
On Error Ignore
i = callssub()
ct_err "ERASE in a SUB that a FUNCTION calls", ""
On Error Abort
On Error Ignore
passed big()
ct_err "ERASE of an array the SUB was given", ""
On Error Abort
On Error Ignore
passed1 big(2)
ct_err "ERASE of an array the SUB was given an element of", ""
On Error Abort
On Error Ignore
passed2 big()
ct_err "REDIM PRESERVE of an array the SUB above was given", ""
On Error Abort
ct_eq_i "the array is as it was", big(5) * 10 + Bound(big()), 65
grow 8
ct_eq_i "REDIM PRESERVE in a SUB", big(5) * 10 + Bound(big()), 68
passed3 other()
Dim Integer big(1) = (7, 8)
ct_eq_i "ERASE in a SUB given another array", big(1), 8
Erase big
Dim Integer big(2)
ct_eq_i "ERASE after all that", Bound(big()), 2
kept = 0
SetTick 10, tkgrow
i = slow()
SetTick 0, 0
ct_true "REDIM is an error in an interrupt that comes in a FUNCTION", kept <> 0
ct_eq_i "and the array is as it was", Bound(big()), 2
SetTick 10, tkgrow
Pause 35
SetTick 0, 0
ct_eq_i "REDIM in an interrupt that comes in the main program", Bound(big()), 4

' --- more than a variable: the change is lost, and the variable is not touched
s$ = "abc" : u$ = "def"
On Error Ignore
Mid$(s$ + u$, 1, 1) = "x"
Byte(s$ + u$, 2) = 65
On Error Clear
On Error Abort
ct_eq_s "MID$ and BYTE of a sum leave it alone", s$ + u$, "abcdef"
ct_end
End

Function fn(k As Integer) As Integer
  Inc cnt
  fn = k
End Function
Function txt$(k$)
  Inc cnt
  txt$ = k$
End Function
Function nextone() As Integer
  Inc cnt
  nextone = cnt
End Function
Function cut$()
  s$ = "a"
  cut$ = "zz"
End Function
Sub tk
  Inc ticks
End Sub
Sub mklocal(k As Integer)
  Local Integer q(fn(3)), r(fn(2), 2)
  Local String w$(k) Length fn(5), z$ Length 9
  q(3) = 1
End Sub
Sub stat
  Static Integer q(fn(3))
  Inc q(3)
  kept = q(3)
End Sub
Sub statn(k As Integer)
  Static Integer q(k)
  q(k) = 1
End Sub
Sub byv(ByVal a As Integer, ByVal b As Integer)
  i = a + b
End Sub
Sub byr(a As Integer)
  Inc a
End Sub
Sub tkgrow
  On Error Skip                      ' (the main program's ON ERROR does not reach here)
  ReDim big(4)
  kept = MM.Errno
  On Error Clear
End Sub
Function slow() As Integer
  Pause 35
End Function
Function takes() As Integer
  Erase big
  takes = 1
End Function
Function resizes() As Integer
  ReDim big(9)
  resizes = 1
End Function
Function callssub() As Integer
  takeit
  callssub = 1
End Function
Sub takeit
  Erase big
End Sub
Sub passed(p() As Integer)
  Erase big
End Sub
Sub passed1(p As Integer)
  Erase big
End Sub
Sub passed2(p() As Integer)
  grow 9
End Sub
Sub passed3(p() As Integer)
  Erase big
  p(1) = 1
End Sub
Sub grow(n As Integer)
  ReDim Preserve big(n)
End Sub
