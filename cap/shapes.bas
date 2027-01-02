' REQ: DISPLAY
' DIALECT: any
' COVERS: CIRCLE BOX RBOX
' CIRCLE, BOX and RBOX with a line wider than the shape, one pixel wide or high, with a negative aspect or radius: compared with
' the filled shape (31 December 2026). The CMM2 has these corrections from 8.00.00RC8.
Option Explicit
Option Default Integer
ct_begin "shapes"
Dim red, k, d, r = 3000
' (a CMM2 has the whole circle in memory for this, about r*r/2 bytes: a Generation 1 has no room for 3000)
If Instr(UCase$(MM.Device$), "MAXIMITE") Then r = 2000
CLS
Pixel 0, 0, RGB(RED) : red = Pixel(0, 0)
' a line wider than the radius: the disc, with no pixel missing
CLS : Circle 30, 30, 12, 0, 1, RGB(RED), RGB(RED) : d = cnt()
CLS : Circle 30, 30, 12, 15, 1, RGB(RED)
ct_eq_i "CIRCLE: a line wider than the radius is the disc", cnt(), d
CLS : Circle 30, 30, 12, 0, 2, RGB(RED), RGB(RED) : d = cnt()
CLS : Circle 30, 30, 12, 15, 2, RGB(RED)
ct_eq_i "and with an aspect of 2", cnt(), d
' wider than the ellipse is wide
CLS : Circle 30, 30, 25, 0, 0.3, RGB(RED), RGB(RED) : d = cnt()
CLS : Circle 30, 30, 25, 10, 0.3, RGB(RED)
ct_eq_i "a line wider than a narrow ellipse", cnt(), d
CLS : Circle 30, 30, 25, 10, 0.3, RGB(RED), RGB(BLACK)
ct_eq_i "leaves nothing to fill", cnt(), d
' the ring is the disc without the inner disc
CLS : Circle 30, 30, 20, 0, 1, RGB(RED), RGB(RED) : d = cnt()
CLS : Circle 30, 30, 14, 0, 1, RGB(RED), RGB(RED) : d = d - cnt()
CLS : Circle 30, 30, 20, 6, 1, RGB(RED)
ct_eq_i "a ring is the disc less the inner disc", cnt(), d
CLS : Circle 30, 30, 20, 6, -1, RGB(RED)
ct_eq_i "a negative aspect draws the same", cnt(), d
CLS : Circle 30, 30, -20, 6, 1, RGB(RED)
ct_eq_i "a negative radius draws nothing", cnt(), 0
' only the lines on the screen are worked out: this took more than four seconds
Timer = 0
Circle 30, 30 + r, r, 5, 1, RGB(RED)
k = Timer : d = Pixel(30, 32)           ' (read now: on a screen of 40 columns the next line printed covers it)
ct_true "a radius of " + Str$(r) + " in under two seconds", k < 2000
ct_eq_i "is drawn", d, red
CLS : Box 10, 10, 20, 1, 1, RGB(RED)
ct_eq_i "BOX one pixel high", cnt(), 20
CLS : Box 10, 10, 1, 20, 1, RGB(RED), RGB(BLACK)
ct_eq_i "one pixel wide, with a fill", cnt(), 20
CLS : Box 10, 10, 20, 10, 8, RGB(RED), RGB(BLACK)
ct_eq_i "sides that meet leave nothing to fill", cnt(), 200
CLS : Box 10, 10, 20, 10, 3, RGB(RED), RGB(BLACK)
ct_eq_i "sides that do not leave the middle", cnt(), 144
CLS : RBox 10, 10, 1, 20, 10, RGB(RED), RGB(RED)
ct_eq_i "RBOX one pixel wide, filled", cnt(), 20
CLS : RBox 10, 10, 20, 1, 10, RGB(RED), RGB(RED)
ct_eq_i "and one pixel high", cnt(), 20
CLS
ct_end
End
Function cnt()
  Local i, j, n
  For j = 3 To 57 : For i = 0 To 60
    If Pixel(i, j) = red Then Inc n
  Next i : Next j
  cnt = n
End Function
