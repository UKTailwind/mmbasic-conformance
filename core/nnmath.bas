' REQ: MATHNN STRUCT
' DIALECT: any
' COVERS: MATH-SIGMOID MATH-TANH MATH-SOFTMAX MATH-V_OUTER MATH-CONV2D MATH-POOL MATH-V_MULT MATH-M_TRANSPOSE
' TIME: 120
' The MATH commands for neural networks (CMM2 branch nn-math f9755aa, docs/Neural_Net_Plan.md layer 2), and a
' network that learns XOR with them. From the CMM2's tests/cmm2/nnmath.bas; the XOR outputs are those of
' tests/cmm2/nnmath_xor.py, the same steps in Python. MATHNN: the probe found MATH SIGMOID, so a build without these
' commands has it n/a. Both firmwares (Peter, 12 December 2026: the PicoMite takes the CMM2's math_nn; 51 of 51 on
' the PC3 3.4 with it, before the DIALECT was opened).
Type TP
  x As FLOAT
  y As FLOAT
End Type
Option Explicit
ct_begin "nnmath"
Const TOL = 1e-9
Dim Integer i, j, ep, s
Dim Float rate

' --- SIGMOID
Dim Float a(4) = (0, 2, -2, 800, -800), b(4)
Math Sigmoid a(), b()
ct_eq_f "sigmoid of 0", b(0), 0.5, TOL
ct_eq_f "sigmoid of 2", b(1), 0.880797077977882, TOL
ct_eq_f "sigmoid of -2", b(2), 0.119202922022118, TOL
ct_eq_f "sigmoid of 800 is 1", b(3), 1, TOL
ct_eq_f "sigmoid of -800 is 0 (e^800 is infinite, with no error)", b(4), 0, TOL
Math Sigmoid a(), a()
ct_eq_f "sigmoid in place", a(1), 0.880797077977882, TOL
Dim Float m2(1, 1) = (0, 2, -2, 0), m2o(1, 1)
Math Sigmoid m2(), m2o()
ct_eq_f "sigmoid of a 2D array, element by element", m2o(1, 0), 0.880797077977882, TOL
Dim Float c3(3)
On Error Skip
Math Sigmoid a(), c3()
ct_err "sigmoid: the counts must match", "Array size mismatch"
Dim Integer kk(4)
On Error Skip
Math Sigmoid kk(), b()
ct_err "sigmoid refuses an integer array", "Argument 1 must be a floating point array"
On Error Skip
Math Sigmoid a()
ct_err "sigmoid needs two arrays", "Argument count"

' --- TANH
Dim Float t(1) = (0.5, -1), t2(1)
Math Tanh t(), t2()
ct_eq_f "tanh of 0.5", t2(0), 0.46211715726001, TOL
ct_eq_f "tanh of -1", t2(1), -0.761594155955765, TOL
ct_eq_f "math(tanh x) for one number is as it was", Math(TANH 0.5), 0.46211715726001, TOL

' --- SOFTMAX
Dim Float sm(2) = (1, 2, 3), sp(2)
Math Softmax sm(), sp()
ct_eq_f "softmax of 1, 2, 3: the first", sp(0), 0.09003057317038, TOL
ct_eq_f "softmax of 1, 2, 3: the second", sp(1), 0.244728471054798, TOL
ct_eq_f "softmax of 1, 2, 3: the third", sp(2), 0.665240955774822, TOL
ct_eq_f "softmax adds up to 1", sp(0) + sp(1) + sp(2), 1, TOL
Dim Float big(2) = (1000, 1001, 1002)
Math Softmax big(), big()
ct_eq_f "softmax of 1000, 1001, 1002 in place: the same, with no overflow", big(2), 0.665240955774822, TOL

' --- V_OUTER
Dim Float va(2) = (1, 2, 3), vb(1) = (4, 5), vo(2, 1)
Math V_Outer va(), vb(), vo()
ct_eq_f "v_outer: out(i, j) = a(i) * b(j), (0, 0)", vo(0, 0), 4, TOL
ct_eq_f "v_outer (1, 0)", vo(1, 0), 8, TOL
ct_eq_f "v_outer (2, 1)", vo(2, 1), 15, TOL
Dim Float vbad(1, 2)
On Error Skip
Math V_Outer va(), vb(), vbad()
ct_err "v_outer: out() must be (a's elements, b's elements)", "Array size mismatch"
On Error Skip
Math V_Outer vo(), vb(), vbad()
ct_err "v_outer: a() must be 1D", "Argument 1 must be a 1D floating point array"
Dim p(2) As TP
For i = 0 To 2 : p(i).x = i + 1 : p(i).y = 10 * (i + 1) : Next
Math V_Outer p().y, vb(), vo()
ct_eq_f "v_outer of a member of an array of structures: p().y", vo(2, 1), 150, TOL

' --- CONV2D
Dim Float im(3, 3), k2(1, 1) = (1, 1, 1, 1), co(2, 2), co2(1, 1)
For j = 0 To 3 : For i = 0 To 3 : im(i, j) = i + 4 * j + 1 : Next : Next
Math Conv2D im(), k2(), co()
ct_eq_f "conv2d with a 2x2 kernel of ones: the top left square", co(0, 0), 14, TOL
ct_eq_f "conv2d: the bottom right", co(2, 2), 54, TOL
Math Conv2D im(), k2(), co2(), 2
ct_eq_f "conv2d stride 2: out() is 2 x 2, (1, 1)", co2(1, 1), 54, TOL
ct_eq_f "conv2d stride 2: (1, 0)", co2(1, 0), 3 + 4 + 7 + 8, TOL
Dim Float kr(1, 1) = (0, 1, 0, 0)
Math Conv2D im(), kr(), co()
ct_eq_f "conv2d: the kernel is not turned round, k(1, 0) takes in(x + 1, y)", co(0, 0), 2, TOL
ct_eq_f "conv2d: and further in", co(2, 1), im(3, 1), TOL
On Error Skip
Math Conv2D im(), k2(), co2()
ct_err "conv2d: out() must be the right size", "Array size mismatch"
Dim Float kbig(4, 1)
On Error Skip
Math Conv2D im(), kbig(), co()
ct_err "conv2d: a kernel wider than the array", "Kernel larger than the array"
Dim Float i3(2, 2)
On Error Skip
Math Conv2D i3(), k2(), k2()
ct_err "conv2d: out() cannot be the kernel", "Destination array same as source"
On Error Skip
Math Conv2D im(), k2(), co(), 0
ct_err "conv2d: stride 0", "0 is invalid (valid is 1 to 65535)"

' --- POOL
Dim Float po(1, 1)
Math Pool im(), 2, po()
ct_eq_f "pool: the largest of each 2x2 square, (0, 0)", po(0, 0), 6, TOL
ct_eq_f "pool (1, 0)", po(1, 0), 8, TOL
ct_eq_f "pool (1, 1)", po(1, 1), 16, TOL
Math Pool im(), 2, po(), Average
ct_eq_f "pool average (0, 0)", po(0, 0), 3.5, TOL
ct_eq_f "pool average (1, 1)", po(1, 1), 13.5, TOL
Math Pool im(), 2, po(), Max
ct_eq_f "pool max, the default, named", po(1, 1), 16, TOL
Dim Float i5(4, 4), p5(1, 1)
For j = 0 To 4 : For i = 0 To 4 : i5(i, j) = i + 5 * j : Next : Next
Math Pool i5(), 2, p5()
ct_eq_f "pool of a 5x5 array: the last row and column are left over", p5(1, 1), 18, TOL
On Error Skip
Math Pool im(), 5, po()
ct_err "pool: a square larger than the array", "5 is invalid (valid is 1 to 4)"
On Error Skip
Math Pool im(), 2, po(), Median
ct_err "pool: only MAX or AVERAGE", "Invalid syntax"

' --- a network that learns XOR: 2 inputs, 4 hidden, 1 output, sigmoid, 1000 rounds
Dim Float xs(1, 3) = (0,0, 0,1, 1,0, 1,1), ts(3) = (0,1,1,0)
Dim Float w1(1, 3), b1(3), w2(3, 0), b2(0), w2t(0, 3)
Dim Float xv(1), hv(3), yv(0), d2(0), d1(3), g1(3), g2(0), dw1(1, 3), dw2(3, 0), tv(0)
For i = 0 To 1 : For j = 0 To 3 : w1(i, j) = Sin((i * 4 + j + 1) * 1.7) : Next : Next
For j = 0 To 3 : w2(j, 0) = Sin((j + 100) * 1.7) : Next
rate = 1
For ep = 1 To 1000
  For s = 0 To 3
    xv(0) = xs(0, s) : xv(1) = xs(1, s) : tv(0) = ts(s)
    Math V_Mult w1(), xv(), hv() : Math C_Add hv(), b1(), hv() : Math Sigmoid hv(), hv()
    Math V_Mult w2(), hv(), yv() : Math C_Add yv(), b2(), yv() : Math Sigmoid yv(), yv()
    ' the output's error times the sigmoid's slope, y * (1 - y)
    Math C_Sub yv(), tv(), d2()
    Math Scale yv(), -1, g2() : Math Add g2(), 1, g2() : Math C_Mul g2(), yv(), g2()
    Math C_Mul d2(), g2(), d2()
    ' the hidden layer's: the output's error back through w2, times h * (1 - h)
    Math M_Transpose w2(), w2t()
    Math V_Mult w2t(), d2(), d1()
    Math Scale hv(), -1, g1() : Math Add g1(), 1, g1() : Math C_Mul g1(), hv(), g1()
    Math C_Mul d1(), g1(), d1()
    ' the weights and the biases
    Math V_Outer hv(), d2(), dw2() : Math Scale dw2(), -rate, dw2() : Math C_Add w2(), dw2(), w2()
    Math V_Outer xv(), d1(), dw1() : Math Scale dw1(), -rate, dw1() : Math C_Add w1(), dw1(), w1()
    Math Scale d2(), -rate, d2() : Math C_Add b2(), d2(), b2()
    Math Scale d1(), -rate, d1() : Math C_Add b1(), d1(), b1()
  Next
Next
Dim Float xorwant(3) = (0.038624049273, 0.957238659483, 0.958049093232, 0.046073124921)
For s = 0 To 3
  xv(0) = xs(0, s) : xv(1) = xs(1, s)
  Math V_Mult w1(), xv(), hv() : Math C_Add hv(), b1(), hv() : Math Sigmoid hv(), hv()
  Math V_Mult w2(), hv(), yv() : Math C_Add yv(), b2(), yv() : Math Sigmoid yv(), yv()
  ct_eq_f "xor " + Str$(xs(0, s)) + Str$(xs(1, s)) + ": the trained output, as in Python", yv(0), xorwant(s), 1e-6
  ct_eq_i "xor " + Str$(xs(0, s)) + Str$(xs(1, s)) + ": on the right side of 0.5", yv(0) > 0.5, ts(s)
Next

ct_end
End
