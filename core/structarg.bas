' REQ: STRUCT
' DIALECT: any
' COVERS: SUB
' Where a SUB takes an array: a whole array and a whole array of structures are right, one member of a structure is not.
' It was accepted, and the SUB then wrote past the member (30 Dec 2026).
Type TPart
  x As Integer
  v(2) As Integer
  nm As String Length 12
End Type
Option Explicit
ct_begin "structarg"
Dim s(3) As TPart, t As TPart
Dim Integer w(5), n, i
s(3).x = 7
s(3).nm = "keep"
s(3).v(2) = 9
nums w()
ct_eq_i "a whole array", n * 10 + w(1), 51
parts s()
ct_eq_i "a whole array of structures", n, 7
one s(3).x
ct_eq_i "a member where a number is taken", n, 7
On Error Skip
nums s(3).x
ct_err "a member of an element, for an array", ""
On Error Skip
nums s(3).v(2)
ct_err "an element of a member's array, for an array", ""
On Error Skip
nums t.x
ct_err "a member of a structure, for an array", ""
On Error Skip
texts s(3).nm
ct_err "a string member, for an array of strings", ""
ct_eq_s "the structure is as it was", s(3).nm + Str$(s(3).x) + Str$(s(3).v(2)), "keep79"

' a search with a pattern took two blocks of temporary memory for each element (30 Dec 2026)
Type TName
  nm As String Length 6
End Type
Dim many(900) As TName
For n = 0 To 900 : many(n).nm = "x" + Str$(n) : Next n
ct_eq_i "struct(find) with a pattern, a long array", Struct(Find many().nm, "^x89[0-9]$", 0, n), 890
ct_eq_i "struct(find) gives the length of the match", n, 4
ct_eq_i "struct(find) with a pattern, from an element", Struct(Find many().nm, "9$", 890, n), 899
ct_eq_i "struct(find) with a pattern, not there", Struct(Find many().nm, "nothing", 0, n), -1
ct_end
End

Sub nums(a() As Integer)
  n = Bound(a())
  a(1) = 1
End Sub

Sub parts(p() As TPart)
  n = p(3).x
End Sub

Sub one(a As Integer)
  n = a
End Sub

Sub texts(a$())
  a$(1) = "xxxxxxxxxxxx"
End Sub
