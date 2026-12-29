' REQ: FILE
' DIALECT: cmm2
' TIME: 60
' COVERS: LOAD-FONT FONT FONT-CLOSE TEXT PRINT MM.INFO(TEXT-WIDTH MM.INFO(TEXT-FIT
' TrueType fonts (CMM2 8.00.00RC8, docs/TrueType_Fonts_Study.md): the module and the fonts are in A:/ttf on the card, and with
' no such folder all of this is skipped. What the letters look like is not looked at here: apps/ttf's own checks do that.
Option Explicit
ct_begin "ttf"
Dim Integer i, n, w, h0, x, y
Dim String s$, a$
If Not MM.Info(EXISTS FILE "A:/ttf/ttf.mod") Or Not MM.Info(EXISTS FILE "A:/ttf/DejaVuSans.ttf") Or Not MM.Info(EXISTS FILE "A:/ttf/DejaVuSansMono.ttf") Then
  ct_skip "TrueType fonts", "no A:/ttf with ttf.mod, DejaVuSans.ttf and DejaVuSansMono.ttf on this card"
  ct_end
  End
EndIf
CLS

' --- the measures, of the built-in fonts too
ct_eq_i "width in font 1", MM.Info(TEXT WIDTH "Hello", 1), 40
ct_eq_i "width in font 3 at scale 2", MM.Info(TEXT WIDTH "Hello", 3, 2), 160
ct_eq_i "fit ends with a word and its space", MM.Info(TEXT FIT "one two three", 72, 1), 8
ct_eq_i "the space may be past the edge", MM.Info(TEXT FIT "one two three", 56, 1), 8
ct_eq_i "a word that is too long is cut", MM.Info(TEXT FIT "abcdefghij", 32, 1), 4
ct_eq_i "all of it", MM.Info(TEXT FIT "one two", 500, 1), 7
ct_eq_i "nothing in no room", MM.Info(TEXT FIT "abc", 0, 1), 0

' --- loading
h0 = MM.Info(HEAP)
Load Font "DejaVuSans.ttf"
w = MM.Info(TEXT WIDTH "Maximite", 8, 40)
ct_true "font 8, looked for in A:/ttf", w > 100 And w < 250
ct_eq_i "20 pixels if no size is given: 2 is 40", MM.Info(TEXT WIDTH "Maximite", 8, 2), w
Load Font "DejaVuSansMono", #9, 24
ct_eq_i "its letters are of one width", MM.Info(TEXT WIDTH "iiii", 9), MM.Info(TEXT WIDTH "WWWW", 9)
ct_true "the other's are not", MM.Info(TEXT WIDTH "iiii", 8) < MM.Info(TEXT WIDTH "WWWW", 8)
n = MM.Info(HEAP)
Load Font "A:/ttf/dejavusans.ttf", 10, 40, 0
ct_true "one file under two numbers is in the memory once", n - MM.Info(HEAP) < 100000
s$ = Chr$(&HC3) + Chr$(&HA9) + Chr$(&HE2) + Chr$(&H82) + Chr$(&HAC)
ct_eq_i "UTF-8", MM.Info(TEXT WIDTH s$, 9), MM.Info(TEXT WIDTH "00", 9)
ct_eq_i "Windows-1252 if it is not UTF-8", MM.Info(TEXT WIDTH Chr$(233) + Chr$(128), 9), MM.Info(TEXT WIDTH "00", 9)

' --- TEXT
' (all is read before anything is reported: the reports go to the screen too)
CLS
Text 100, 100, "Maximite", "LT", 8, 40, RGB(white), RGB(blue)
x = MM.Info(HPOS)
i = Pixel(100, 100) = Pixel(100 + w - 1, 139) And (Pixel(100, 100) And &HFFFFFF) <> 0
n = (Pixel(99, 100) And &HFFFFFF) = 0 And (Pixel(100, 99) And &HFFFFFF) = 0 And (Pixel(100 + w, 120) And &HFFFFFF) = 0 And (Pixel(110, 140) And &HFFFFFF) = 0
ct_eq_i "TEXT ends where its width says", x, 100 + w
ct_true "its box is filled", i
ct_true "and nothing past it", n
CLS
Text 0, 0, "Same", "LT", 8, 32
Text 0, 50, "Same", "LT", "DejaVuSans", 32
i = same(0, 0, 0, 50, 90, 32)
ct_true "a font by its name", i

' --- FONT and PRINT
Font 9
ct_eq_i "FONT: the lines' height", MM.Info(FONTHEIGHT), 24
ct_eq_i "FONT: the width of 0", MM.Info(FONTWIDTH) * 2, MM.Info(TEXT WIDTH "00", 9)
Font 8, 40
x = 0
CLS
For i = 1 To 8
  Print Mid$("Maximite", i, 1);
Next
x = MM.Info(HPOS)
Text 0, 100, "Maximite", "LT", 8, 40
i = same(0, 0, 0, 100, w, 40)
Font 1
Print
ct_eq_i "PRINT a letter at a time ends in the same place", x, w
ct_true "and has drawn the same", i
CLS
Font 8, 40
Print "a", "b";
x = MM.Info(HPOS)
Print
y = MM.Info(VPOS)
Print "Wide", "b";
i = MM.Info(HPOS)
Print
Font 1
ct_eq_i "a comma goes to one place", i, x
ct_eq_i "and a line is as high as the font", y, 40
CLS
Font 8
Print String$(200, "m");
y = MM.Info(VPOS)
Print
Font 1
ct_eq_i "a long line goes on to the next", y, 20 * (200 \ (MM.HRes \ MM.Info(TEXT WIDTH "m", 8)))

' --- errors, and what they leave
On Error Skip
Load Font "nothere.ttf", 8
ct_err "no such file", "Cannot find"
On Error Skip
Load Font "DejaVuSans.ttf", 6
ct_err "font 6 stays", "Cannot redefine fonts 1, 6 or 7"
On Error Skip
Load Font "A:/ttf/ttf.mod", 8
ct_err "not a font", "is not a TrueType font"
On Error Skip
Load Font "DejaVuSans.ttf", 8, 5
ct_err "too small", "5 is invalid"
On Error Skip
Text 0, 0, "a", , "nothere"
ct_err "no such name", "Cannot find the font nothere"
On Error Skip
Font Close 1
ct_err "a built in font is not closed", "not a TrueType font"
ct_eq_i "font 8 is as it was", MM.Info(TEXT WIDTH "Maximite", 8, 40), w

' --- closing
Load Font "DejaVuSansMono", 2, 30
Font 9
Font Close 9
ct_eq_i "the current font closed: the default one", MM.Info(FONT), 1
Font Close "DejaVuSans"
ct_eq_i "the other number with its file is there", MM.Info(TEXT WIDTH "Maximite", 10), w
Font Close All
ct_eq_i "font 2 is the built-in one again", MM.Info(TEXT WIDTH "Hello", 2), 60
i = MM.Info(HEAP)
ct_true "the memory is given back", Abs(h0 - i) < 5000
CLS
ct_end
End

Function same(x1 As integer, y1 As integer, x2 As integer, y2 As integer, sw As integer, sh As integer) As integer
  Local integer i, j, n
  same = 1
  For j = 0 To sh - 1
    For i = 0 To sw - 1
      If Pixel(x1 + i, y1 + j) <> Pixel(x2 + i, y2 + j) Then
        same = 0
      EndIf
      If Pixel(x1 + i, y1 + j) And &HFFFFFF Then
        n = n + 1
      EndIf
    Next
  Next
  If n < 20 Then
    same = 0
  EndIf
End Function
