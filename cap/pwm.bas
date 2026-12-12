' REQ: PIN:GP0 PIN:GP1 CMD:PIO
' DIALECT: picomite
' COVERS: PWM SETPIN-PWM PWM-OFF
' The output is measured with no wire and no meter: a PIO program samples the pads of GP0 and GP1 while the PWM
' drives them (PIN() cannot read a pin that belongs to the PWM). A station may have a wire from GP0 to GP1 (the serial
' and pin modules use one): then channel B is not driven, since two outputs on one wire fight, and its checks are
' skipped (a PicoMiteVGA with that wire failed them, 12 December 2026).
Option Explicit
ct_begin "pwm"
Dim Integer P, a, b, total, linked
Dim Float fa, fb
Const NOB$ = "GP0 is joined to GP1: channel B is not driven"

' --- is GP0 joined to GP1?
SetPin GP0, DOUT
SetPin GP1, DIN, PULLUP
Pin(GP0) = 0 : Pause 2
linked = (Pin(GP1) = 0)
Pin(GP0) = 1 : Pause 2
linked = linked And (Pin(GP1) = 1)
SetPin GP0, OFF : SetPin GP1, OFF
If linked Then Print "#CT INFO GP0 is joined to GP1: channel A alone is driven"

For P = 0 To 3
  On Error Skip
  PIO Clear P
  If MM.Errno = 0 Then Exit For
Next P
On Error Clear
PIO Program Line P, 0, &H4000      ' in pins, 32: GP0 is bit 0, GP1 is bit 1
PIO Program Line P, 1, &H8000      ' push noblock
PIO Program Line P, 2, &H0000      ' jmp 0
PIO Init Machine P, 0, 1000000
PIO Start P, 0

SetPin GP0, PWM0A
If Not linked Then SetPin GP1, PWM0B
ct_eq_s "MM.INFO(PIN) of a PWM pin", Left$(MM.Info(PIN MM.Info(PINNO GP0)), 3), "PWM"

' 1037 Hz, so that the readings do not fall in step with the wave
If linked Then PWM 0, 1037, 25 Else PWM 0, 1037, 25, 75
measure
ct_true "channel A at 25 percent is high about a quarter of the time (0.18 to 0.32)", fa > 0.18 And fa < 0.32
If linked Then
  ct_skip "channel B at 75 percent is high about three quarters of the time (0.68 to 0.82)", NOB$
Else
  ct_true "channel B at 75 percent is high about three quarters of the time (0.68 to 0.82)", fb > 0.68 And fb < 0.82
EndIf
If linked Then PWM 0, 1037, 50 Else PWM 0, 1037, 50, 50
measure
If linked Then
  ct_true "channel A at 50 percent is high about half the time (0.43 to 0.57)", fa > 0.43 And fa < 0.57
Else
  ct_true "both at 50 percent are high about half the time (0.43 to 0.57)", fa > 0.43 And fa < 0.57 And fb > 0.43 And fb < 0.57
EndIf
If linked Then PWM 0, 1037, 100 Else PWM 0, 1037, 100, 0
measure
ct_true "100 percent is always high", fa > 0.99
If linked Then
  ct_skip "0 percent is always low", NOB$
Else
  ct_true "0 percent is always low", fb < 0.01
EndIf
PWM 0, 1037, -25
measure
ct_true "a negative duty inverts the output (high 0.68 to 0.82)", fa > 0.68 And fa < 0.82
PWM 0, OFF
measure
ct_true "after PWM OFF the pins stop moving", (fa < 0.01 Or fa > 0.99) And (fb < 0.01 Or fb > 0.99)

On Error Skip
PWM 0, 1000, 150
ct_err "a duty above 100", ""
On Error Skip
PWM 99, 1000, 50
ct_err "a channel that does not exist", ""
On Error Skip
PWM 0, OFF
On Error Clear
SetPin GP0, OFF
If Not linked Then SetPin GP1, OFF
ct_eq_s "the pin is free again after PWM OFF", MM.Info(PIN MM.Info(PINNO GP0)), "OFF"
PIO Stop P, 0
PIO Clear P
ct_end
End

' the fraction of 3000 readings in which each pin was high, in fa and fb
Sub measure
  Local Integer k, v, n
  Pause 5
  a = 0 : b = 0 : n = 0
  For k = 1 To 8                    ' what was waiting in the FIFO is from before
    PIO Read P, 0, 1, v
  Next k
  For k = 1 To 3000
    PIO Read P, 0, 1, v
    If v <> -1 Then
      n = n + 1
      a = a + (v And 1)
      b = b + ((v >> 1) And 1)
    EndIf
  Next k
  If n = 0 Then n = 1
  fa = a / n
  fb = b / n
End Sub
