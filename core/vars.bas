' REQ: none
' DIALECT: any
' COVERS: DIM CONST LOCAL STATIC ERASE BOUND( SORT REDIM
Option Explicit
ct_begin "vars"
Dim Integer i, j, n
Dim Float x
Dim String s$

' --- declaration and initial values
Dim Integer vi
Dim Float vf
Dim String vs$
ct_eq_i "integer starts at 0", vi, 0
ct_eq_f "float starts at 0", vf, 0, 0
ct_eq_s "string starts empty", vs$, ""
Dim Integer wi = 5
Dim Float wf = 2.5
Dim String ws$ = "init"
ct_eq_i "integer initialiser", wi, 5
ct_eq_f "float initialiser", wf, 2.5, 0
ct_eq_s "string initialiser", ws$, "init"
Dim suffix% = 7, fsuffix! = 1.25, ssuffix$ = "s"
ct_eq_i "type by % suffix", suffix%, 7
ct_eq_f "type by ! suffix", fsuffix!, 1.25, 0
ct_eq_s "type by $ suffix", ssuffix$, "s"
Dim Integer MixedCase = 3
ct_eq_i "names are case insensitive", mixedcase + MIXEDCASE, 6
Dim Integer a_name_of_thirty_one_characters = 31
ct_eq_i "a 31 character name", a_name_of_thirty_one_characters, 31

' --- constants
Const KI = 10
Const KS$ = "const"
Const KF = 1.5
ct_eq_i "integer constant", KI, 10
ct_eq_s "string constant", KS$, "const"
ct_eq_f "float constant", KF * 2, 3, 0
On Error Skip
KI = 11
ct_err "a constant cannot be assigned", ""
ct_eq_i "constant unchanged", KI, 10

' --- OPTION EXPLICIT
On Error Skip
never_declared = 1
ct_err "undeclared variable under OPTION EXPLICIT", ""
On Error Skip
Dim Integer wi
ct_err "a variable cannot be declared twice", ""
On Error Skip
vi = "text"
ct_err "a string cannot be assigned to an integer", ""

' --- arrays
Dim Integer ia(4)
ct_eq_i "bound of a(4)", Bound(ia()), 4
ct_eq_i "option base is 0", Bound(ia(), 0), 0
For i = 0 To 4 : ia(i) = i * i : Next i
ct_eq_i "array element", ia(3), 9
ct_eq_i "array element 0", ia(0), 0
On Error Skip
ia(5) = 1
ct_err "index above the bound", ""
On Error Skip
ia(-1) = 1
ct_err "index below the base", ""
Dim Float fa(2, 3)
ct_eq_i "bound of the first dimension", Bound(fa(), 1), 2
ct_eq_i "bound of the second dimension", Bound(fa(), 2), 3
fa(2, 3) = 6.5 : fa(0, 0) = 1.5
ct_eq_f "two dimensions", fa(2, 3) + fa(0, 0), 8, 0
ct_eq_f "untouched element is 0", fa(1, 1), 0, 0
Dim Integer ini(3) = (10, 20, 30, 40)
ct_eq_i "array initialiser", ini(0) + ini(3), 50
Dim String sa$(2) = ("one", "two", "three")
ct_eq_s "string array initialiser", sa$(1), "two"
Dim String short$(2) Length 8
short$(1) = "12345678"
ct_eq_s "string array with LENGTH", short$(1), "12345678"
On Error Skip
short$(1) = "123456789"
ct_err "string longer than LENGTH", ""
Dim Integer d5(1, 1, 1, 1, 1)
d5(1, 1, 1, 1, 1) = 55
ct_eq_i "five dimensions", d5(1, 1, 1, 1, 1), 55

' --- ERASE and REDIM
Erase ini
Dim Integer ini(9)
ct_eq_i "erase then dim with a new size", Bound(ini()), 9
Dim Integer rd(3) = (1, 2, 3, 4)
ReDim Preserve rd(7)
ct_eq_i "redim preserve: new bound", Bound(rd()), 7
ct_eq_i "redim preserve: data kept", rd(3), 4
ct_eq_i "redim preserve: new elements are 0", rd(7), 0
ReDim rd(2)
ct_eq_i "redim: new bound", Bound(rd()), 2
ct_eq_i "redim without preserve clears", rd(1), 0

' --- LOCAL and STATIC
n = 100
shadow
ct_eq_i "local does not change the global", n, 100
ct_eq_i "static keeps its value", counter%() + counter%() + counter%(), 6
setglobal
ct_eq_i "a sub can change a global", n, 42

' --- SORT
Dim Integer so(5) = (5, 3, 9, 1, 7, 2)
Sort so()
ct_eq_s "sort integers", joini$(so()), "1 2 3 5 7 9"
Sort so(), , 1
ct_eq_s "sort reversed", joini$(so()), "9 7 5 3 2 1"
Dim Float sf(3) = (2.5, -1.5, 10, 0)
Sort sf()
ct_eq_f "sort floats: first", sf(0), -1.5, 0
ct_eq_f "sort floats: last", sf(3), 10, 0
Dim String ss$(3) = ("pear", "Apple", "fig", "banana")
Sort ss$()
ct_eq_s "sort strings is case dependent", ss$(0) + "," + ss$(1) + "," + ss$(2) + "," + ss$(3), "Apple,banana,fig,pear"
Dim String sc$(3) = ("pear", "Apple", "fig", "banana")
Sort sc$(), , 2
ct_eq_s "sort strings case independent", sc$(0) + "," + sc$(3), "Apple,pear"
Dim Integer sv(3) = (30, 10, 40, 20), sx(3)
Sort sv(), sx()
ct_eq_s "sort with an index array: values", joini$(sv()), "10 20 30 40"
ct_eq_s "sort with an index array: indexes", joini$(sx()), "1 3 0 2"

ct_end
End

Sub shadow
  Local Integer n = 5
  n = n + 1
End Sub

Function counter%()
  Static Integer c
  c = c + 1
  counter% = c
End Function

Sub setglobal
  n = 42
End Sub

Function joini$(a%())
  Local Integer k
  Local String r$
  For k = 0 To Bound(a%())
    If k > 0 Then r$ = r$ + " "
    r$ = r$ + Str$(a%(k))
  Next k
  joini$ = r$
End Function
