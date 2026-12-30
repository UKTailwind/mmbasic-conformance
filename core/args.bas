' REQ: LONGSTRING FUN:JSON$(
' DIALECT: any
' COVERS: ABS( EVAL( INSTR( BIN2STR$( DATETIME$( DAY$( JSON$( DIR$( LONGSTRING ON-ERROR CALL( SUB FUNCTION
' An argument that runs a FUNCTION, joins strings or fails. The interpreter works an argument out with the same
' variables that the command or function calling it uses, and one that filled them in first lost them: a wrong
' answer, the argument's own string given back, a SUB that returned twice. A sweep of both firmwares found some 60
' such places on each (30 Dec 2026: docs/Evaluator_Globals_Faults.md in the CMM2's source).
Option Explicit
Option Default Float
ct_begin "args"
Dim Integer i, n, cnt, g = 77
Dim Integer ls(60), l2(60)
Dim Float x
Dim String s$, d$ = "/ct_args"
Dim Float a(3), b(2), c(3), el(3) = (10, 20, 30, 40)
Dim String es$(2) = ("p", "q", "r")

' --- ON ERROR SKIP with an argument that fails, after one that ran a FUNCTION: the call is over, and only once
n = 0
For i = 1 To 3
  On Error Skip
  twoargs fnum(1), "x" + 1
  If MM.Errno Then n = n + 1
Next i
ct_eq_i "a SUB with a bad argument, skipped three times", n, 3
ct_eq_i "it did not run", cnt, 0
ct_eq_i "the variables are there after it", g, 77
n = 0 : insub
ct_eq_i "the same inside a SUB: its locals are there", n, 7
n = 0
For i = 1 To 100
  On Error Skip
  s$ = jn$(jn$("a", 1), Val(jn$(jn$("b", 2), "x" + 1)))
  If MM.Errno Then n = n + 1
Next i
ct_eq_i "a FUNCTION's bad argument inside another's, 100 times", n, 100
GoSub one
ct_eq_i "a GOSUB returns once after it", cnt, 1
cnt = 0 : twoargs skipper(), 3
ct_eq_i "an error skipped inside a FUNCTION in an argument", cnt, 43
On Error Skip
On fnum(1) GoSub nosuchlabel
ct_err "ON n GOSUB to a label that is not there", ""
cnt = 0
On fnum(2) GoSub one, two
ct_eq_i "and to one that is", cnt, 2

' --- the type of the answer, after an argument of another type
ct_eq_s "abs of a length", Str$(Abs(0 - Len(jn$("ab", 3)))) + "x", "3x"
ct_eq_f "eval of a number from a string function", Eval("1.5+LEN(STR$(5))"), 2.5, 1e-9
ct_eq_i "instr with a string function for the start", Instr(Len(jn$("a", 1)), "xbab", "b"), 2
cnt = 0
ct_eq_i "instr runs its first argument", Instr(once(), "abab", "a"), 1
ct_eq_i "once", cnt, 1

' --- a string answer, with strings used in the argument
ct_eq_s "bin2str$", Bin2Str$(UINT8, Asc(jn$("A", 1))) + "bc", "Abc"
ct_eq_s "datetime$", DateTime$(Val("0" + "0")) + "x", "01-01-1970 00:00:00x"
ct_eq_s "day$", Day$("30-12-" + "2026") + "!", "Wednesday!"
s$ = "{'ok':true,'n':[1,2]}"
For i = 1 To Len(s$)
  If Mid$(s$, i, 1) = "'" Then Mid$(s$, i, 1) = Chr$(34)
Next i
LongString Append ls(), s$
ct_eq_s "json$ of true, its name a join", Json$(ls(), "o" + "k") + "x", "truex"
LongString Clear ls()
LongString Load ls(), 3, "abc"
LongString Load ls(), 6, LGetStr$(ls(), 1, 3) + "def"
ct_eq_s "longstring load of text made from the same array", LGetStr$(ls(), 1, LLen(ls())), "abcdef"
LongString Clear ls()
LongString Append ls(), "ab"
LongString Append ls(), adds$()
ct_eq_s "longstring append of a FUNCTION that appends to the same array", LGetStr$(ls(), 1, LLen(ls())), "abxycd"
s$ = "xfnumx"
ct_eq_i "call( with a function giving the name", Call(Mid$(s$, 2, 4), 5), 5

' --- a position worked out by a FUNCTION that changes the text or the array: the array is taken as it is after it, and the
' position is checked against that (the array's length was read first, and memory past its text was moved). Which text a
' changed s$ gives is heldstr's: here it must only be a whole one
LongString Clear ls()
LongString Append ls(), "abcdefgh"
s$ = "Z"
LongString Replace ls(), s$, newtext()
ct_true "longstring replace, its text changed by the position's FUNCTION", LGetStr$(ls(), 1, 99) = "aZcdefgh" Or LGetStr$(ls(), 1, 99) = "aXYZefgh"
LongString Clear ls()
LongString Append ls(), "aXYZefgh"
On Error Skip
LongString Replace ls(), "xy", cut(7)
ct_err "longstring replace past what its FUNCTION left", ""
ct_eq_s "nothing was replaced", LGetStr$(ls(), 1, LLen(ls())), "aXY"
LongString Append ls(), "defgh"
On Error Skip
LongString Trim ls(), cut(7)
ct_err "longstring trim of more than its FUNCTION left", ""
ct_eq_s "nothing was trimmed", LGetStr$(ls(), 1, LLen(ls())), "aXY"
LongString Append ls(), "defgh"
On Error Skip
LongString Mid l2(), ls(), cut(7)
ct_err "longstring mid from past what its FUNCTION left", ""
LongString Append ls(), "defgh"
LongString Mid l2(), ls(), 2, cut(9)
ct_eq_s "longstring mid, its length from such a FUNCTION", LGetStr$(l2(), 1, LLen(l2())), "XY"

' --- a BYVAL parameter given an element: its index is worked out once, and the value is that element's
cnt = 0 : byv el(nxt()), es$(nxt())
ct_eq_f "byval, a number's element", x, 10, 0
ct_eq_s "byval, a string's element", s$, "q"
ct_eq_i "each index worked out once", cnt, 2
cnt = 0
ct_eq_f "a FUNCTION's byval parameter", twice(el(nxt())), 20, 0
ct_eq_i "once", cnt, 1
ct_eq_f "the element itself is not changed", el(0), 10, 0
cnt = 0 : byr el(nxt())
ct_eq_i "without BYVAL the element is changed, its index worked out once", el(0) * 10 + cnt, 111

' --- a whole array looked up inside an index is not the array asked for
c(2) = 5
ct_eq_f "an index that asks for another array's size", c(Bound(b())), 5, 0
On Error Skip
a() = c(Bound(b()))
ct_err "an element is not an array, whatever its index", ""

' --- DIR$ inside DIR$
On Error Skip
Mkdir d$
On Error Clear
Open d$ + "/r.txt" For Output As #1
Close #1
ct_eq_s "dir$ with another dir$ in its name", Dir$(folder$() + "/*.txt", FILE), "r.txt"
Kill d$ + "/r.txt"
Rmdir d$

ct_end
End

one:
On Error Skip
twoargs fnum(1), "x" + 1
cnt = cnt + 1
Return
two:
cnt = cnt + 2
Return

Sub twoargs(p, q)
  cnt = p * 10 + q
End Sub

Sub byv(ByVal p, ByVal q$)
  x = p : s$ = q$
  p = 99 : q$ = "changed"
End Sub

Sub byr(p)
  p = p + 1
End Sub

Sub insub
  Local Integer k = 7
  Local String t$ = "keep"
  On Error Skip
  twoargs fnum(1), "x" + 1
  If t$ = "keep" Then n = k
End Sub

Function fnum(v)
  fnum = v
End Function

Function jn$(u$, v)
  Local String w$ = u$
  jn$ = w$ + Str$(v)
End Function

Function skipper()
  On Error Skip
  Error "inner"
  skipper = 4
End Function

Function once()
  cnt = cnt + 1
  once = cnt
End Function

Function nxt()
  nxt = cnt
  cnt = cnt + 1
End Function

Function twice(ByVal p)
  p = p * 2
  twice = p
End Function

Function adds$()
  LongString Append ls(), "xy"
  adds$ = "cd"
End Function

Function newtext()
  s$ = "XYZ"
  newtext = 2
End Function

Function cut(v)
  LongString Resize ls(), 3
  cut = v
End Function

Function folder$()
  Local String t$ = Dir$("*", DIR)
  folder$ = d$
End Function
