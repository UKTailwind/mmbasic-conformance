' AUXILIARY: the second half of loadfont.bas, reached by CHAIN with LOAD FONT's 8 by 8 font selected. This program has a
' font 8 of its own, 12 by 8.
Font 8
ct_eq_i "CHAIN: the font 8 of the chained program, not the loaded one", wh%(), 12008
i = MM.Info(HEAP)
ct_true "CHAIN: the loaded font's memory was given back", i > h0
Load Font d$ + "lf_big"
ct_eq_i "LOAD FONT replaces the program's own font 8", wh%(), 8008
If Not cmm2 Then Files d$ + "lf_t*.fnt"
Font 8
ct_eq_i "and still after FILES", wh%(), 8008
Font 1
ct_end
Font 8
End

Function wh%()
  wh% = MM.FontWidth * 1000 + MM.FontHeight
End Function

DefineFont #8
  0141080C
  FFFFFFFF FFFFFFFF FFFFFFFF
End DefineFont
