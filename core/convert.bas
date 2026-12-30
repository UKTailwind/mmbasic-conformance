' REQ: none
' DIALECT: any
' COVERS: STR2BIN(-INT8 STR2BIN(-UINT8 STR2BIN(-INT16 STR2BIN(-UINT16 STR2BIN(-INT32 STR2BIN(-UINT32 STR2BIN(-INT64 STR2BIN(-SINGLE STR2BIN(-DOUBLE STR2BIN(-BIG
' COVERS: VAL( STR$( HEX$( OCT$( BIN$( BASE$( FORMAT$( CHR$( ASC( BIN2STR$( STR2BIN(
Option Explicit
ct_begin "convert"
Dim Integer i
Dim Float x
Dim String s$

' --- VAL
ct_eq_i "val integer", Val("123"), 123
ct_eq_f "val float", Val("12.5"), 12.5, 1e-12
ct_eq_f "val exponent", Val("-3.5e2"), -350, 1e-9
ct_eq_i "val hex", Val("&HFF"), 255
ct_eq_i "val binary", Val("&B101"), 5
ct_eq_i "val octal", Val("&O17"), 15
ct_eq_i "val of text is zero", Val("abc"), 0
ct_eq_i "val leading spaces", Val("  42"), 42
ct_eq_i "val negative", Val("-9"), -9

' --- STR$
ct_eq_s "str integer", Str$(42), "42"
ct_eq_s "str negative", Str$(-7), "-7"
ct_eq_s "str float", Str$(3.5), "3.5"
ct_eq_s "str quarter", Str$(1 / 4), "0.25"
ct_eq_s "str large integer", Str$(123456789012345678), "123456789012345678"
ct_eq_s "str pad", Str$(5, 3), "  5"
ct_eq_s "str decimals", Str$(3.14159, 0, 2), "3.14"
ct_eq_s "str pad and decimals", Str$(123.456, 6, 2), "   123.46"
ct_eq_s "str pad character", Str$(5, 3, 0, "0"), "005"
ct_eq_s "str of val round trip", Str$(Val("0.125")), "0.125"

' --- HEX$ OCT$ BIN$ BASE$
ct_eq_s "hex", Hex$(255), "FF"
ct_eq_s "hex padded", Hex$(255, 4), "00FF"
ct_eq_s "hex of -1", Hex$(-1), "FFFFFFFFFFFFFFFF"
ct_eq_s "oct", Oct$(8), "10"
ct_eq_s "oct padded", Oct$(8, 4), "0010"
ct_eq_s "bin", Bin$(5), "101"
ct_eq_s "bin padded", Bin$(5, 8), "00000101"
ct_eq_s "base 12", Base$(12, 100), "84"
ct_eq_s "base 36", Base$(36, 35), "Z"
ct_eq_s "base 2 padded", Base$(2, 5, 8), "00000101"
ct_eq_i "hex round trip", Val("&H" + Hex$(48879)), 48879

' --- CHR$ ASC
ct_eq_s "chr", Chr$(65), "A"
ct_eq_i "asc", Asc("A"), 65
ct_eq_i "asc first character", Asc("hello"), 104
ct_eq_i "chr 255 round trip", Asc(Chr$(255)), 255
ct_eq_i "chr 0 has length 1", Len(Chr$(0)), 1

' --- FORMAT$
ct_eq_s "format fixed", Format$(3.14159, "%.2f"), "3.14"
ct_eq_s "format width", Format$(42, "%5.0f"), "   42"
ct_eq_s "format left", Format$(42, "%-5.0f|"), "42   |"
ct_eq_s "format zero pad", Format$(42, "%05.0f"), "00042"
ct_eq_s "format plus", Format$(5, "%+.1f"), "+5.0"
ct_eq_s "format text around", Format$(0.5, "x%.1fy"), "x0.5y"
ct_eq_s "format exponent", Format$(1234.5, "%.3e"), "1.234e+03"
ct_eq_s "format default", Format$(2.5), "2.5"
' (a string function or a join inside the number: the CMM2 wrote its answer over that string and gave it back, until 30 Dec 2026)
ct_eq_s "format of a length of a string function", Format$(Len(Str$(12345)), "%g"), "5"
ct_eq_s "format of the value of a join", Format$(Val("4" + "2"), "%.1f"), "42.0"
ct_eq_s "format in a join, a string function in it", "<" + Format$(Asc(Chr$(65)), "%g") + ">", "<65>"

' --- BIN2STR$ STR2BIN
s$ = Bin2str$(UINT16, 258)
ct_eq_i "bin2str uint16 length", Len(s$), 2
ct_eq_i "bin2str little endian low byte first", Asc(s$), 2
s$ = Bin2str$(UINT16, 258, BIG)
ct_eq_i "bin2str big endian high byte first", Asc(s$), 1
ct_eq_i "str2bin uint16", Str2bin(UINT16, Chr$(2) + Chr$(1)), 258
ct_eq_i "str2bin uint16 big", Str2bin(UINT16, Chr$(2) + Chr$(1), BIG), 513
ct_eq_i "int8 round trip", Str2bin(INT8, Bin2str$(INT8, -1)), -1
ct_eq_i "uint8", Str2bin(UINT8, Chr$(255)), 255
ct_eq_i "int16 round trip", Str2bin(INT16, Bin2str$(INT16, -12345)), -12345
ct_eq_i "int32 round trip", Str2bin(INT32, Bin2str$(INT32, -123456789)), -123456789
ct_eq_i "uint32 round trip", Str2bin(UINT32, Bin2str$(UINT32, 4000000000)), 4000000000
ct_eq_i "int64 round trip", Str2bin(INT64, Bin2str$(INT64, -1234567890123456789)), -1234567890123456789
ct_eq_i "int64 length", Len(Bin2str$(INT64, 1)), 8
ct_eq_f "double round trip", Str2bin(DOUBLE, Bin2str$(DOUBLE, 3.25)), 3.25, 1e-15
ct_eq_f "single round trip", Str2bin(SINGLE, Bin2str$(SINGLE, 0.5)), 0.5, 1e-7
ct_eq_i "single length", Len(Bin2str$(SINGLE, 0.5)), 4
On Error Skip
s$ = Bin2str$(INT8, 400)
ct_err "bin2str value too big for the type", ""

ct_end
End
