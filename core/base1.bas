' REQ: none
' DIALECT: any
' COVERS: OPTION-BASE
Option Explicit
Option Base 1
ct_begin "base1"
Dim Integer a(5), i, n
ct_eq_i "bound(a(),0) is the base", Bound(a(), 0), 1
ct_eq_i "bound of a(5)", Bound(a()), 5
For i = 1 To 5 : a(i) = i : n = n + a(i) : Next i
ct_eq_i "five elements 1 to 5", n, 15
On Error Skip
a(0) = 1
ct_err "element 0 does not exist under base 1", ""
Dim Integer ini(3) = (7, 8, 9)
ct_eq_i "initialiser fills from 1", ini(1) * 100 + ini(3), 709
Dim Integer s(4) = (4, 2, 3, 1)
Sort s()
ct_eq_i "sort under base 1", s(1) * 1000 + s(2) * 100 + s(3) * 10 + s(4), 1234
Dim Float m(2, 2)
m(1, 1) = 1 : m(2, 2) = 4
ct_eq_f "two dimensions under base 1", m(1, 1) + m(2, 2), 5, 0
ct_end
End
