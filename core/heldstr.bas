' REQ: none
' DIALECT: any
' COVERS: LEFT$ RIGHT$ MID$ INSTR FIELD$ INC SELECT CASE READ ERASE REDIM LINSTR LONGSTRING MATH(
' A string that a FUNCTION further on in the same statement changes keeps the text it had when it was reached, as a number
' does: s$ + Change$() used the changed s$, though s$ + "," + Change$() did not (30 Dec 2026). And four faults found with it:
' READ of a text too long for its string wrote over what followed, READ read "\&41" wrongly, and ERASE or REDIM of a running
' FOR's counter left NEXT counting in memory that had been given back.
Option Explicit
Option Escape
ct_begin "heldstr"
Dim Integer cnt, i, j, n, ls(9)
Dim String s$, d$, r$, e$(3) = ("e0", "e1", "e2", "e3"), sh$(3) Length 3 = ("a", "b", "c", "d"), one$ Length 3
Dim Float f

' --- joins
was : r$ = s$ + change$() : ct_eq_s "s$ + Change$()", r$, "old-end"
ct_eq_i "it is called once", cnt, 1
ct_eq_s "and the string has its new text after it", s$, "new"
was : r$ = s$ + Str$(num(2)) : ct_eq_s "s$ + STR$(Change())", r$, "old2"
was : r$ = s$ + "," + change$() : ct_eq_s "s$ + ',' + Change$()", r$, "old,-end"
was : r$ = "a" + s$ + change$() + s$ : ct_eq_s "a string on both sides of the FUNCTION", r$, "aold-endnew"
was : r$ = (s$) + (change$()) : ct_eq_s "in brackets", r$, "old-end"
was : r$ = s$ + ("," + (change$())) : ct_eq_s "in a bracket further on", r$, "old,-end"
was : r$ = s$ + e$(num(2)) : ct_eq_s "a FUNCTION in an index", r$, "olde2"
was : r$ = s$ + Eval("change$()") : ct_eq_s "through EVAL", r$, "old-end"
was : r$ = s$ + Call("change$") : ct_eq_s "through CALL", r$, "old-end"
was : r$ = Left$(s$ + change$(), 5) : ct_eq_s "inside a function's argument", r$, "old-e"
e$(1) = "e1" : r$ = e$(1) + elem$() : ct_eq_s "an element", r$, "e1+"
was : s$ = s$ + change$() : ct_eq_s "s$ = s$ + Change$()", s$, "old-end"
was : ct_eq_s "a FUNCTION that calls itself", down$(3), "old3old2old1."
was : r$ = s$ + "change$(" + s$ : ct_eq_s "a FUNCTION's name in a text is only text", r$, "oldchange$(old"
ct_eq_s "a FUNCTION's own name", own$(), "old!"
ct_eq_s "and in a SUB that is given it", ownsub$(), "old!"
was : f = Len(s$) * 10 + num(2) : ct_eq_i "a number, which was right", f, 32

' --- comparisons
was : ct_true "s$ = ... Change$()", s$ = Left$("old" + change$(), 3)
was : ct_true "s$ < ... Change()", s$ < "p" + Str$(num(1))
was : ct_true "a comparison and what comes after it", s$ = "old" And num(1) = 1 And s$ = "zzzzzz"
was : i = 0
If s$ <> Left$("old" + change$(), 3) Then i = 1
ct_eq_i "IF", i, 0
was : i = 0
Do
  Inc i
Loop While s$ <> Left$("old" + change$(), 3) And cnt < 4
ct_eq_i "LOOP WHILE", i, 1
was : i = 0
Select Case s$
  Case change$() : i = 1
  Case "new" : i = 2
  Case "old" : i = 3
End Select
ct_eq_i "SELECT CASE's value", i, 3
was : i = 0
Select Case "one"
  Case s$ To "z" + Str$(num(1)) : i = 1
End Select
ct_eq_i "CASE s$ TO ... Change()", i, 1

' --- INC and the string functions
was : Inc s$, change$() : ct_eq_s "INC s$, Change$()", s$, "old-end"
e$(1) = "e1" : Inc e$(1), elem$() : ct_eq_s "INC of an element", e$(1), "e1+"
was : Inc s$, s$ : ct_eq_s "INC s$, s$", s$, "oldold"
n = 1 : Inc n, setn(2) : ct_eq_i "INC of an integer", n, 3
f = 1 : Inc f, setn(2) : ct_eq_f "INC of a float", f, 3, 0
was : ct_eq_s "LEFT$", Left$(s$, num(3)), "old"
was : ct_eq_s "RIGHT$", Right$(s$, num(2)), "ld"
was : ct_eq_s "MID$, the start", Mid$(s$, num(2)), "ld"
was : ct_eq_s "MID$, the length", Mid$(s$, 1, num(2)), "ol"
was : s$ = "a,b;c,d" : ct_eq_s "FIELD$, the text", Field$(s$, num(2), ","), "b;c"
was : ct_eq_s "FIELD$, the delimiters", Field$("a,b;c,d", 2, d$, Left$("'" + Str$(num(1)), 1)), "b;c"
was : ct_eq_i "INSTR", Instr(s$, Chr$(99 + num(1))), 3
was : ct_eq_i "INSTR with a start", Instr(1, s$, Chr$(99 + num(1))), 3

LongString Clear ls() : LongString Append ls(), "abcdef"
s$ = "cd" : ct_eq_i "LINSTR, the text it looks for", LInStr(ls(), s$, num(1)), 3
s$ = "XY" : LongString Replace ls(), s$, num(2) : ct_eq_s "LONGSTRING REPLACE", LGetStr$(ls(), 1, 9), "aXYdef"

s$ = "abcd" : i = Math(CRC16 s$, , 7) : ct_eq_i "MATH(CRC16", Math(CRC16 s$, , num(7)), i
' --- arguments: BYVAL is the value then, and without it the variable itself is passed
was : ct_eq_s "a BYVAL argument", byv$(s$, num(2)), "old2"
was : ct_eq_s "an argument in brackets", byr$((s$), num(2)), "old2"
was : ct_eq_s "a variable passed as itself", byr$(s$, num(2)), "zzzzzz2"

' --- READ (one that fails is read again by the next, so each has its label)
one$ = "was"
Restore d1
On Error Skip
Read one$
ct_err "READ of a text that is too long", "too long"
ct_eq_s "leaves the string as it was", one$, "was"
Restore d2
On Error Skip
Read sh$(1)
ct_err "READ of a long one into an element", "too long"
ct_eq_s "leaves the elements as they were", sh$(0) + sh$(1) + sh$(2) + sh$(3), "abcd"
Restore d3
Read one$, sh$(1), sh$(2)
ct_eq_s "READ of texts that just fit", one$ + sh$(1) + sh$(2), "abcxyz"
Read r$ : ct_eq_s "READ with a hexadecimal escape", r$, "AB"
Read r$ : ct_eq_s "READ with a decimal escape", r$, "Az"
Read r$ : ct_eq_i "READ with a letter's escape", Asc(r$) * 1000 + Len(r$), 9002
d1:
Data "0123456789012345678901234567890123456789012345678901234567890123456789"
d2:
Data "0123456789"
d3:
Data "abc", xyz, ""
Data "\&41B", "\065z", "\tz"

' --- the counter of a running FOR
Dim Integer c(5)
On Error Skip 7
For c(1) = 1 To 3
  Inc j
  ReDim c(50)
Next
ct_err "NEXT after its counter's array was made again", ""
ct_eq_i "the loop is over, and its new element untouched", j * 10 + c(1), 10
j = 0
For i = 1 To 3
  Dim Integer t(i + 2)
  Inc j, Bound(t())
  Erase t
Next
ct_eq_i "ERASE of another array in a FOR", j, 12
j = 0
For i = 1 To 3
  Dim Integer u
  For u = 1 To 3
    Erase u
    Exit For
  Next u
  Inc j
Next i
ct_eq_i "EXIT FOR after ERASE of its counter leaves that loop, not the one around it", j, 3
ct_end

Sub was
  s$ = "old" : d$ = "," : cnt = 0
End Sub
Function change$()
  Inc cnt
  s$ = "new"
  change$ = "-end"
End Function
Function num(k As Integer) As Integer
  Inc cnt
  s$ = "zzzzzz" : d$ = ";"
  num = k
End Function
Function setn(k As Integer) As Integer
  n = 100 : f = 100
  setn = k
End Function
Function elem$()
  e$(1) = "XXXX"
  elem$ = "+"
End Function
Function own$()
  own$ = "old"
  own$ = own$ + chg$(own$)
End Function
Function ownsub$()
  Local a$
  ownsub$ = "old"
  subof ownsub$, a$
  ownsub$ = a$
End Function
Sub subof x$, a$
  a$ = x$ + chg$(x$)
End Sub
Function chg$(x$)
  x$ = "new"
  chg$ = "!"
End Function
Function down$(k As Integer)
  If k = 0 Then down$ = "." Else down$ = s$ + Str$(k) + down$(k - 1)
End Function
Function byv$(ByVal k$, j As Integer)
  byv$ = k$ + Str$(j)
End Function
Function byr$(k$, j As Integer)
  byr$ = k$ + Str$(j)
End Function
