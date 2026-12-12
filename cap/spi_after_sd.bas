' REQ: HANGTEST SD PIN:GP2 PIN:GP3 PIN:GP4
' DIALECT: picomite
' COVERS: SPI(
' TIME: 20
' Run on demand (a profile does not give HANGTEST: python mmct.py run pc3 --only spi_after_sd after adding it):
' on 8.00.00RC3 this hangs the board, which then needs its reset.
' After a file has been written on the SD card (B:), SPI( with the port closed must still give "Not open".
' Found on the PC3 (SD card on SDIO) on 10 December 2026: without the write on B: the error is given; with it the
' processor loops for ever reading the SPI's status register.
Option Explicit
ct_begin "spi_after_sd"
Dim Integer n
Open "B:/ct_spi.txt" For Output As #1
Print #1, "x"
Close #1
Kill "B:/ct_spi.txt"
SetPin GP4, GP3, GP2, SPI
SPI Open 1000000, 0, 8
SPI Close
On Error Skip
n = SPI(&HAA)
ct_err "an spi transfer when the port is closed, after a write to the SD card", "Not open"
SetPin GP4, OFF : SetPin GP3, OFF : SetPin GP2, OFF
ct_end
End
