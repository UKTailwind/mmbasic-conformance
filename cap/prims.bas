' REQ: DISPLAY FRAMEBUFFER
' DIALECT: any
' COVERS: MM.HRES MM.VRES MM.FONTWIDTH MM.FONTHEIGHT RGB(
' COVERS: PIXEL PIXEL( LINE BOX RBOX CIRCLE TRIANGLE POLYGON CLS TEXT FRAMEBUFFER
' Drawn in framebuffer F, not on the screen, and read back with PIXEL(). Only white on black is used and a pixel is
' only ever asked "set or not", so the result does not depend on the colour depth of the mode or on a panel.
' Everything is drawn within 320 by 240, the smallest screen there is.
Option Explicit
' The #CT lines must not be drawn on what is being tested: where the screen is the console, PRINT goes to it.
' (A temporary option: it is reset when the program ends. A build with no console on its display refuses it.)
On Error Skip
Option Console Serial
On Error Clear
ct_begin "prims"
Const W = RGB(255, 255, 255)
Dim Integer i, n, x, y
Dim Integer px(3) = (10, 50, 50, 10), py(3) = (195, 195, 235, 235)

ct_true "the display has a size", MM.HRes >= 320 And MM.VRes >= 240
FRAMEBUFFER Create
FRAMEBUFFER Write F
CLS 0
ct_eq_i "cls clears: nothing set in a 60 by 60 square", lit%(0, 0, 59, 59), 0

' --- PIXEL
Pixel 10, 10, W
ct_true "pixel sets a pixel", Pixel(10, 10) <> 0
ct_eq_i "pixel sets only that pixel", lit%(8, 8, 12, 12), 1
Pixel 10, 10, 0
ct_eq_i "pixel in black clears it", lit%(8, 8, 12, 12), 0

' --- LINE
Line 10, 20, 50, 20, 1, W
ct_eq_i "horizontal line: 41 pixels", lit%(0, 18, 70, 22), 41
ct_true "horizontal line: both ends", Pixel(10, 20) <> 0 And Pixel(50, 20) <> 0
ct_true "horizontal line: nothing beyond the ends", Pixel(9, 20) = 0 And Pixel(51, 20) = 0
Line 80, 10, 80, 40, 1, W
ct_eq_i "vertical line: 31 pixels", lit%(78, 5, 82, 45), 31
Line 100, 10, 130, 40, 1, W
ct_eq_i "diagonal line: 31 pixels", lit%(98, 8, 132, 42), 31
ct_true "diagonal line: the middle is on it", Pixel(115, 25) <> 0
Line 150, 10, 190, 10, 3, W
ct_eq_i "a line 3 wide: 41 by 3 pixels", lit%(145, 5, 195, 20), 123

' --- BOX
Box 10, 60, 20, 10, 1, W
ct_true "box: the four corners", Pixel(10, 60) <> 0 And Pixel(29, 60) <> 0 And Pixel(10, 69) <> 0 And Pixel(29, 69) <> 0
ct_eq_i "box outline: 2*20 + 2*8 pixels", lit%(5, 55, 35, 75), 56
ct_true "box outline: the inside is empty", Pixel(15, 65) = 0
Box 50, 60, 20, 10, 1, W, W
ct_eq_i "filled box: 20 by 10 pixels", lit%(45, 55, 75, 75), 200
Box 90, 60, 20, 10, 0, W, W
ct_eq_i "filled box with no border: 20 by 10 pixels", lit%(85, 55, 115, 75), 200

' --- CIRCLE
Circle 200, 100, 20, 1, 1, W
ct_true "circle: the four compass points", Pixel(220, 100) <> 0 And Pixel(180, 100) <> 0 And Pixel(200, 80) <> 0 And Pixel(200, 120) <> 0
ct_true "circle outline: the centre is empty", Pixel(200, 100) = 0
ct_true "circle: nothing outside the radius", Pixel(221, 100) = 0 And Pixel(200, 121) = 0
n = lit%(175, 75, 225, 125)
ct_true "circle outline: about 2*pi*r pixels (100 to 140)", n >= 100 And n <= 140
Circle 260, 100, 20, 1, 1, W, W
n = lit%(235, 75, 285, 125)
ct_true "filled circle: about pi*r*r pixels (1200 to 1320)", n >= 1200 And n <= 1320
ct_true "filled circle: the centre is set", Pixel(260, 100) <> 0

If ct_family$ <> "cmm2" Then                            ' (until the CMM2 has the correction too)
  Dim Integer cx(1) = (200, 260), cy(1) = (215, 215), cr(1) = (20, 1)
  Circle cx(), cy(), cr(), 1, 1, W
  ct_true "circles of arrays: the radius given, not one less", Pixel(180, 215) <> 0 And Pixel(220, 215) <> 0 And Pixel(179, 215) = 0
  ct_true "circles of arrays: a radius of 1", Pixel(259, 215) <> 0 And Pixel(261, 215) <> 0 And Pixel(260, 215) = 0
  Box 175, 190, 95, 50, 0, 0, 0
EndIf

' --- RBOX
RBox 10, 150, 60, 40, 10, W
ct_true "rbox: the corner itself is rounded away", Pixel(10, 150) = 0 And Pixel(69, 189) = 0
ct_true "rbox: the middles of the sides", Pixel(40, 150) <> 0 And Pixel(10, 170) <> 0 And Pixel(69, 170) <> 0 And Pixel(40, 189) <> 0
ct_true "rbox outline: the inside is empty", Pixel(40, 170) = 0
RBox 100, 150, 60, 40, 10, W, W
ct_true "filled rbox: the inside is set", Pixel(130, 170) <> 0

' --- TRIANGLE
Triangle 200, 150, 260, 150, 230, 200, W
ct_true "triangle: the three corners", Pixel(200, 150) <> 0 And Pixel(260, 150) <> 0 And Pixel(230, 200) <> 0
ct_true "triangle outline: the inside is empty", Pixel(230, 165) = 0
Triangle 262, 150, 312, 150, 287, 200, W, W
ct_true "filled triangle: the inside is set", Pixel(287, 165) <> 0
ct_true "filled triangle: nothing outside", Pixel(264, 190) = 0 And Pixel(310, 190) = 0

' --- POLYGON
Polygon 4, px(), py(), W
ct_true "polygon: the corners", Pixel(10, 195) <> 0 And Pixel(50, 235) <> 0
ct_true "polygon: closed back to the start", Pixel(10, 215) <> 0
ct_true "polygon outline: the inside is empty", Pixel(30, 215) = 0
Polygon 4, px(), py(), W, W
ct_true "filled polygon: the inside is set", Pixel(30, 215) <> 0

' --- TEXT: something is drawn, inside the character box and nowhere else
CLS 0
Font 1                                                  ' (MM.FONTWIDTH is the font in use's, which OPTION DEFAULT FONT can make another)
Text 100, 100, "A", "LT", 1, 1, W, 0
n = lit%(100, 100, 100 + MM.FontWidth - 1, 100 + MM.FontHeight - 1)
ct_true "text draws inside its character box", n > 5 And n < MM.FontWidth * MM.FontHeight
ct_eq_i "text draws nothing outside its box", lit%(90, 90, 130, 130), n
Text 200, 100, "AB", "LT", 1, 1, W, 0
ct_true "two characters draw more than one", lit%(200, 100, 200 + 2 * MM.FontWidth - 1, 100 + MM.FontHeight - 1) > n
Text 300, 100, "A", "LT", 1, 2, W, 0
ct_eq_i "scale 2 draws four times the pixels", lit%(300, 100, 300 + 2 * MM.FontWidth - 1, 100 + 2 * MM.FontHeight - 1), n * 4

' --- the edges of the screen
CLS 0
Pixel 0, 0, W
Pixel MM.HRes - 1, MM.VRes - 1, W
ct_true "the corner pixels can be set and read", Pixel(0, 0) <> 0 And Pixel(MM.HRes - 1, MM.VRes - 1) <> 0
Line -20, 5, 20, 5, 1, W
ct_eq_i "a line is clipped at the left edge", lit%(0, 3, 30, 7), 21
CLS 0

FRAMEBUFFER Write N
FRAMEBUFFER Close
ct_end
End

' the number of pixels that are not black in the rectangle
Function lit%(x1%, y1%, x2%, y2%)
  Local Integer xx, yy, c
  For yy = y1% To y2%
    For xx = x1% To x2%
      If Pixel(xx, yy) <> 0 Then c = c + 1
    Next xx
  Next yy
  lit% = c
End Function
