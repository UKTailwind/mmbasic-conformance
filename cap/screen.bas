' REQ: DISPLAY
' DIALECT: any
' COVERS: RGB( COLOUR COLOR FONT CLS MM.HRES MM.VRES MM.FONTWIDTH MM.FONTHEIGHT MM.INFO(-FCOLOUR MM.INFO(-BCOLOUR
' COVERS: MM.INFO(-FONTWIDTH MM.INFO(-FONTHEIGHT
' The font and the colours are put back at the end. A CMM2's colours carry four more bits above the 24 (how
' opaque), so only the 24 are compared; its font 7 is 10 high.
Option Explicit
On Error Skip
Option Console Serial
On Error Clear
ct_begin "screen"
Dim Integer fw, fh, f0, fc, bc, m = &HFFFFFF

' --- RGB
ct_eq_i "rgb of three numbers", RGB(255, 128, 1) And m, &HFF8001
ct_eq_i "rgb(red)", RGB(RED) And m, &HFF0000
ct_eq_i "rgb(green)", RGB(GREEN) And m, &H00FF00
ct_eq_i "rgb(blue)", RGB(BLUE) And m, &H0000FF
ct_eq_i "rgb(white)", RGB(WHITE) And m, &HFFFFFF
ct_eq_i "rgb(black)", RGB(BLACK), 0
ct_eq_i "rgb(yellow)", RGB(YELLOW) And m, &HFFFF00
ct_eq_i "rgb(cyan)", RGB(CYAN) And m, &H00FFFF
ct_eq_i "rgb(magenta)", RGB(MAGENTA) And m, &HFF00FF

' --- the font
fw = MM.FontWidth : fh = MM.FontHeight : f0 = MM.Info(FONT)   ' (the board's own: OPTION DEFAULT MODE can give another than 1)
ct_eq_i "MM.INFO(FONTWIDTH) is MM.FONTWIDTH", MM.Info(FONTWIDTH), MM.FontWidth
ct_eq_i "MM.INFO(FONTHEIGHT) is MM.FONTHEIGHT", MM.Info(FONTHEIGHT), MM.FontHeight
Font 1
ct_eq_i "font 1 is 8 wide", MM.FontWidth, 8
ct_eq_i "font 1 is 12 high", MM.FontHeight, 12
Font 1, 2
ct_eq_i "font 1 at scale 2 is 16 wide", MM.FontWidth, 16
ct_eq_i "font 1 at scale 2 is 24 high", MM.FontHeight, 24
Font 7
ct_eq_i "font 7 is 6 wide", MM.FontWidth, 6
ct_eq_i "font 7 is 8 high (10 on a CMM2)", MM.FontHeight, Choice(ct_family$ = "cmm2", 10, 8)
Font 1

' --- the colours
fc = MM.Info(FCOLOUR) : bc = MM.Info(BCOLOUR)
Colour RGB(GREEN), RGB(BLUE)
ct_eq_i "colour sets the foreground", MM.Info(FCOLOUR), RGB(GREEN)
ct_eq_i "colour sets the background", MM.Info(BCOLOUR), RGB(BLUE)
Color RGB(WHITE), RGB(BLACK)
ct_eq_i "color is the same command", MM.Info(FCOLOUR), RGB(WHITE)

Font f0
Colour fc, bc
CLS
ct_eq_i "the font is put back", MM.FontWidth * 1000 + MM.FontHeight, fw * 1000 + fh
ct_end
End
