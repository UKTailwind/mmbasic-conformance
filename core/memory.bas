' REQ: none
' DIALECT: any
' COVERS: PEEK( POKE PEEK(-VARADDR PEEK(-VAR PEEK(-BYTE PEEK(-SHORT PEEK(-WORD PEEK(-INTEGER PEEK(-FLOAT
' COVERS: POKE-BYTE POKE-SHORT POKE-WORD POKE-INTEGER POKE-FLOAT POKE-VAR
' Only the program's own variables are read and written.
Option Explicit
ct_begin "memory"
Dim Integer v = &H1122334455667788, ad, arr(3) = (1, 2, 3, 4)
Dim Float f = 1.5
Dim String s$ = "ABC"

ad = Peek(VarAddr v)
ct_true "varaddr gives an address", ad <> 0
ct_eq_i "peek byte: the low byte is first", Peek(Byte ad), &H88
ct_eq_i "peek byte at an offset", Peek(Byte ad + 7), &H11
ct_eq_i "peek short", Peek(Short ad), &H7788
ct_eq_i "peek word", Peek(Word ad), &H55667788
ct_eq_i "peek integer", Peek(Integer ad), &H1122334455667788
ct_eq_i "peek var with an offset", Peek(Var v, 1), &H77

Poke Byte ad, &HFF
ct_eq_i "poke byte", v, &H11223344556677FF
Poke Short ad, &H1234
ct_eq_i "poke short", v, &H1122334455661234
Poke Word ad, &H0A0B0C0D
ct_eq_i "poke word", v, &H112233440A0B0C0D
Poke Integer ad, 42
ct_eq_i "poke integer", v, 42
Poke Var v, 1, 1
ct_eq_i "poke var with an offset", v, 298

ad = Peek(VarAddr f)
ct_eq_f "peek float", Peek(Float ad), 1.5, 0
Poke Float ad, 2.25
ct_eq_f "poke float", f, 2.25, 0

ad = Peek(VarAddr arr())
ct_eq_i "an array's elements are 8 bytes apart", Peek(Integer ad + 16), 3
Poke Integer ad + 8, 77
ct_eq_i "poke into an array element", arr(1), 77

ct_eq_i "a string's first byte is its length", Peek(Var s$, 0), 3
ct_eq_i "then its characters", Peek(Var s$, 2), Asc("B")
Poke Var s$, 1, Asc("Z")
ct_eq_s "poke into a string", s$, "ZBC"

ct_end
End
