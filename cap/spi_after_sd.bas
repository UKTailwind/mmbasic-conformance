' REQ: SD PIN:GP2 PIN:GP3 PIN:GP4
' DIALECT: picomite
' COVERS: SPI( SPI2(
' TIME: 20
' SPI( and SPI2( with the port not open must give "Not open", also after a file has been written on the SD card (B:).
' Up to a build of 24 December 2026 (0489802, for 8.00.00RC8) the functions looked up "no pin", 99, past the end of a
' table, and with enough set in what is there the processor looped for ever reading the SPI's status register: found on
' the PC3 (SD card on SDIO) on 10 December 2026, where the write on B: brought it out. Older firmware may hang here
' and then needs its reset: python mmct.py run STATION --skip spi_after_sd.
Option Explicit
ct_begin "spi_after_sd"
Dim Integer n
Open "B:/ct_spi.txt" For Output As #1
Print #1, "x"
Close #1
Kill "B:/ct_spi.txt"
On Error Skip
n = SPI(&HAA)
ct_notopen "an spi transfer when the port has no pins"
On Error Skip
n = SPI2(&HAA)
ct_notopen "an spi2 transfer when the port has no pins"
On Error Skip
SetPin GP4, GP3, GP2, SPI
If Instr(MM.ErrMsg$, "in use for SYSTEM SPI") Then
  On Error Clear
  ct_skip "an spi transfer when the port has been closed", "the port is the board's SYSTEM SPI"
Else
  On Error Clear
  SPI Open 1000000, 0, 8
  SPI Close
  On Error Skip
  n = SPI(&HAA)
  ct_err "an spi transfer when the port has been closed", "Not open"
  SetPin GP4, OFF : SetPin GP3, OFF : SetPin GP2, OFF
EndIf
ct_end
End

' (a port that is the board's SYSTEM SPI, its SD card's or its panel's, is open: the function answers there)
Sub ct_notopen(l$)
  If MM.Errno = 0 Then
    ct_skip l$, "the port is the board's SYSTEM SPI"
  Else
    ct_err l$, "Not open"
  EndIf
End Sub
