' REQ: none
' DIALECT: any
' COVERS: =< => NOT INV AND OR XOR MOD
' COVERS: + - * / \ MOD ^ AND OR XOR NOT INV << >> = <> < > <= >=
Option Explicit
ct_begin "expr"
Dim Integer i, j
Dim Float x
Dim String s$

' --- precedence
ct_eq_i "mul before add", 2 + 3 * 4, 14
ct_eq_i "parentheses first", (2 + 3) * 4, 20
ct_eq_f "power before mul", 2 * 3 ^ 2, 18, 1e-9
ct_eq_i "left to right subtract", 10 - 4 - 3, 3
ct_eq_f "left to right divide", 100 / 10 / 5, 2, 1e-12
ct_eq_i "unary minus", -3 + 5, 2
ct_eq_i "compare after arithmetic", 2 + 2 = 4, 1
ct_eq_i "and after compare", 1 = 1 And 2 = 2, 1

' --- integer arithmetic
ct_eq_i "integer add", 2000000000 + 2000000000, 4000000000
ct_eq_i "integer multiply 64 bit", 3000000000 * 3, 9000000000
ct_eq_i "integer exact above 2^53", 123456789012345678 + 1, 123456789012345679
ct_eq_i "largest integer literal", 9223372036854775807 - 9223372036854775806, 1
ct_eq_i "integer divide", 7 \ 2, 3
ct_eq_i "integer divide negative truncates", -7 \ 2, -3
ct_eq_i "mod", 7 Mod 3, 1
ct_eq_i "mod negative", -7 Mod 3, -1
ct_eq_i "mod exact", 9 Mod 3, 0

' --- float arithmetic
ct_eq_f "divide gives a float", 7 / 2, 3.5, 1e-12
ct_eq_f "mixed integer and float", 1 + 0.5, 1.5, 1e-12
ct_eq_f "double precision", 0.1 + 0.2, 0.3, 1e-12
ct_eq_f "exponent literal", 1.5E3, 1500, 1e-9
ct_eq_f "negative exponent literal", 25e-2, 0.25, 1e-12
ct_eq_f "power", 2 ^ 10, 1024, 1e-9
ct_eq_f "power fractional", 9 ^ 0.5, 3, 1e-9
ct_eq_f "power negative exponent", 2 ^ -1, 0.5, 1e-12
ct_eq_f "power of a negative base", (-2) ^ 2, 4, 1e-9
ct_eq_f "large float", 1e300 * 10, 1e301, 1e290

' --- float to integer on assignment: rounds to nearest, halves away from zero
i = 2.4 : ct_eq_i "assign 2.4 to integer", i, 2
i = 2.5 : ct_eq_i "assign 2.5 to integer", i, 3
i = 3.5 : ct_eq_i "assign 3.5 to integer", i, 4
i = -2.5 : ct_eq_i "assign -2.5 to integer", i, -3
i = -2.4 : ct_eq_i "assign -2.4 to integer", i, -2

' --- literals in other bases
ct_eq_i "hex literal", &HFF, 255
ct_eq_i "hex literal lower case", &hff, 255
ct_eq_i "octal literal", &O17, 15
ct_eq_i "binary literal", &B1010, 10
ct_eq_i "hex literal 64 bit", &HFFFFFFFFFFFFFFFF, -1
ct_eq_i "hex literal top bit", &H7FFFFFFFFFFFFFFF, 9223372036854775807

' --- bitwise and logical
ct_eq_i "and", 12 And 10, 8
ct_eq_i "or", 12 Or 10, 14
ct_eq_i "xor", 12 Xor 10, 6
ct_eq_i "inv 0", Inv 0, -1
ct_eq_i "inv", Inv &HF0, -241
ct_eq_i "not 0", Not 0, 1
ct_eq_i "not nonzero", Not 5, 0
ct_eq_i "shift left", 1 << 10, 1024
ct_eq_i "shift right", 1024 >> 3, 128
ct_eq_i "shift left 40", 1 << 40, 1099511627776
ct_eq_i "and 64 bit", &HFFFFFFFF00000000 And &H0000FFFFFFFF0000, &H0000FFFF00000000

' --- comparison
ct_eq_i "greater true", 3 > 2, 1
ct_eq_i "greater false", 2 > 3, 0
ct_eq_i "less or equal", 3 <= 3, 1
ct_eq_i "greater or equal", 2 >= 3, 0
ct_eq_i "not equal", 2 <> 3, 1
ct_eq_i "=< is <=", 2 =< 3, 1
ct_eq_i "=> is >=", 3 => 2, 1
ct_eq_i "integer equals float", 3 = 3.0, 1
ct_eq_i "string equal", "abc" = "abc", 1
ct_eq_i "string case matters", "ABC" = "abc", 0
ct_eq_i "string less", "abc" < "abd", 1
ct_eq_i "shorter string is less", "ab" < "abc", 1
ct_eq_i "upper case before lower", "B" < "a", 1
ct_eq_i "string greater", "b" > "abc", 1

' --- strings
s$ = "ab" + "cd" + "ef"
ct_eq_s "string concat", s$, "abcdef"

' --- errors
On Error Skip
i = 1 \ 0
ct_err "integer divide by zero", "Divide by zero"
On Error Skip
x = 1 / 0
ct_err "divide by zero", "Divide by zero"
j = 0
On Error Skip
i = 5 Mod j
ct_err "mod by zero", "Divide by zero"

ct_end
End
