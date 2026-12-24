' REQ: PIN:GP0 PIN:GP1
' REQ picomite: PIN:GP2 PIN:GP3 PIN:GP4 PIN:GP6 PIN:GP7
' REQ cmm2: PIN:GP14 PIN:GP15 PIN:GP18 PIN:GP19 PIN:GP20
' DIALECT: any
' COVERS: OPEN CLOSE I2C2 I2C2-OPEN I2C2-CHECK I2C2-WRITE I2C2-CLOSE MM.I2C SPI SPI-OPEN SPI-CLOSE SPI( LOC( LOF(
' With nothing connected: the ports open and close, nothing answers, and the errors are errors. If GP0 is found
' joined to GP1, COM1 is also read back. A PicoMite is told which pins a port uses; a CMM2's are fixed: COM1 on
' GP0 and GP1 (pins 8 and 10), I2C2 on GP14 and GP15 (27 and 28), SPI on GP18 to GP20 (23, 19 and 21).
Option Explicit
ct_begin "comms"
Dim Integer n, linked
Dim String s$

' --- is GP0 joined to GP1?
SetPin GP0, DOUT
SetPin GP1, DIN, PULLUP
Pin(GP0) = 0 : Pause 2
linked = (Pin(GP1) = 0)
Pin(GP0) = 1 : Pause 2
linked = linked And (Pin(GP1) = 1)
SetPin GP0, OFF : SetPin GP1, OFF

' --- COM1 on GP0 (transmit) and GP1 (receive)
If ct_family$ <> "cmm2" Then SetPin GP1, GP0, COM1
Open "COM1:9600" As #5
ct_true "an open serial port has room in its transmit buffer", Lof(#5) > 0
ct_eq_i "and nothing received", Loc(#5), 0
Print #5, "hello";
Pause 30
If linked Then
  ct_eq_i "five characters came back", Loc(#5), 5
  ct_eq_s "and they are the ones sent", Input$(5, #5), "hello"
Else
  ct_skip "serial loop-back: count", "GP0 is not joined to GP1"
  ct_skip "serial loop-back: content", "GP0 is not joined to GP1"
EndIf
On Error Skip
Open "COM1:9600" As #6
ct_err "a serial port cannot be opened twice", ""
Close #5
On Error Skip
Print #5, "x"
ct_err "a closed serial port cannot be written", ""
If ct_family$ <> "cmm2" Then SetPin GP0, OFF : SetPin GP1, OFF

' --- I2C2 (a PicoMite: on GP6 and GP7): nothing is there to answer
If ct_family$ <> "cmm2" Then SetPin GP6, GP7, I2C2
I2C2 Open 100, 100
I2C2 Check &H50
ct_true "i2c check of an address where nothing is", MM.I2C <> 0
I2C2 Write &H50, 0, 1, 0
ct_true "i2c write to an address where nothing is", MM.I2C <> 0
On Error Skip
I2C2 Open 100, 100
ct_err "i2c cannot be opened twice", ""
I2C2 Close
On Error Skip
I2C2 Check &H50
ct_err "i2c check when the port is closed", ""
If ct_family$ <> "cmm2" Then SetPin GP6, OFF : SetPin GP7, OFF

' --- SPI (a PicoMite: on GP4 (in), GP3 (out), GP2 (clock)). A board whose panel or SD card has the port as its SYSTEM SPI
' (a WebMite with an ILI9341 on GP18, GP19 and GP16) refuses it, rightly: the checks are skipped there
Dim Integer spifree = 1
If ct_family$ <> "cmm2" Then
  On Error Skip
  SetPin GP4, GP3, GP2, SPI
  If Instr(MM.ErrMsg$, "in use for SYSTEM SPI") Then spifree = 0
  On Error Clear
EndIf
If spifree Then
  SPI Open 1000000, 0, 8
  n = SPI(&HAA)
  ct_true "an spi transfer returns a byte", n >= 0 And n <= 255
  On Error Skip
  SPI Open 1000000, 0, 8
  ct_err "spi cannot be opened twice", ""
  SPI Close
  ' "An spi transfer when the port is closed" is not asked here: once a file has been written on the SD card since
  ' start-up, 8.00.00RC3 does not give "Not open" but waits for ever (cap/spi_after_sd.bas, run on demand).
  If ct_family$ <> "cmm2" Then SetPin GP4, OFF : SetPin GP3, OFF : SetPin GP2, OFF
Else
  ct_skip "an spi transfer returns a byte", "the port is the board's SYSTEM SPI"
  ct_skip "spi cannot be opened twice", "the port is the board's SYSTEM SPI"
EndIf

ct_end
End
