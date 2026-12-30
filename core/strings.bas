' REQ: none
' DIALECT: any
' COVERS: LEFT$( RIGHT$( MID$( LEN( INSTR( LCASE$( UCASE$( SPACE$( STRING$( FIELD$( TRIM$( CHOICE( EVAL( CAT INC BYTE( BIT(
Option Explicit
ct_begin "strings"
Dim Integer i, n
Dim Float x
Dim String s$, t$, q$

ct_eq_s "left", Left$("hello", 2), "he"
ct_eq_s "left longer than the string", Left$("hi", 5), "hi"
ct_eq_s "left 0", Left$("hello", 0), ""
ct_eq_s "right", Right$("hello", 3), "llo"
ct_eq_s "right longer than the string", Right$("hi", 5), "hi"
ct_eq_s "mid with length", Mid$("hello", 2, 3), "ell"
ct_eq_s "mid to the end", Mid$("hello", 2), "ello"
ct_eq_s "mid past the end", Mid$("hello", 10), ""
ct_eq_s "mid length past the end", Mid$("hello", 4, 10), "lo"
s$ = "hello"
Mid$(s$, 2, 3) = "XYZ"
ct_eq_s "mid as a command", s$, "hXYZo"

ct_eq_i "len", Len("hello"), 5
ct_eq_i "len empty", Len(""), 0
ct_eq_i "instr", Instr("hello", "l"), 3
ct_eq_i "instr with start", Instr(4, "hello", "l"), 4
ct_eq_i "instr not found", Instr("hello", "z"), 0
ct_eq_i "instr whole", Instr("hello", "hello"), 1
ct_eq_i "instr longer pattern", Instr("hi", "high"), 0
ct_eq_i "instr case matters", Instr("Hello", "h"), 0

ct_eq_s "lcase", LCase$("HeLLo 12"), "hello 12"
ct_eq_s "ucase", UCase$("HeLLo 12"), "HELLO 12"
ct_eq_s "space", Space$(3), "   "
ct_eq_i "space 0", Len(Space$(0)), 0
ct_eq_s "string of a character", String$(3, "ab"), "aaa"
ct_eq_s "string of a code", String$(3, 65), "AAA"
ct_eq_i "longest string", Len(String$(255, "x")), 255

s$ = String$(200, "a")
On Error Skip
s$ = s$ + String$(100, "b")
ct_err "string longer than 255", "too long"
ct_eq_i "string unchanged after the error", Len(s$), 200

' --- FIELD$
ct_eq_s "field 1", Field$("foo,boo,zoo", 1, ","), "foo"
ct_eq_s "field 2", Field$("foo,boo,zoo", 2, ","), "boo"
ct_eq_s "field last", Field$("foo,boo,zoo", 3, ","), "zoo"
ct_eq_s "field past the end", Field$("foo,boo,zoo", 5, ","), ""
ct_eq_s "field two delimiters", Field$("a;b,c", 2, ",;"), "b"
ct_eq_s "field empty field", Field$("a,,c", 2, ","), ""
q$ = "foo,'boo,zoo',doo"
ct_eq_s "field quoted", Field$(q$, 3, ",", "'"), "doo"
ct_eq_s "field quotes kept", Field$("foo, 'boo, zoo', doo", 2, ",", "'"), "'boo, zoo'"
s$ = "a,'xyz"
s$ = "a,'"
ct_eq_s "field quote at the end", Field$(s$, 2, ",", "'"), "'"
' a space among the delimiters splits words (PicoMite de4e7d4, CMM2 d1b91e6)
ct_eq_s "field space", Field$("one two three", 2, " "), "two"
ct_eq_s "field spaces run", Field$("MOVE   3  4", 3, " "), "4"
ct_eq_s "field spaces past the end", Field$("MOVE   3  4", 4, " "), ""
ct_eq_s "field space at the start", Field$(" a b", 2, " "), "b"
ct_eq_s "field comma or space", Field$("a, b c", 3, ", "), "c"
ct_eq_s "field comma space comma", Field$("a ,, b", 3, ", "), "b"
ct_eq_s "field space quoted", Field$("say 'hello  world' now", 2, " ", "'"), "'hello  world'"

' --- TRIM$
ct_eq_s "trim default is left", Trim$("  ab  "), "ab  "
ct_eq_s "trim both", Trim$("  ab  ", " ", "B"), "ab"
ct_eq_s "trim right of a mask", Trim$("xxabxx", "x", "R"), "xxab"
ct_eq_s "trim mask of two characters", Trim$("xyabyx", "xy", "B"), "ab"

' --- CHOICE
ct_eq_s "choice true string", Choice(1, "a", "b"), "a"
ct_eq_i "choice false integer", Choice(0, 10, 20), 20
ct_eq_f "choice float", Choice(3 > 2, 1.5, 2.5), 1.5, 1e-12

' --- EVAL
ct_eq_i "eval integer", Eval("2+3*4"), 14
ct_eq_f "eval float", Eval("Cos(Rad(60)) * 100"), 50, 1e-9
t$ = "Left$(" + Chr$(34) + "hello" + Chr$(34) + ",2)"
ct_eq_s "eval string", Eval(t$), "he"
n = 7
ct_eq_i "eval sees variables", Eval("n * 6"), 42

' --- CAT INC
s$ = "ab"
Cat s$, "cd"
ct_eq_s "cat", s$, "abcd"
i = 5
Inc i
ct_eq_i "inc", i, 6
Inc i, 10
ct_eq_i "inc by", i, 16
Inc i, -20
ct_eq_i "inc negative", i, -4
x = 1.5
Inc x, 0.25
ct_eq_f "inc float", x, 1.75, 1e-12

' --- BYTE BIT
s$ = "ABC"
ct_eq_i "byte function", Byte(s$, 2), 66
Byte(s$, 2) = 98
ct_eq_s "byte command", s$, "AbC"
i = 0
Bit(i, 3) = 1
ct_eq_i "bit command sets", i, 8
ct_eq_i "bit function", Bit(i, 3), 1
ct_eq_i "bit function clear bit", Bit(i, 2), 0
Bit(i, 3) = 0
ct_eq_i "bit command clears", i, 0
Bit(i, 40) = 1
ct_eq_i "bit 40", i, 1099511627776

' --- MID$ of a string set to the same string (30 Dec 2026: it read what it had just written)
s$ = "ABCDEFGH"
Mid$(s$, 2) = s$
ct_eq_s "mid$ command with the string itself", s$, "AABCDEFG"
s$ = "ABCDEFGH"
Mid$(s$, 2, 3) = s$
ct_eq_s "mid$ command with the string itself, a length", s$, "AABCDEFGHEFGH"
s$ = "ABCD"
Mid$(s$, 3, 0) = s$
ct_eq_s "mid$ command, the string itself inserted", s$, "ABABCDCD"
s$ = "ABC"
Inc s$, s$
ct_eq_s "inc with the string itself", s$, "ABCABC"
s$ = "ABC"
Cat s$, s$
ct_eq_s "cat with the string itself", s$, "ABCABC"

' --- characters
s$ = Chr$(0) + "a" + Chr$(255)
ct_eq_i "string holds a zero byte", Len(s$), 3
ct_eq_i "zero byte reads back", Asc(Left$(s$, 1)), 0
ct_eq_i "byte 255 reads back", Asc(Right$(s$, 1)), 255

ct_end
End
