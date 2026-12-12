' REQ: MATHNN
' DIALECT: any
' COVERS: MATH-V_OUTER MATH-CONV2D MATH-POOL MATH-SOFTMAX MATH-SIGMOID OPTION-BASE
' The MATH commands for neural networks under OPTION BASE 1: the shapes counted from 1 (from the CMM2's
' tests/cmm2/nnbase1.bas on branch nn-math). A module of its own: OPTION BASE is the whole program's.
Option Explicit
Option Base 1
ct_begin "nnbase1"
Const TOL = 1e-9
Dim Integer i, j

Dim Float va(3) = (1, 2, 3), vb(2) = (4, 5), vo(3, 2)
Math V_Outer va(), vb(), vo()
ct_eq_f "v_outer under base 1: vo(3, 2) = va(3) * vb(2)", vo(3, 2), 15, TOL
ct_eq_f "v_outer under base 1: vo(1, 1)", vo(1, 1), 4, TOL

Dim Float im(4, 4), k2(2, 2) = (1, 1, 1, 1), co(3, 3), po(2, 2)
For j = 1 To 4 : For i = 1 To 4 : im(i, j) = i + 4 * (j - 1) : Next : Next
Math Conv2D im(), k2(), co()
ct_eq_f "conv2d under base 1: co(1, 1)", co(1, 1), 14, TOL
ct_eq_f "conv2d under base 1: co(3, 3)", co(3, 3), 54, TOL
Math Pool im(), 2, po()
ct_eq_f "pool under base 1: po(2, 2)", po(2, 2), 16, TOL

Dim Float sm(3) = (1, 2, 3), sp(3)
Math Softmax sm(), sp()
ct_eq_f "softmax under base 1: sp(3)", sp(3), 0.665240955774822, TOL

Dim Float one(1) = (0), s1(1)
Math Sigmoid one(), s1()
ct_eq_f "sigmoid of a one-element array under base 1", s1(1), 0.5, TOL

ct_end
End
