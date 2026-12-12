' REQ: LONGSTRING
' DIALECT: any
' COVERS: LONGSTRING-UCASE LONGSTRING-LCASE LONGSTRING-REPLACE LONGSTRING-TRIM LONGSTRING-SETBYTE LONGSTRING-RESIZE
' COVERS: LONGSTRING-APPEND LONGSTRING-CLEAR LONGSTRING-COPY LONGSTRING-CONCAT LONGSTRING-LEFT LONGSTRING-RIGHT LONGSTRING-MID
' COVERS: LONGSTRING LLEN( LGETSTR$( LGETBYTE( LINSTR( LCOMPARE(
Option Explicit
ct_begin "longstr"
Dim Integer i, n
Dim String s$
Dim Integer a(200), b(200), c(200)

ct_eq_i "a new long string is empty", LLen(a()), 0
LongString Append a(), "Hello"
LongString Append a(), ", world"
ct_eq_i "append: length", LLen(a()), 12
ct_eq_s "lgetstr$ of all", LGetStr$(a(), 1, 12), "Hello, world"
ct_eq_s "lgetstr$ of the middle", LGetStr$(a(), 8, 5), "world"
ct_eq_i "lgetbyte under base 0", LGetByte(a(), 0), Asc("H")
ct_eq_i "linstr", LInStr(a(), "world"), 8
ct_eq_i "linstr with a start", LInStr(a(), "o", 6), 9
ct_eq_i "linstr not found", LInStr(a(), "xyz"), 0

' --- longer than a string can be
LongString Clear a()
For i = 1 To 10
  LongString Append a(), String$(100, Chr$(64 + i))
Next i
ct_eq_i "1000 characters", LLen(a()), 1000
ct_eq_s "character 1", LGetStr$(a(), 1, 1), "A"
ct_eq_s "character 1000", LGetStr$(a(), 1000, 1), "J"
ct_eq_s "across a boundary", LGetStr$(a(), 300, 2), "CD"
ct_eq_i "linstr deep in a long string", LInStr(a(), "EF"), 500

' --- copy, concat, compare
LongString Copy b(), a()
ct_eq_i "copy: length", LLen(b()), 1000
ct_eq_i "lcompare equal", LCompare(a(), b()), 0
LongString Clear c()
LongString Append c(), "abc"
LongString Clear b()
LongString Append b(), "abd"
ct_eq_i "lcompare less", LCompare(c(), b()), -1
ct_eq_i "lcompare greater", LCompare(b(), c()), 1
LongString Concat c(), b()
ct_eq_s "concat", LGetStr$(c(), 1, LLen(c())), "abcabd"

' --- parts
LongString Clear a()
LongString Append a(), "The quick brown fox"
LongString Left b(), a(), 3
ct_eq_s "left", LGetStr$(b(), 1, LLen(b())), "The"
LongString Right b(), a(), 3
ct_eq_s "right", LGetStr$(b(), 1, LLen(b())), "fox"
LongString Mid b(), a(), 5, 5
ct_eq_s "mid", LGetStr$(b(), 1, LLen(b())), "quick"
LongString UCase a()
ct_eq_s "ucase", LGetStr$(a(), 1, 9), "THE QUICK"
LongString LCase a()
ct_eq_s "lcase", LGetStr$(a(), 1, 9), "the quick"
LongString Replace a(), "SLOW ", 5
ct_eq_s "replace", LGetStr$(a(), 1, 9), "the SLOW "
LongString Trim a(), 4
ct_eq_s "trim from the left", LGetStr$(a(), 1, 4), "SLOW"
ct_eq_i "trim: length", LLen(a()), 15
LongString SetByte a(), 0, Asc("G")
ct_eq_s "setbyte under base 0", LGetStr$(a(), 1, 4), "GLOW"
LongString Resize a(), 4
ct_eq_i "resize", LLen(a()), 4
LongString Clear a()
ct_eq_i "clear", LLen(a()), 0

' --- too much for the array
Dim Integer small(2)
On Error Skip
LongString Append small(), String$(100, "x")
ct_err "append past the array's size", ""

ct_end
End
