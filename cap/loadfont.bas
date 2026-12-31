' REQ: FILE
' DIALECT: any
' COVERS: LOAD-FONT FONT MM.FONTWIDTH MM.FONTHEIGHT MM.INFO(-FONT-ADDRESS CHAIN SAVE-CONTEXT LOAD-CONTEXT
' AUX: loadfont2.bas
' LOAD FONT (every CMM2 from 8.00.00RC8, and every PicoMite build but the RP2040 MIN): font 8 from a file, in the heap. What empties, saves or puts back the heap
' must not leave font 8 pointing into it: FILES, SAVE and LOAD CONTEXT here, CHAIN in loadfont2.bas.
Option Explicit
ct_begin "loadfont"
Dim Integer i, n, h0, x, y, builtin = MM.Info(FONT ADDRESS 8)
Dim Integer cmm2 = Instr(MM.Device$, "Colour Maximite 2") > 0   ' (no FILES in a program there, and its context is the variables)
Dim String s$, d$ = ct_dir$ + "/"

' --- the files: the CMM2 manual's font as it is printed there, and others made up for this
Open d$ + "lf_tiny.fnt" For Output As #1
For i = 1 To 12
  Read s$
  Print #1, s$
Next
Close #1
mk "lf_big", "' two characters, A and B, 8 by 8|| definefont  8 ' no # sign||02410808 818181ff|  FF818181 ' A|FFFFFFFF|FFFFFFFF 12345678|end definefont|rubbish"
mk "lf_short", "DefineFont #8|02410808|818181FF|End DefineFont"
mk "lf_nine", "DefineFont #9|02410808|818181FF FF818181 FFFFFFFF FFFFFFFF|End DefineFont"
mk "lf_low", "DefineFont #8|02100808|818181FF FF818181 FFFFFFFF FFFFFFFF|End DefineFont"
mk "lf_seven", "DefineFont #8|02410707|818181FF FF818181 FFFFFFFF FFFFFFFF|End DefineFont"
mk "lf_hex", "DefineFont #8|02410808|818181FF FFG18181 FFFFFFFF FFFFFFFF|End DefineFont"
mk "lf_long", "DefineFont #8|02410808|818181FF1 FF818181|End DefineFont"
mk "lf_none", "DefineFont #8|End DefineFont"
mk "lf_zero", "DefineFont #8|00410808|818181FF|End DefineFont"
mk "lf_text", "Print 1|Print 2"
mk "lf_huge", "DefineFont #8|FF20FFF8|818181FF|End DefineFont"
mk "lf_empty", ""

' --- loading
Font 8
ct_eq_i "the built-in font 8 is 4 by 6", wh%(), 4006
Font 1
Load Font d$ + "lf_big.fnt"
ct_eq_i "font 1 is still selected", wh%(), 8012
Font 8
ct_eq_i "a font with comments and odd lines: 8 by 8", wh%(), 8008
ct_true "it is not the built-in one", MM.Info(FONT ADDRESS 8) <> builtin
ct_eq_i "its header", wd%(0), &H02410808
ct_eq_i "its first word", wd%(1), &H818181FF
ct_eq_i "its second word", wd%(2), &HFF818181
ct_eq_i "its last word", wd%(4), &HFFFFFFFF
Font 8, 3
Load Font d$ + "lf_tiny"
ct_eq_i "the CMM2 manual's font, no extension given, over the selected font 8 at scale 3", wh%(), 12018
ct_eq_i "the manual's font: header", wd%(0), &H60200604
ct_eq_i "the manual's font: first word", wd%(1), &H44000000
ct_eq_i "the manual's font: last word", wd%(72), &HE0EEEE00
Load Font d$ + "lf_short"
ct_eq_i "words that are missing are blank", wd%(1) = &H818181FF And wd%(2) = 0 And wd%(3) = 0 And wd%(4) = 0, 1
Font 8

' --- errors: each leaves the font that was there
Load Font d$ + "lf_big"
n = MM.Info(FONT ADDRESS 8)
h0 = MM.Info(HEAP)                                      ' (into a variable: read in a call, it counts the call's strings)
On Error Skip
Load Font d$ + "lf_missing"
ct_err "no such file", ""
On Error Skip
Load Font d$ + "lf_nine"
ct_err "DefineFont #9", "#8"
On Error Skip
Load Font d$ + "lf_low"
ct_err "a first character below 32", "non-printing"
On Error Skip
Load Font d$ + "lf_seven"
ct_err "7 by 7", "divisible"
On Error Skip
Load Font d$ + "lf_hex"
ct_err "a word that is not hex", "hex"
On Error Skip
Load Font d$ + "lf_long"
ct_err "a word of nine digits", "hex"
On Error Skip
Load Font d$ + "lf_none"
ct_err "no header", "Not a font"
On Error Skip
Load Font d$ + "lf_zero"
ct_err "no characters", "Not a font"
On Error Skip
Load Font d$ + "lf_text"
ct_err "a file that is not a font", "Not a font"
On Error Skip
Load Font d$ + "lf_empty"
ct_err "an empty file", "Not a font"
On Error Skip
Load Font
ct_err "no file name", ""
On Error Skip
Load Font d$ + "lf_big", 1
ct_err "one argument too many", ""
ct_eq_i "after the errors the same font is there", MM.Info(FONT ADDRESS 8), n
ct_eq_i "and it is still 8 by 8", wh%(), 8008
i = MM.Info(HEAP)
ct_eq_i "the errors took no memory", i, h0
Open d$ + "lf_big.fnt" For Input As #1
Open d$ + "lf_nine.fnt" For Input As #2
ct_true "and left no file open", 1
Close #1, #2

' --- memory
For i = 1 To 60
  If i Mod 2 Then
    Load Font d$ + "lf_big"
  Else
    Load Font d$ + "lf_short"
  EndIf
Next
i = MM.Info(HEAP)
ct_eq_i "60 loads take the memory of one", i, h0

' --- drawing
If MM.HRes > 0 Then
  On Error Skip
  Option Console Serial
  On Error Clear
  Load Font d$ + "lf_big"
  Text 20, 20, "ABC", LT, 8, 1, RGB(WHITE), RGB(BLACK)
  n = 0
  For y = 0 To 7
    For x = 0 To 7
      If (Pixel(20 + x, 20 + y) <> 0) = (x = 0 Or x = 7 Or y = 0 Or y = 7) Then Inc n
    Next
  Next
  ct_eq_i "TEXT draws the A, an outline", n, 64
  n = 0
  For y = 0 To 7
    For x = 8 To 15
      If Pixel(20 + x, 20 + y) <> 0 Then Inc n
    Next
  Next
  ct_eq_i "and the B, a block", n, 64
  n = 0
  For y = 0 To 7
    For x = 16 To 23
      If Pixel(20 + x, 20 + y) <> 0 Then Inc n
    Next
  Next
  ct_eq_i "and nothing for C, which the font has not got", n, 0
Else
  ct_skip "TEXT with the font", "no display"
EndIf

' --- what empties the heap and puts it back
Load Font d$ + "lf_big"
Font 8
If Not cmm2 Then Files d$ + "lf_t*.fnt"
Font 8                                                  ' (FILES selects the prompt's font, whatever was in use)
ct_eq_i "FILES leaves font 8 as it was", wh%(), 8008
ct_eq_i "and its data", wd%(2), &HFF818181
On Error Skip
Save Context
If MM.Errno Then
  ct_skip "SAVE and LOAD CONTEXT", MM.ErrMsg$
  On Error Clear
Else
  Load Font d$ + "lf_tiny"
  Load Context
  If MM.Info(FONT ADDRESS 8) = builtin Then
    ct_fail "LOAD CONTEXT leaves a loaded font", "the built-in font 8 is back"
  ElseIf cmm2 Then
    ct_eq_i "LOAD CONTEXT: the font loaded since the save stays", wh%(), 4006
    ct_eq_i "and its data, last word", wd%(72), &HE0EEEE00
  Else
    ct_eq_i "LOAD CONTEXT: the font that was there at the save", wh%(), 8008
    ct_eq_i "and its data, last word", wd%(4), &HFFFFFFFF
  EndIf
  Load Font d$ + "lf_big"
  If cmm2 Then                                          ' (its LOAD CONTEXT makes the variables again, in a page more or less)
    For n = 1 To 2                                      ' (twice, as below)
      h0 = MM.Info(HEAP)
    Next n
    Load Font d$ + "lf_big"
  EndIf
  For n = 1 To 2                                        ' (twice: with OPTION COMPILE ON the first after LOAD CONTEXT runs
    i = MM.INFO(HEAP)                                   ' from the text, and has a string of its own meanwhile)
  Next n
  ct_eq_i "and the memory is right after another load", i, h0
EndIf

' the rest is loadfont2.bas
Chain ct_dir$ + "/loadfont2.bas"
ct_fail "CHAIN does not come back", "it did"
ct_end
End

Function wh%()
  wh% = MM.FontWidth * 1000 + MM.FontHeight
End Function

Function wd%(k%)
  wd% = Peek(WORD MM.Info(FONT ADDRESS 8) + 4 * k%)
End Function

' a file f$.fnt of the lines in t$, which | divides
Sub mk(f$, t$)
  Local Integer j
  Open d$ + f$ + ".fnt" For Output As #1
  If t$ <> "" Then
    For j = 1 To Len(t$)
      If Mid$(t$, j, 1) = "|" Then
        Print #1
      Else
        Print #1, Mid$(t$, j, 1);
      EndIf
    Next
    Print #1
  EndIf
  Close #1
End Sub

Data "  DefineFont #8", "    60200604"
Data "    44000000 00A04040 A0AEAE00 82406C6C EACC2048 00004460 84204424 E4A48044"
Data "    00E404A0 00800400 040000E0 00480240 4CE0AAEA 48C24044 C062C2E0 E820E2AA"
Data "    EA68E0E2 8048E2E0 EAE0EAEA 0404C0E2 80040400 0E208424 2484000E 4040E280"
Data "    4A60E84A CACAA0EA 608868C0 E8C0AACA E8E8E0E8 60EA6880 E4A0EAAA 2A22E044"
Data "    A0CAAA40 AEE08888 EEAEA0EA 40AA4AA0 4A80C8CA ECCA60AE C04268A0 AA4044E4"
Data "    A4AA60AA A0EEAA40 AAA04AAA 48E24044 E088E8E0 E2004208 004AE022 F0000000"
Data "    0C000084 AA8CE06A 608806C0 0660AA26 E42460AC 24AE0640 40A0CA88 22204044"
Data "    A0CC8AA4 0EE044C4 AA0CA0EE 40AA04A0 06C8AA0C 880662AA C0C60680 0A60444E"
Data "    AE0A60AA E0AE0A40 0AA0440A 6C0E24A6 608464E0 C4400444 006CC024 E0EEEE00"
Data "  End DefineFont"
