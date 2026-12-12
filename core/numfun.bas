' REQ: none
' DIALECT: any
' COVERS: ABS( SGN( INT( FIX( CINT( SQR( EXP( LOG( SIN( COS( TAN( ATN( ASIN( ACOS( ATAN2( DEG( RAD( PI MAX( MIN( RND
Option Explicit
ct_begin "numfun"
Const TOL = 1e-9
Dim Integer i, n, lo, hi
Dim Float x, sum

ct_eq_i "abs integer", Abs(-3), 3
ct_eq_f "abs float", Abs(-3.5), 3.5, TOL
ct_eq_i "sgn negative", Sgn(-2), -1
ct_eq_i "sgn zero", Sgn(0), 0
ct_eq_i "sgn positive", Sgn(5.5), 1

ct_eq_i "int positive", Int(3.7), 3
ct_eq_i "int negative goes down", Int(-3.7), -4
ct_eq_i "fix positive", Fix(3.7), 3
ct_eq_i "fix negative truncates", Fix(-3.7), -3
ct_eq_i "cint down", Cint(45.47), 45
ct_eq_i "cint up", Cint(45.57), 46
ct_eq_i "cint negative", Cint(-34.45), -34
ct_eq_i "cint negative away", Cint(-34.55), -35

ct_eq_f "sqr exact", Sqr(16), 4, TOL
ct_eq_f "sqr 2", Sqr(2), 1.4142135623730951, TOL
ct_eq_f "exp 0", Exp(0), 1, TOL
ct_eq_f "exp 1", Exp(1), 2.718281828459045, TOL
ct_eq_f "log 1", Log(1), 0, TOL
ct_eq_f "log of exp", Log(Exp(2)), 2, TOL
ct_eq_f "log 10", Log(10), 2.302585092994046, TOL

ct_eq_f "pi", Pi, 3.141592653589793, TOL
ct_eq_f "sin 0", Sin(0), 0, TOL
ct_eq_f "sin pi/2", Sin(Pi / 2), 1, TOL
ct_eq_f "sin pi/6", Sin(Pi / 6), 0.5, TOL
ct_eq_f "cos 0", Cos(0), 1, TOL
ct_eq_f "cos pi", Cos(Pi), -1, TOL
ct_eq_f "cos pi/3", Cos(Pi / 3), 0.5, TOL
ct_eq_f "tan pi/4", Tan(Pi / 4), 1, TOL
ct_eq_f "atn 1", Atn(1) * 4, Pi, TOL
ct_eq_f "asin 1", ASin(1), Pi / 2, TOL
ct_eq_f "asin 0.5", ASin(0.5), Pi / 6, TOL
ct_eq_f "acos 0", ACos(0), Pi / 2, TOL
ct_eq_f "acos 1", ACos(1), 0, TOL
ct_eq_f "atan2 first quadrant", Atan2(1, 1), Pi / 4, TOL
ct_eq_f "atan2 second quadrant", Atan2(1, -1), 3 * Pi / 4, TOL
ct_eq_f "atan2 third quadrant", Atan2(-1, -1), -3 * Pi / 4, TOL
ct_eq_f "deg", Deg(Pi), 180, TOL
ct_eq_f "rad", Rad(180), Pi, TOL
ct_eq_f "sin squared plus cos squared", Sin(1.2) ^ 2 + Cos(1.2) ^ 2, 1, TOL

Option Angle Degrees
ct_eq_f "degrees: sin 90", Sin(90), 1, TOL
ct_eq_f "degrees: cos 60", Cos(60), 0.5, TOL
ct_eq_f "degrees: atn 1", Atn(1), 45, TOL
ct_eq_f "degrees: asin 1", ASin(1), 90, TOL
Option Angle Radians
ct_eq_f "radians again: sin pi/2", Sin(Pi / 2), 1, TOL

ct_eq_i "max integers", Max(1, 5, 3), 5
ct_eq_i "min integers", Min(4, 2, 8), 2
ct_eq_f "max floats", Max(1.5, 2.5), 2.5, TOL
ct_eq_f "min negative", Min(-1.5, 2), -1.5, TOL

' RND: only its range and its spread. A seeded sequence is not portable (RANDOMIZE does nothing on the RP2350).
lo = 0 : hi = 0 : sum = 0
For i = 1 To 1000
  x = Rnd
  If x < 0 Or x >= 1 Then n = n + 1
  If x < 0.1 Then lo = lo + 1
  If x >= 0.9 Then hi = hi + 1
  sum = sum + x
Next i
ct_eq_i "rnd in [0,1) 1000 times", n, 0
ct_true "rnd mean near 0.5", sum / 1000 > 0.4 And sum / 1000 < 0.6
ct_true "rnd reaches the bottom tenth", lo > 40 And lo < 180
ct_true "rnd reaches the top tenth", hi > 40 And hi < 180

On Error Skip
x = Sqr(-1)
ct_err "sqr of a negative", ""
On Error Skip
x = Log(0)
ct_err "log of zero", ""
On Error Skip
x = ASin(2)
ct_err "asin out of range", ""

ct_end
End
