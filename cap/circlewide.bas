' REQ: DISPLAY
' DIALECT: cmm2
' COVERS: CIRCLE
' CIRCLE with no fill and a line wider than its radius: a filled disc. With a radius of 0 to 2 and a line of 32 or more it
' wrote zeros through the memory above its bit map and restarted the CMM2; with others it could clear a bit outside it
' (31 December 2026). A negative aspect did the same to any such circle.
Option Explicit
ct_begin "circlewide"
Dim Integer r, w, i, bad, red, black
Dim Integer guard(31), more(31), px(2) = (300, 300, 300), py(2) = (200, 200, 200)
Dim Integer rr(2) = (1, 2, 5), ww(2) = (100, 100, 20)
For i = 0 To 31 : guard(i) = -1 : more(i) = -1 : Next i
CLS
Pixel 0, 0, RGB(RED) : red = Pixel(0, 0) : black = Pixel(1, 0)
Circle 300, 200, 1, 100, , RGB(RED)
ct_true "CIRCLE of radius 1 with a line of 100", 1
Circle 300, 200, 0, 32, , RGB(RED)
Circle 300, 200, 2, 100, , RGB(RED)
ct_true "of radius 0 with 32, and 2 with 100", 1
' a circle that grows from nothing with a thick line
For r = 0 To 60
  Circle 300, 200, r, 40, , RGB(RED)
Next r
ct_true "one that grows from radius 0 with a line of 40", 1
CLS
Circle 300, 200, 20, 60, , RGB(RED)
ct_eq_i "a line wider than the radius fills the middle", Pixel(300, 200), red
ct_eq_i "and to its edge", Pixel(300, 181), red
ct_eq_i "and not outside it", Pixel(300, 178), black
CLS
Circle 300, 200, 20, 5, , RGB(RED)
ct_eq_i "a narrower one leaves the middle", Pixel(300, 200), black
ct_eq_i "and is drawn", Pixel(300, 183), red
Circle px(), py(), rr(), ww(), , RGB(RED)
ct_true "CIRCLE of arrays, radii of 1, 2 and 5", 1
CLS
Circle 300, 200, 60, 5, -1, RGB(RED)
ct_eq_i "a negative aspect draws the same ring", Pixel(300, 142), red
ct_eq_i "both sides of it", (Pixel(242, 200) = red) + (Pixel(358, 200) = red), 2
ct_eq_i "and not the middle", Pixel(300, 200), black
For r = 0 To 12
  For w = 2 To 100 Step 7
    Circle 300, 200, r, w, , RGB(RED)
  Next w
Next r
For i = 0 To 31 : If guard(i) <> -1 Or more(i) <> -1 Then Inc bad
Next i
ct_eq_i "the arrays are as they were", bad, 0
CLS
ct_end
End
