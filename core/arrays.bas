' REQ: CMD:ARRAY-SET
' DIALECT: any
' COVERS: ARRAY-ADD ARRAY-SET ARRAY-SLICE ARRAY-INSERT LET MATH-SLICE MATH-INSERT
Option Explicit
ct_begin "arrays"
Dim Integer i, j, n
Dim Integer a(4), b(4)
Dim Float f(4)
Dim String s$(2) = ("a", "b", "c"), t$(2)
Dim Integer m(2, 3), row(3), col(2), src(3) = (91, 92, 93, 94)

Array Set 7, a()
ct_eq_i "array set", a(0) + a(4), 14
Array Add a(), 3, b()
ct_eq_i "array add", b(0) + b(4), 20
Array Add a(), 0.5, f()
ct_eq_f "array add: integers to floats", f(2), 7.5, 0
Array Add s$(), "x", t$()
ct_eq_s "array add appends to strings", t$(0) + t$(2), "axcx"
Array Set "", t$()
ct_eq_s "array set of strings", t$(0) + t$(1) + t$(2), ""
t$(0) = "p" : t$(1) = "q" : t$(2) = "r"
Array Add t$(), t$(1), t$()
ct_eq_s "array add of an element of the array it writes to", t$(0) + "," + t$(1) + "," + t$(2), "pq,qq,rq"
Array Set t$(1), t$()
ct_eq_s "array set of one of its own elements", t$(0) + "," + t$(1) + "," + t$(2), "qq,qq,qq"
Array Add a(), 1, a()
ct_eq_i "array add onto itself", a(3), 8

For i = 0 To 4 : a(i) = i * i : Next i
b() = a()
ct_eq_i "a whole array assigned", b(0) + b(2) + b(4), 20
a(2) = 99
ct_eq_i "the copy is its own array", b(2), 4
Dim Integer wrong(9)
On Error Skip
wrong() = a()
ct_err "a whole array assigned to one of another size", ""

For i = 0 To 2 : For j = 0 To 3 : m(i, j) = i * 10 + j : Next j : Next i
Array Slice m(), 1, , row()
ct_eq_i "array slice along the second dimension", row(0) * 1000 + row(3), 10013
Array Slice m(), , 2, col()
ct_eq_i "array slice along the first dimension", col(0) * 10000 + col(1) * 100 + col(2), 21222
Array Insert m(), 2, , src()
ct_eq_i "array insert", m(2, 0) + m(2, 3), 185
ct_eq_i "array insert leaves the rest", m(1, 3), 13
Math Slice m(), 0, , row()
ct_eq_i "math slice is the same command", row(3), 3
Math Insert m(), 0, , src()
ct_eq_i "math insert is the same command", m(0, 1), 92
Dim Integer short(1)
On Error Skip
Array Slice m(), 1, , short()
ct_err "a slice into an array of the wrong size", ""

Dim String lim$(3) Length 4 = ("one", "two", "thr", "four"), after$ = "after"
On Error Skip
Array Set "0123456789abcdef", lim$()
ct_err "array set of a string longer than the array's length", "too long"
ct_eq_s "the array is as it was", lim$(0) + lim$(3) + after$, "onefourafter"
Array Set "abcd", lim$()
ct_eq_s "array set of a string of the full length", lim$(0) + lim$(3) + after$, "abcdabcdafter"

ct_end
End
