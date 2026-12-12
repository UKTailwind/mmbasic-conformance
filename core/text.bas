' REQ: LONGSTRING
' DIALECT: any
' COVERS: INSTR( LINSTR(
Option Explicit
ct_begin "text"
Dim Integer n, sz
Dim String s$
Dim Integer ls(100)

' --- regular expressions: INSTR and LINSTR with a size variable
s$ = "the year 2026, the month 12"
n = Instr(1, s$, "[0-9]+", sz)
ct_eq_i "regex: where the first number is", n, 10
ct_eq_i "regex: how long it is", sz, 4
n = Instr(15, s$, "[0-9]+", sz)
ct_eq_i "regex with a start: the second number", n, 26
ct_eq_i "regex with a start: its length", sz, 2
n = Instr(1, s$, "m[a-z]*h", sz)
ct_eq_s "regex: a word by its ends", Mid$(s$, n, sz), "month"
n = Instr(1, s$, "[A-Z]+", sz)
ct_eq_i "regex with no match", n, 0
LongString Append ls(), "alpha beta 4711 gamma"
n = LInStr(ls(), "[0-9]+", 1, sz)
ct_eq_i "linstr regex: where", n, 12
ct_eq_i "linstr regex: how long", sz, 4

ct_end
End
