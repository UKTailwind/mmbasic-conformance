' REQ: none
' DIALECT: any
' COVERS: AS
' COVERS: SUB FUNCTION END-SUB END-FUNCTION EXIT-SUB EXIT-FUNCTION CALL LOCAL BYVAL
Option Explicit
ct_begin "subfun"
Dim Integer i, n, g
Dim Float x
Dim String s$, name$
Dim Integer arr(4) = (1, 2, 3, 4, 5)

' --- arguments
n = 5
byref n
ct_eq_i "a variable is passed by reference", n, 6
n = 5
byvalue n
ct_eq_i "BYVAL passes a copy", n, 5
n = 5
byref n + 0
ct_eq_i "an expression is passed by value", n, 5
x = 5
byref x
ct_eq_f "a variable of another type is passed by value", x, 5, 0
On Error Skip
needref 5
ct_err "BYREF refuses a value", ""
n = 5
needref n
ct_eq_i "BYREF takes a variable", n, 105
x = 1.5
floatref x
ct_eq_f "a float by reference", x, 3, 0
s$ = "ab"
strref s$
ct_eq_s "a string by reference", s$, "ab!"
bumpelem arr(2)
ct_eq_i "an array element by reference", arr(2), 13
doubleall arr()
ct_eq_i "an array by reference", arr(0) + arr(4), 12
ct_eq_i "bound of an array argument", lastindex%(arr()), 4
g = 0
optional 7
ct_eq_i "a missing integer argument is 0", g, 7
ct_eq_f "integer argument to a float parameter", half!(7), 3.5, 0
ct_eq_i "float argument to an integer parameter rounds", twice%(2.6), 6

' --- functions
ct_eq_i "integer function", sq%(9), 81
ct_eq_f "float function", half!(5), 2.5, 0
ct_eq_s "string function", rev$("abc"), "cba"
ct_eq_i "function in an expression", sq%(3) + sq%(4), 25
ct_eq_i "function as an argument", sq%(sq%(2)), 16
ct_eq_i "function typed with AS", plus1(41), 42
ct_eq_i "exit function keeps the value", early%(1), 10
ct_eq_i "function runs to the end", early%(0), 20

' --- recursion. How deep it can go is set by the C stack, which differs between builds ("the recursion stack is
' limited"): with the text interpreter a FUNCTION overflows at depth 21 on a PC3, 12 on a Palm Pico (PICORP2350)
' and 10 on a PicoCalc. These go no deeper than 6, and a SUB, which costs less, to 15.
ct_eq_i "factorial 6", fact%(6), 720
ct_eq_i "fibonacci 6", fib%(6), 8
ct_eq_i "mutual recursion", iseven%(6), 1
ct_eq_i "recursion 6 deep", depth%(6), 6
g = 0
deepsub 15
ct_eq_i "a sub recursing 15 deep", g, 15

' --- exit sub, locals, call
g = 0
leave 1
ct_eq_i "exit sub", g, 1
g = 0
leave 0
ct_eq_i "sub runs to the end", g, 2
locals
ct_eq_i "locals are fresh on each call", g, 0
Call "byname", 8
ct_eq_i "call with a name in a string", g, 8
name$ = "byname"
Call name$, 9
ct_eq_i "call with a name in a variable", g, 9
BYNAME 3
ct_eq_i "sub names are case insensitive", g, 3

ct_end
End

Sub byref(v%)
  v% = v% + 1
End Sub

Sub needref(ByRef v%)
  v% = v% + 100
End Sub

Sub deepsub(v%)
  g = g + 1
  If v% > 1 Then deepsub v% - 1
End Sub

Sub byvalue(ByVal v%)
  v% = v% + 1
End Sub

Sub floatref(v!)
  v! = v! * 2
End Sub

Sub strref(v$)
  v$ = v$ + "!"
End Sub

Sub bumpelem(v%)
  v% = v% + 10
End Sub

Sub doubleall(a%())
  Local Integer k
  For k = 0 To Bound(a%())
    a%(k) = a%(k) * 2
  Next k
End Sub

Function lastindex%(a%())
  lastindex% = Bound(a%())
End Function

Sub optional(a%, b%)
  g = a% + b%
End Sub

Function sq%(v%)
  sq% = v% * v%
End Function

Function half!(v!)
  half! = v! / 2
End Function

Function twice%(v%)
  twice% = v% * 2
End Function

Function rev$(v$)
  Local Integer k
  Local String r$
  For k = Len(v$) To 1 Step -1
    r$ = r$ + Mid$(v$, k, 1)
  Next k
  rev$ = r$
End Function

Function plus1(v As Integer) As Integer
  plus1 = v + 1
End Function

Function early%(f%)
  early% = 10
  If f% Then Exit Function
  early% = 20
End Function

Function fact%(v%)
  If v% <= 1 Then
    fact% = 1
  Else
    fact% = v% * fact%(v% - 1)
  EndIf
End Function

Function fib%(v%)
  If v% < 2 Then
    fib% = v%
  Else
    fib% = fib%(v% - 1) + fib%(v% - 2)
  EndIf
End Function

Function iseven%(v%)
  If v% = 0 Then
    iseven% = 1
  Else
    iseven% = isodd%(v% - 1)
  EndIf
End Function

Function isodd%(v%)
  If v% = 0 Then
    isodd% = 0
  Else
    isodd% = iseven%(v% - 1)
  EndIf
End Function

Function depth%(v%)
  If v% = 0 Then
    depth% = 0
  Else
    depth% = 1 + depth%(v% - 1)
  EndIf
End Function

Sub leave(f%)
  g = 1
  If f% Then Exit Sub
  g = 2
End Sub

Sub locals
  Local Integer z
  g = z
  z = 99
End Sub

Sub byname(v%)
  g = v%
End Sub
