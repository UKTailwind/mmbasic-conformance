' REQ: DISPLAY FRAMEBUFFER
' DIALECT: any
' COVERS: BLIT BLIT-READ BLIT-WRITE BLIT-CLOSE
' In framebuffer F, white on black, read back with PIXEL().
Option Explicit
On Error Skip
Option Console Serial
On Error Clear
ct_begin "blit"
Const W = RGB(255, 255, 255)
Dim Integer n

FRAMEBUFFER Create
FRAMEBUFFER Write F
CLS 0
' an L shape, so that a mirror image can be told from the original
Line 10, 10, 10, 29, 1, W
Line 10, 29, 24, 29, 1, W
n = lit%(10, 10, 29, 29)
ct_eq_i "the shape: 20 + 14 pixels", n, 34

Blit Read #1, 10, 10, 20, 20
Blit Write #1, 100, 10
ct_eq_i "blit write: the same number of pixels", lit%(100, 10, 119, 29), n
ct_true "blit write: the same shape", Pixel(100, 10) <> 0 And Pixel(100, 29) <> 0 And Pixel(114, 29) <> 0 And Pixel(119, 10) = 0
ct_eq_i "blit read leaves the source", lit%(10, 10, 29, 29), n
Blit Write #1, 200, 10, 1
ct_true "blit write mirrored left to right", Pixel(219, 10) <> 0 And Pixel(219, 29) <> 0 And Pixel(205, 29) <> 0 And Pixel(200, 10) = 0
Blit Write #1, 300, 10, 2
ct_true "blit write mirrored top to bottom", Pixel(300, 29) <> 0 And Pixel(300, 10) <> 0 And Pixel(314, 10) <> 0 And Pixel(314, 29) = 0
Blit Close #1
On Error Skip
Blit Write #1, 400, 10
ct_err "blit write of a closed buffer", ""

Blit 10, 10, 10, 100, 20, 20
ct_eq_i "blit copies a rectangle", lit%(10, 100, 29, 119), n
ct_true "blit: the copy has the shape", Pixel(10, 100) <> 0 And Pixel(24, 119) <> 0

CLS 0
FRAMEBUFFER Write N
FRAMEBUFFER Close
ct_end
End

Function lit%(x1%, y1%, x2%, y2%)
  Local Integer xx, yy, c
  For yy = y1% To y2%
    For xx = x1% To x2%
      If Pixel(xx, yy) <> 0 Then c = c + 1
    Next xx
  Next yy
  lit% = c
End Function
