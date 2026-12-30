' REQ: DISPLAY
' DIALECT: any
' COVERS: PIXEL LINE BOX RBOX CIRCLE TRIANGLE POLYGON ARC TEXT
' A FUNCTION in an argument of a graphics command is called once (core/once.bas has the others). The commands that take
' whole arrays looked an element up to see which it was, and again for its value; POLYGON with several polygons worked
' its colours out for each of them (30 Dec 2026).
Option Explicit
On Error Skip
Option Console Serial
On Error Clear
ct_begin "oncedraw"
Dim Integer cnt
Dim Integer e(3) = (20, 20, 20, 20), px(1) = (10, 40), py(1) = (10, 40), rr(1) = (5, 5)
Dim Float ef(3) = (20, 20, 20, 20)
Dim Integer two(1) = (4, 4), qx(7) = (10,60,60,10,80,99,99,80), qy(7) = (10,10,60,60,10,10,60,60)
CLS
cnt = 0 : Pixel e(fn(1)), e(fn(2)), fn(255) : ct_eq_i "PIXEL", cnt, 3
cnt = 0 : Pixel ef(fn(1)), ef(fn(2)) : ct_eq_i "PIXEL, float elements", cnt, 2
cnt = 0 : Pixel px(), py(), e(fn(1)) : ct_eq_i "PIXEL of arrays", cnt, 1
cnt = 0 : Line e(fn(1)), e(fn(2)), 40, 40, 1, fn(255) : ct_eq_i "LINE", cnt, 3
cnt = 0 : Box e(fn(1)), e(fn(2)), e(fn(3)), 20, 1, fn(255) : ct_eq_i "BOX", cnt, 4
cnt = 0 : Box px(), py(), e(fn(1)), e(fn(2)), 1, e(fn(3)) : ct_eq_i "BOX of arrays", cnt, 3
cnt = 0 : RBox e(fn(1)), e(fn(2)), 20, 20, 3, fn(255) : ct_eq_i "RBOX", cnt, 3
cnt = 0 : Circle e(fn(1)), e(fn(2)), e(fn(3)), 1, 1, fn(255) : ct_eq_i "CIRCLE", cnt, 4
cnt = 0 : Circle px(), py(), rr(), e(fn(1)), ef(fn(2)), e(fn(3)) : ct_eq_i "CIRCLE of arrays", cnt, 3
cnt = 0 : Triangle e(fn(1)), e(fn(2)), 40, 40, 5, 30, fn(255) : ct_eq_i "TRIANGLE", cnt, 3
cnt = 0 : Arc e(fn(1)), e(fn(2)), 10, 15, 0, 90, fn(255) : ct_eq_i "ARC", cnt, 3
cnt = 0 : Text e(fn(1)), e(fn(2)), txt$("a"), txt$("LT"), 1, 1, fn(255) : ct_eq_i "TEXT", cnt, 5
cnt = 0 : Polygon fn(4), qx(), qy(), fn(255), fn(128) : ct_eq_i "POLYGON", cnt, 3
cnt = 0 : Polygon two(), qx(), qy(), fn(255), fn(128) : ct_eq_i "POLYGON, two of them", cnt, 2
cnt = 0 : Polygon two(), qx(), qy(), e(fn(1)), e(fn(2)) : ct_eq_i "POLYGON, two, the colours elements", cnt, 2
CLS
Pixel 0, 0, RGB(GREEN)
Polygon two(), qx(), qy(), RGB(GREEN), RGB(GREEN)
ct_eq_i "POLYGON fills the first", Pixel(30, 30), Pixel(0, 0)
ct_eq_i "and the second", Pixel(90, 30), Pixel(0, 0)
CLS
Pixel 0, 0, RGB(RED)
Box px(), py(), 10, 10, 1, RGB(RED), RGB(RED)
ct_eq_i "BOX of arrays draws the first", Pixel(15, 15), Pixel(0, 0)
ct_eq_i "and the second", Pixel(45, 45), Pixel(0, 0)
ct_end
End

Function fn(k As Integer) As Integer
  Inc cnt
  fn = k
End Function
Function txt$(k$)
  Inc cnt
  txt$ = k$
End Function
