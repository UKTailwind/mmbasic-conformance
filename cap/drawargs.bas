' REQ: DISPLAY
' DIALECT: any
' COVERS: POLYGON PIXEL
' A colour that a FUNCTION gives, the FUNCTION drawing the same kind of shape: the filled polygon's points and the
' fill's stack were in place before the arguments were worked out, and the inner drawing took them (30 Dec 2026).
Option Explicit
On Error Skip
Option Console Serial
On Error Clear
ct_begin "drawargs"
Dim Integer inner
Dim Float x(3) = (10, 60, 60, 10), y(3) = (10, 10, 40, 40)
Dim Float two(1) = (4, 4), xx(7) = (10, 60, 60, 10, 110, 160, 160, 110), yy(7) = (10, 10, 40, 40, 10, 10, 40, 40)
CLS
Pixel 0, 0, RGB(GREEN)
Pixel 1, 0, RGB(RED)
Polygon 4, x(), y(), shape(), shape()
ct_eq_i "a filled polygon, its colours from a FUNCTION that draws one", Pixel(30, 30), Pixel(0, 0)
ct_eq_i "the one inside is drawn too", Pixel(100, 15), Pixel(1, 0)
If ct_family$ = "cmm2" Then
  CLS
  Pixel 0, 0, RGB(GREEN)
  Pixel 1, 0, RGB(RED)
  Box 10, 10, 50, 50, 1, RGB(WHITE)
  Pixel Fill 20, 20, flood()
  ct_eq_i "pixel fill, its colour from a FUNCTION that fills", Pixel(30, 30), Pixel(0, 0)
  ct_eq_i "the fill inside is right too", Pixel(100, 30), Pixel(1, 0)
  ct_eq_i "and neither went outside its box", Pixel(5, 30), Pixel(5, 5)
  On Error Skip
  Pixel Fill 20, 20, "x" + 1
  ct_err "a pixel fill with a bad colour", ""
  ' a comma with no fill colour after it: the outline alone (its points were written through a pointer to no memory)
  CLS
  Pixel 0, 0, RGB(GREEN)
  Polygon 4, x(), y(), RGB(GREEN),
  ct_eq_i "a polygon with a comma after its colour: the outline", Pixel(30, 10), Pixel(0, 0)
  ct_eq_i "is not filled", Pixel(30, 30), Pixel(5, 5)
  CLS
  Pixel 0, 0, RGB(GREEN)
  Polygon two(), xx(), yy(), RGB(GREEN),
  ct_eq_i "two polygons with a comma after their colour", Pixel(30, 10) + Pixel(130, 10), 2 * Pixel(0, 0)
  ct_eq_i "are not filled", Pixel(30, 30) + Pixel(130, 30), 2 * Pixel(5, 5)
Else
  ct_skip "pixel fill", "the CMM2's"
EndIf
CLS
On Error Skip
Polygon 4, x()
ct_err "a polygon with no y coordinates (they were read from memory that held no argument)", ""
CLS
ct_end
End

Function shape()
  Local Float a(2) = (80, 120, 100), b(2) = (10, 10, 40)
  Polygon 3, a(), b(), 0, RGB(RED)
  shape = RGB(GREEN)
End Function

Function flood()
  Local Integer big(2000)
  big(1999) = 5
  Box 80, 10, 50, 50, 1, RGB(WHITE)
  Pixel Fill 90, 20, RGB(RED)
  flood = RGB(GREEN)
End Function
