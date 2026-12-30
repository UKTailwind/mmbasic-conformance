' REQ: none
' DIALECT: any
' COVERS: MATH(-SINH MATH(-COSH MATH(-TANH MATH(-ATAN3 MATH(-RAND
' COVERS: MATH(-CORREL MATH(-MAGNITUDE MATH(-DOTPRODUCT MATH(-M_DETERMINANT MATH(-CRC8 MATH(-CRC16 MATH(-CRC32 MATH(-LOG10
' COVERS: MATH-C_SUB MATH-C_DIV MATH-C_AND MATH-C_OR MATH-C_XOR MATH(-SUM MATH(-MEAN MATH(-MAX MATH(-MIN MATH(-MEDIAN MATH(-SD
' COVERS: MATH MATH( MATH-SET MATH-SCALE MATH-ADD MATH-M_MULT MATH-M_TRANSPOSE MATH-M_INVERSE MATH-V_NORMALISE MATH-V_CROSS MATH-C_ADD MATH-C_MUL
' COVERS: MATH-CLAMP
Option Explicit
ct_begin "math"
Const TOL = 1e-9
Dim Integer i, n
Dim Float x
Dim String s$
Dim Float a(4), b(4), c(4)
Dim Integer ia(4), ib(4), ic(4)

' --- whole-array commands
Math Set 5, a()
ct_eq_f "math set", a(0) + a(4), 10, TOL
Math Scale a(), 2, b()
ct_eq_f "math scale", b(0) + b(4), 20, TOL
Math Add a(), 3, c()
ct_eq_f "math add", c(2), 8, TOL
Math Scale a(), 1, ia()
ct_eq_i "math scale float to integer array", ia(3), 5
For i = 0 To 4 : a(i) = i + 1 : b(i) = 10 * (i + 1) : Next i
Math C_ADD a(), b(), c()
ct_eq_f "math c_add", c(0) + c(4), 66, TOL
Math C_MUL a(), b(), c()
ct_eq_f "math c_mul", c(2), 90, TOL
Math C_SUB b(), a(), c()
ct_eq_f "math c_sub", c(4), 45, TOL
Math C_DIV b(), a(), c()
ct_eq_f "math c_div", c(3), 10, TOL
For i = 0 To 4 : ia(i) = 12 : ib(i) = 10 : Next i
Math C_AND ia(), ib(), ic()
ct_eq_i "math c_and", ic(1), 8
Math C_OR ia(), ib(), ic()
ct_eq_i "math c_or", ic(1), 14
Math C_XOR ia(), ib(), ic()
ct_eq_i "math c_xor", ic(1), 6

' --- statistics
For i = 0 To 4 : a(i) = (i + 1) * 2 : Next i       ' 2 4 6 8 10
ct_eq_f "math(sum)", Math(SUM a()), 30, TOL
ct_eq_f "math(mean)", Math(MEAN a()), 6, TOL
ct_eq_f "math(max)", Math(MAX a()), 10, TOL
ct_eq_f "math(min)", Math(MIN a()), 2, TOL
ct_eq_f "math(median)", Math(MEDIAN a()), 6, TOL
ct_eq_f "math(sd) is the sample deviation", Math(SD a()), Sqr(10), TOL
For i = 0 To 4 : b(i) = a(i) * 3 + 1 : Next i
ct_eq_f "math(correl) of a line is 1", Math(CORREL a(), b()), 1, TOL

' --- vectors and matrices
Dim Float v(2) = (3, 0, 4), w(2), u(2)
Math V_NORMALISE v(), w()
ct_eq_f "v_normalise", w(0) * 10 + w(2) * 10, 14, TOL
ct_eq_f "math(magnitude)", Math(MAGNITUDE v()), 5, TOL
Dim Float p(2) = (1, 0, 0), q(2) = (0, 1, 0)
Math V_CROSS p(), q(), u()
ct_eq_f "v_cross x by y is z", u(0) * 100 + u(1) * 10 + u(2), 1, TOL
ct_eq_f "math(dotproduct)", Math(DOTPRODUCT v(), v()), 25, TOL
Dim Float m(1, 1), mi(1, 1), mt(1, 1), mm(1, 1)
m(0, 0) = 4 : m(1, 0) = 7 : m(0, 1) = 2 : m(1, 1) = 6
ct_eq_f "m_determinant", Math(M_DETERMINANT m()), 10, TOL
Math M_INVERSE m(), mi()
ct_eq_f "m_inverse", mi(0, 0), 0.6, TOL
Math M_MULT m(), mi(), mm()
ct_eq_f "matrix times its inverse: diagonal", mm(0, 0) + mm(1, 1), 2, TOL
ct_eq_f "matrix times its inverse: off diagonal", Abs(mm(1, 0)) + Abs(mm(0, 1)), 0, TOL
Math M_TRANSPOSE m(), mt()
ct_eq_f "m_transpose", mt(1, 0) * 10 + mt(0, 1), 27, TOL
Dim Float sing(1, 1)
sing(0, 0) = 1 : sing(1, 0) = 2 : sing(0, 1) = 2 : sing(1, 1) = 4
On Error Skip
Math M_INVERSE sing(), mi()
ct_err "inverse of a singular matrix", ""

' --- MATH CLAMP: every element held to lo..hi, in() and out() float or integer in any pairing. A case's check is one
' string: the error, or out()'s four values (out() is set to 7 first, so that what an earlier case left cannot pass).
' A limit past the integers' range (1E300, as a ReLU layer has it) gave "Number too large" until 12 December 2026,
' whatever the arrays: the limits are now made integers only for integer in and integer out (CMM2 nn-math 0f80e7b).
Dim Float cl(3) = (-5, 0.5, 2, 9), co(3), cf(3) = (-5, 0, 2, 9), huge(0) = (1E19)
Dim Integer ci(3) = (-5, 0, 2, 9), cj(3), ck(0)
Math Clamp cl(), 0, 1, co()
ct_eq_s "clamp floats, 0 to 1", clf$(co()), "0 0.5 1 1"
Math Clamp ci(), 1, 5, cj()
ct_eq_s "clamp integers, 1 to 5", cli$(cj()), "1 1 2 5"
Math Set 7, co()
On Error Skip
Math Clamp cl(), 0, 1E300, co()
ct_eq_s "clamp floats, 0 to 1E300 (ReLU)", clf$(co()), "0 0.5 2 9"
On Error Clear
Math Set 7, cj()
On Error Skip
Math Clamp ci(), -1E300, 1E300, cj()
ct_eq_s "clamp integers, -1E300 to 1E300: the limits are the integers' ends", cli$(cj()), "-5 0 2 9"
On Error Clear
Math Set 7, cj()
On Error Skip
Math Clamp ci(), 0, 1E300, cj()
ct_eq_s "clamp integers, 0 to 1E300", cli$(cj()), "0 0 2 9"
On Error Clear
Math Set 7, cj()
On Error Skip
Math Clamp cf(), 0, 1E300, cj()
ct_eq_s "clamp floats into integers, 0 to 1E300", cli$(cj()), "0 0 2 9"
On Error Clear
Math Set 7, co()
On Error Skip
Math Clamp ci(), 0, 1E300, co()
ct_eq_s "clamp integers into floats, 0 to 1E300", clf$(co()), "0 0 2 9"
On Error Clear
On Error Skip
Math Clamp huge(), 0, 1E300, ck()
ct_err "clamp: a float too large for the integer out() is still an error", "too large"
On Error Skip
Math Clamp cl(), 2, 1, co()
ct_err "clamp with the low limit above the high", "limit"

' --- the check sums: the standard check values for the text 123456789
s$ = "123456789"
ct_eq_i "crc32 (ISO-HDLC)", Math(CRC32 s$, , , &HFFFFFFFF, &HFFFFFFFF, 1, 1), &HCBF43926
ct_eq_i "crc16 (XMODEM)", Math(CRC16 s$), &H31C3
ct_eq_i "crc16 (CCITT-FALSE)", Math(CRC16 s$, , , &HFFFF), &H29B1
ct_eq_i "crc8", Math(CRC8 s$), &HF4
Dim String none$
ct_eq_i "a crc of an empty string is its two masks", Math(CRC8 none$, , , 5, 3) * 100 + Math(CRC32 none$, , , 5, 3), 606
ia(0) = 1 : ia(1) = 2 : ia(2) = 3 : ia(3) = 4 : ia(4) = 5
n = Math(CRC32 ia())
ct_eq_i "crc32 of an array is the same twice", Math(CRC32 ia()), n
ia(2) = 99
ct_true "crc32 changes when the data changes", Math(CRC32 ia()) <> n

' --- other functions
ct_eq_f "math(log10)", Math(LOG10 1000), 3, TOL
ct_eq_f "math(sinh)", Math(SINH 1), 1.1752011936438014, TOL
ct_eq_f "math(cosh)", Math(COSH 1), 1.5430806348152437, TOL
ct_eq_f "math(tanh)", Math(TANH 1), 0.7615941559557649, TOL
ct_eq_f "math(atan3)", Math(ATAN3 1, 1), Pi / 4, TOL
x = Math(RAND)
ct_true "math(rand) in [0,1)", x >= 0 And x < 1

ct_end
End

' a MATH CLAMP case's result: the error it gave, or out()'s four values
Function clf$(a!())
  If MM.Errno Then
    clf$ = "error: " + MM.ErrMsg$
  Else
    clf$ = Str$(a!(0)) + " " + Str$(a!(1)) + " " + Str$(a!(2)) + " " + Str$(a!(3))
  EndIf
End Function

Function cli$(a%())
  If MM.Errno Then
    cli$ = "error: " + MM.ErrMsg$
  Else
    cli$ = Str$(a%(0)) + " " + Str$(a%(1)) + " " + Str$(a%(2)) + " " + Str$(a%(3))
  EndIf
End Function
