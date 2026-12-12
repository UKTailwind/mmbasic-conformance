' REQ: DISPLAY FRAMEBUFFER CMD:SPRITE
' DIALECT: any
' COVERS: SPRITE SPRITE( SPRITE-LOADARRAY SPRITE-SHOW SPRITE-HIDE SPRITE-HIDE-ALL SPRITE-RESTORE SPRITE-WRITE
' COVERS: SPRITE-READ SPRITE-COPY SPRITE-SWAP SPRITE-NEXT SPRITE-MOVE SPRITE-STATIC SPRITE-STATIC-CLEAR
' COVERS: SPRITE-CLOSE SPRITE-CLOSE-ALL SPRITE-SHOW-SAFE
' The sprites the PicoMite and the Colour Maximite 2 have in common, drawn in framebuffer F (not on the screen) and
' read back with PIXEL(). Only white and black are used, and a pixel is only ever asked "set or not", so the result
' does not depend on the colour depth. Black is a sprite's transparent colour on both. Layers 1 and 2 only (a
' PicoMite has 0 to 4, a CMM2 0 to 10). Everything is within 320 by 240.
Option Explicit
On Error Skip
Option Console Serial
On Error Clear
ct_begin "sprites"
Const W = RGB(255, 255, 255)
Const SW = 8, SH = 6                       ' the test sprite: its top row and its left column are set (13 pixels)
Dim Integer i, n, x, y, r, c
Dim Integer shape(SW * SH - 1), block(SW * SH - 1)
Dim Float d

' the shape, row after row: a solid top row and a solid left column, the rest black (transparent)
For r = 0 To SH - 1
  For c = 0 To SW - 1
    If r = 0 Or c = 0 Then shape(r * SW + c) = W
    block(r * SW + c) = W
  Next c
Next r

On Error Skip
Sprite Close All
On Error Clear
FRAMEBUFFER Create
FRAMEBUFFER Write F
CLS 0

' --- loading, and a sprite that is not shown
Sprite LoadArray #1, SW, SH, shape()
ct_eq_i "sprite(w) of a loaded sprite", Sprite(W, 1), SW
ct_eq_i "sprite(h) of a loaded sprite", Sprite(H, #1), SH
ct_eq_i "sprite(w) of a sprite not loaded is -1", Sprite(W, 20), -1
ct_eq_i "sprite(x) of a sprite not shown is 10000", Sprite(X, 1), 10000
ct_eq_i "sprite(y) of a sprite not shown is 10000", Sprite(Y, 1), 10000
ct_eq_i "sprite(l) of a sprite not shown is -1", Sprite(L, 1), -1
ct_eq_i "sprite(n): none shown", Sprite(N), 0
ct_eq_i "loading draws nothing", lit%(0, 0, 100, 100), 0

' --- SHOW over a background, and HIDE
x = 40 : y = 40
Pixel x + 4, y + 3, W                       ' under a transparent pixel of the sprite
Pixel x, y + 3, W                           ' under a solid one
Sprite Show #1, x, y, 1
ct_eq_i "sprite(x) of a sprite shown", Sprite(X, 1), x
ct_eq_i "sprite(y) of a sprite shown", Sprite(Y, 1), y
ct_eq_i "sprite(l): its layer", Sprite(L, 1), 1
ct_eq_i "sprite(n): one shown", Sprite(N), 1
ct_eq_i "sprite(n, layer): one on layer 1", Sprite(N, 1), 1
ct_eq_i "show draws the solid pixels and leaves the background under the rest", lit%(x, y, x + SW - 1, y + SH - 1), 14
ct_true "the background shows through a transparent pixel", Pixel(x + 4, y + 3) <> 0
ct_eq_i "nothing is drawn outside the sprite", lit%(x - 3, y - 3, x + SW + 2, y + SH + 2) - lit%(x, y, x + SW - 1, y + SH - 1), 0
ct_eq_i "sprite(b): the background meets its shape", Sprite(B, 1), 2
Sprite Hide #1
ct_eq_i "hide puts the background back", lit%(x - 3, y - 3, x + SW + 2, y + SH + 2), 2
ct_true "including the pixel the sprite covered", Pixel(x, y + 3) <> 0
ct_eq_i "sprite(x) after hide is 10000", Sprite(X, 1), 10000
ct_eq_i "sprite(n) after hide", Sprite(N), 0
Pixel x, y + 3, 0
Sprite Show #1, x, y, 1
ct_eq_i "sprite(b): background inside its rectangle, not its shape", Sprite(B, 1), 1
Sprite Hide #1
Pixel x + 4, y + 3, 0
Sprite Show #1, x, y, 1
ct_eq_i "sprite(b): nothing under it", Sprite(B, 1), 0

' --- SHOW again moves it
Sprite Show #1, x + 30, y, 1
ct_eq_i "showing it somewhere else clears where it was", lit%(x, y, x + SW - 1, y + SH - 1), 0
ct_eq_i "and draws it there", lit%(x + 30, y, x + 30 + SW - 1, y + SH - 1), 13
ct_eq_i "sprite(x) follows", Sprite(X, 1), x + 30
Sprite Hide #1

' --- orientation
Sprite Show #1, x, y, 1, 1
ct_true "orientation 1 mirrors left to right", Pixel(x + SW - 1, y + 3) <> 0 And Pixel(x, y + 3) = 0
Sprite Hide #1
Sprite Show #1, x, y, 1, 2
ct_true "orientation 2 mirrors top to bottom", Pixel(x + 4, y + SH - 1) <> 0 And Pixel(x + 4, y) = 0
Sprite Hide #1
Sprite Show #1, x, y, 1, 3
ct_true "orientation 3 turns it round", Pixel(x + SW - 1, y + 2) <> 0 And Pixel(x + 3, y + SH - 1) <> 0 And Pixel(x, y) = 0
Sprite Hide #1
ct_eq_i "every orientation hidden again leaves nothing", lit%(x - 3, y - 3, x + SW + 2, y + SH + 2), 0

' --- NEXT and MOVE
Sprite Show #1, x, y, 1
Sprite Next #1, x + 60, y + 50
ct_eq_i "next alone does not move it", Sprite(X, 1), x
Sprite Move
ct_eq_i "move moves it: x", Sprite(X, 1), x + 60
ct_eq_i "move moves it: y", Sprite(Y, 1), y + 50
ct_eq_i "and clears where it was", lit%(x, y, x + SW - 1, y + SH - 1), 0
ct_eq_i "and draws it there", lit%(x + 60, y + 50, x + 60 + SW - 1, y + 50 + SH - 1), 13
Sprite Hide #1

' --- HIDE ALL and RESTORE
Sprite Show #1, x, y, 1
Sprite Hide All
ct_eq_i "hide all takes it off", lit%(x, y, x + SW - 1, y + SH - 1), 0
On Error Skip
Sprite Show #1, x + 10, y, 1
ct_err "show while the sprites are hidden", "hidden"
Sprite Restore
ct_eq_i "restore puts it back", lit%(x, y, x + SW - 1, y + SH - 1), 13
ct_eq_i "where it was", Sprite(X, 1), x
Sprite Hide #1

' --- WRITE: drawn, not shown
Pixel x + 4, y + 3, W
Sprite Write #1, x, y, 4
ct_eq_i "write 4: drawn, and the background stays under a transparent pixel", lit%(x, y, x + SW - 1, y + SH - 1), 14
ct_eq_i "a written sprite is not shown", Sprite(N), 0
CLS 0
Pixel x + 4, y + 3, W
Sprite Write #1, x, y, 0
ct_eq_i "write 0: every pixel copied, the transparent ones too", lit%(x, y, x + SW - 1, y + SH - 1), 13
CLS 0

' --- READ from the screen
Box 150, 150, 10, 10, 1, W
Sprite Read #7, 150, 150, 10, 10
ct_eq_i "read: the sprite's width", Sprite(W, 7), 10
ct_eq_i "read: its height", Sprite(H, 7), 10
CLS 0
Sprite Write #7, 200, 150, 0
ct_eq_i "read then written elsewhere: the same 36 pixels", lit%(200, 150, 209, 159), 36
CLS 0

' --- COPY
Sprite Copy #1, #3, 3
ct_eq_i "copy: the copies have its size", Sprite(W, 3) * 100 + Sprite(H, 5), SW * 100 + SH
Sprite Show #4, x, y, 1
ct_eq_i "a copy can be shown", lit%(x, y, x + SW - 1, y + SH - 1), 13
Sprite Hide #4
On Error Skip
Sprite Close #1
ct_err "a sprite with copies cannot be closed", ""
On Error Skip
Sprite Copy #1, #3, 1
ct_err "a copy cannot be made into a number in use", ""

' --- collisions: sprites 1 and 3 on layer 1, 4 on layer 2
Sprite Show #1, x, y, 1
Sprite Show #3, x + 4, y + 2, 1
ct_true "a sprite shown over another on its layer has a collision", Sprite(C, 3) >= 1
ct_eq_i "with that sprite", Sprite(C, 3, 1), 1
ct_eq_i "sprite(s): the sprite that moved into it", Sprite(S), 3
ct_eq_i "sprite(t): bit 0 is sprite 1", Sprite(T, 3) And 1, 1
d = Sprite(D, 1, 3)
ct_true "sprite(d): the distance between their centres (4.47)", Abs(d - Sqr(20)) < 0.01
Sprite Show #4, x + 2, y + 1, 2
ct_eq_i "a sprite on another layer does not collide", Sprite(C, 4), -1
Sprite Hide #4
Sprite Hide #3
Sprite Hide #1
ct_eq_i "hidden in turn: the background is clear again", lit%(x - 3, y - 3, x + SW + 8, y + SH + 8), 0

' --- the vector between two sprites: clockwise from straight up
Sprite Show #1, x, y, 1
Sprite Show #3, x + 30, y, 2
d = Sprite(V, 1, 3)
ct_true "sprite(v): one to the right is pi/2", Abs(d - Pi / 2) < 0.01
Sprite Hide #3
Sprite Show #3, x, y + 30, 2
d = Sprite(V, 1, 3)
ct_true "sprite(v): one below is pi", Abs(d - Pi) < 0.01
Sprite Hide #3
Sprite Hide #1

' --- the edge of the screen
Sprite Show #5, -3, 100, 1
ct_eq_i "sprite(e): over the left edge", Sprite(E, 5) And 1, 1
ct_eq_i "and its pixels inside the screen are drawn", lit%(0, 100, 4, 100 + SH - 1), 5
Sprite Hide #5
Sprite Show #5, 100, 100, 1
ct_eq_i "sprite(e): clear of every edge", Sprite(E, 5), 0
Sprite Hide #5

' --- a static object
Sprite Static 1, 200, 100, 10, 10
ct_eq_i "sprite(st, n, x)", Sprite(ST, 1, X), 200
ct_eq_i "sprite(st, n, h)", Sprite(ST, 1, H), 10
Sprite Show #1, 205, 105, 1
n = 0
For i = 1 To Sprite(C, 1)
  If Sprite(C, 1, i) = &H81 Then n = 1
Next i
ct_eq_i "a sprite over static object 1 has &H81 among its collisions", n, 1
ct_eq_i "a static object is never drawn: only the sprite's 13 pixels", lit%(195, 95, 220, 120), 13
Sprite Hide #1
Sprite Static Clear
Sprite Show #1, 205, 105, 1
ct_eq_i "after static clear it is gone", Sprite(C, 1), -1
Sprite Hide #1

' --- SWAP: the same size, one shown and one not
Sprite LoadArray #2, SW, SH, block()
Sprite Show #1, x, y, 1
Sprite Swap #1, #2
ct_eq_i "swap: the other sprite is where the first was", Sprite(X, 2), x
ct_eq_i "and the first is no longer shown", Sprite(X, 1), 10000
ct_eq_i "and it is the one drawn", lit%(x, y, x + SW - 1, y + SH - 1), SW * SH
Sprite Hide #2

' --- SHOW SAFE, shown for the first time, is SHOW
Sprite Show Safe #1, x, y, 1
ct_eq_i "show safe of a sprite not shown draws it", lit%(x, y, x + SW - 1, y + SH - 1), 13
Sprite Hide Safe #1
ct_eq_i "hide safe takes it off", lit%(x, y, x + SW - 1, y + SH - 1), 0

' --- errors
On Error Skip
Sprite Show #20, x, y, 1
ct_err "show of a sprite not loaded", ""
On Error Skip
Sprite Show #0, x, y, 1
ct_err "sprite number 0", ""
On Error Skip
Sprite LoadArray #1, SW, SH, shape()
ct_err "loadarray into a number in use", ""
On Error Skip
Sprite LoadArray #9, 20, 20, shape()
ct_err "loadarray from an array too small", ""

' --- CLOSE
Sprite Close #4
ct_eq_i "close of a copy", Sprite(W, 4), -1
Sprite Close All
ct_eq_i "close all: nothing loaded", Sprite(W, 1) + Sprite(W, 2) + Sprite(W, 7), -3
ct_eq_i "close all: nothing shown", Sprite(N), 0
ct_eq_i "and nothing left on the screen", lit%(0, 0, 250, 170), 0

CLS 0
FRAMEBUFFER Write N
FRAMEBUFFER Close
ct_end
End

' the number of pixels that are not black in the rectangle
Function lit%(x1%, y1%, x2%, y2%)
  Local Integer xx, yy, k
  For yy = y1% To y2%
    For xx = x1% To x2%
      If Pixel(xx, yy) <> 0 Then k = k + 1
    Next xx
  Next yy
  lit% = k
End Function
