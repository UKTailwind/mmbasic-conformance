' REQ: PIN:GP0 PIN:GP1 PIN:GP2 PIN:GP3
' DIALECT: any
' COVERS: SETPIN PIN( PORT( PULSE PULSIN( MM.INFO(-PIN MM.INFO(-PINNO SETPIN-DOUT SETPIN-DIN SETPIN-OFF SETPIN-INTH
' No wire is needed: an output pin reads back its own setting, and an input its own pull-up. If GP0 is found
' joined to GP1 the interrupt and pulse-width checks run as well; otherwise they are skipped. On a CMM2 GP0 to GP3
' are pins 8, 10, 12 and 22 of its connector.
Option Explicit
ct_begin "pins"
Dim Integer i, n, linked, hits, a, b
Dim Float w

' --- a digital output reads back what it was set to
SetPin GP0, DOUT
Pin(GP0) = 1
ct_eq_i "an output set high reads high", Pin(GP0), 1
Pin(GP0) = 0
ct_eq_i "an output set low reads low", Pin(GP0), 0
ct_eq_s "MM.INFO(PIN) of an output", MM.Info(PIN MM.Info(PINNO GP0)), ct_pinstate$("DOUT")
ct_eq_i "MM.INFO(PINNO) takes a string too", MM.Info(PINNO "GP0"), MM.Info(PINNO GP0)
SetPin GP0, OFF
ct_eq_s "MM.INFO(PIN) of a pin set OFF", MM.Info(PIN MM.Info(PINNO GP0)), ct_pinstate$("OFF")
Pin(GP0) = 1
SetPin GP0, DOUT
ct_eq_i "a level set before SETPIN is the level the output starts at", Pin(GP0), 1
SetPin GP0, OFF

' --- an input with a pull-up reads high. (No pull-down check: the RP2350's pads can hold a pin high against it.)
SetPin GP2, DIN, PULLUP
ct_eq_i "an input with a pull-up reads high", Pin(GP2), 1
ct_eq_s "MM.INFO(PIN) of an input", MM.Info(PIN MM.Info(PINNO GP2)), ct_pinstate$("DIN")
On Error Skip
Pin(GP2) = 1
ct_err "an input cannot be set", ""
SetPin GP2, OFF

' --- is GP0 joined to GP1? Asked before PORT, which must then never set the two against each other through the
' wire (14 Dec 2026: with the link, &B1010 read back 11, and two outputs were fighting)
SetPin GP0, DOUT
SetPin GP1, DIN, PULLUP
Pin(GP0) = 0
Pause 2
linked = (Pin(GP1) = 0)
Pin(GP0) = 1
Pause 2
linked = linked And (Pin(GP1) = 1)
SetPin GP1, OFF

' --- PORT: every bit set both ways; with GP0 joined to GP1 the two are always set alike
If linked Then
  a = &B0011 : b = &B1100
Else
  a = &B1010 : b = &B0101
EndIf
SetPin GP0, DOUT : SetPin GP1, DOUT : SetPin GP2, DOUT : SetPin GP3, DOUT
Port(GP0, 4) = a
ct_eq_i "port sets four pins: the bits", Pin(GP0) + Pin(GP1) * 2 + Pin(GP2) * 4 + Pin(GP3) * 8, a
Port(GP0, 4) = b
ct_eq_i "port sets four pins: the other bits", Pin(GP0) + Pin(GP1) * 2 + Pin(GP2) * 4 + Pin(GP3) * 8, b
Port(GP0, 2, GP2, 2) = &B1100
ct_eq_i "port with two groups", Pin(GP0) + Pin(GP1) * 2 + Pin(GP2) * 4 + Pin(GP3) * 8, 12
ct_eq_i "the port function reads outputs back", Port(GP0, 4), 12
SetPin GP1, OFF : SetPin GP2, OFF : SetPin GP3, OFF

' --- PULSE
Pin(GP0) = 0
Pulse GP0, 30
ct_eq_i "a 30 ms pulse is high while it runs in the background", Pin(GP0), 1
Pause 60
ct_eq_i "and low again when it is over", Pin(GP0), 0
Pin(GP0) = 1
Pulse GP0, 0.5
ct_eq_i "a short pulse from high ends high", Pin(GP0), 1
SetPin GP0, OFF

' --- errors
If ct_family$ = "cmm2" Then
  On Error Skip
  SetPin 1, DIN
Else
  On Error Skip
  SetPin GP0, AIN
EndIf
ct_err "analogue input on a pin that has no converter (CMM2: a pin that is a supply)", ""
On Error Skip
SetPin GP0, NOSUCHMODE
ct_err "an unknown pin mode", ""
On Error Skip
Pulse GP1, 5
ct_err "pulse on a pin that is not an output", ""

' --- is GP0 joined to GP1?
SetPin GP0, DOUT
SetPin GP1, DIN, PULLUP
Pin(GP0) = 0
Pause 2
linked = (Pin(GP1) = 0)
Pin(GP0) = 1
Pause 2
linked = linked And (Pin(GP1) = 1)
SetPin GP1, OFF
If linked Then
  hits = 0
  Pin(GP0) = 0
  SetPin GP1, INTH, onrise
  For i = 1 To 5
    Pin(GP0) = 1 : Pause 5 : Pin(GP0) = 0 : Pause 5
  Next i
  SetPin GP1, OFF
  ct_eq_i "five rising edges give five interrupts", hits, 5
  SetPin GP1, DIN
  Pin(GP0) = 0
  Pulse GP0, 2
  w = Pulsin(GP1, 1, 50000)
  ct_true "pulsin measures a pulse still to come as -1 or its width", w = -1 Or (w > 1800 And w < 2200)
  SetPin GP1, OFF
Else
  ct_skip "pin interrupts", "GP0 is not joined to GP1"
  ct_skip "pulsin", "GP0 is not joined to GP1"
EndIf
SetPin GP0, OFF

ct_end
End

Sub onrise
  hits = hits + 1
End Sub
