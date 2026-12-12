' REQ: none
' DIALECT: any
' COVERS: DATA READ RESTORE
Option Explicit
ct_begin "data"
Dim Integer i, n, a, b, c, arr(3)
Dim Float x, y
Dim String s$, t$, u$

Read a, b, c
ct_eq_i "read three integers", a * 100 + b * 10 + c, 123
Read x, y
ct_eq_f "read floats", x + y, 4, 1e-12
Read s$, t$, u$
ct_eq_s "read an unquoted string", s$, "plain"
ct_eq_s "read a quoted string", t$, "with, comma"
ct_eq_s "read a string with spaces", u$, "two words"
Read a
ct_eq_i "read a hex constant", a, 255
Read a
ct_eq_i "read a negative", a, -42

Restore
Read a
ct_eq_i "restore goes back to the first DATA", a, 1

Restore second
Read a, b
ct_eq_i "restore to a label", a + b, 30

Restore third
Read arr()
ct_eq_i "read fills a whole array", arr(0) + arr(1) + arr(2) + arr(3), 100

Restore last
Read a
On Error Skip
Read b
ct_err "reading past the last DATA", ""

n = 0
Restore third
For i = 1 To 4
  Read a
  n = n + a
Next i
ct_eq_i "read in a loop", n, 100

ct_end
End

Data 1, 2, 3
Data 1.5, 2.5
Data plain, "with, comma", two words
Data &HFF, -42
second:
Data 10, 20
third:
Data 10, 20, 30, 40
last:
Data 999
