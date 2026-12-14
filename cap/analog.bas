' REQ picomite: PIN:GP43
' REQ cmm2: PIN:GP26
' DIALECT: any
' COVERS: SETPIN-AIN SETPIN-ARAW PIN(
' With nothing connected the voltage is not known: only that it is a voltage. GP43 on a PicoMite; GP26 (pin 26) on a
' CMM2, whose raw reading is 0 to 65535.
Option Explicit
ct_begin "analog"
Dim Float v
Dim Integer r, p, top = 4095
p = MM.Info(PINNO Choice(ct_family$ = "cmm2", "GP26", "GP43"))
If ct_family$ = "cmm2" Then top = 65535
SetPin p, AIN
v = Pin(p)
ct_true "an analogue input reads between 0 and 3.4 volts", v >= 0 And v <= 3.4
ct_eq_s "MM.INFO(PIN) of an analogue input", MM.Info(PIN p), ct_pinstate$("AIN")
SetPin p, OFF
SetPin p, ARAW
r = Pin(p)
ct_true "a raw analogue input reads between 0 and 4095 (65535 on a CMM2)", r >= 0 And r <= top
SetPin p, OFF
' PIN(TEMP): the chip's own sensor, on a CMM2 too (the H743's, by its factory calibration), where its name is in
' quotes, PIN("TEMP") (Peter, 14 Dec 2026); the PicoMite's is a keyword
If ct_family$ = "cmm2" Then
  v = Pin("TEMP")
Else
  v = Pin(TEMP)
EndIf
ct_true "pin(temp) is a temperature a board could be at (-10 to 90)", v > -10 And v < 90
ct_end
End
