' REQ: PIN:GP0 PIN:GP1 PIN:GP2 PIN:GP3 CMD:STEPPER
' DIALECT: picomite
' COVERS: STEPPER GC, STEPPER GCODE, STEPPER POSITION, STEPPER CLEAR, STEPPER AXIS, STEPPER RESET
' G92 gives the present position a new value. It had the wrong sign (G92 X5 at 10 gave 15), and with moves waiting it
' forgot where they end, so a later Y10 went to 20. G90 alone on its line was refused. After STEPPER CLEAR the moves were
' planned from 0, and after STEPPER POSITION with moves waiting from the wrong place (31 December 2026).
Option Explicit
Dim Integer i
ct_begin "g92"
STEPPER INIT
STEPPER AXIS X, GP0, GP1, , 0, 100, 6000, 500
STEPPER AXIS Y, GP2, GP3, , 0, 100, 6000, 500
STEPPER POSITION X, 10 : STEPPER POSITION Y, 20
STEPPER GC G92 X5
ct_eq_f "G92 X5", Peek(STEPPER X), 5, 0.001
ct_eq_f "leaves Y", Peek(STEPPER Y), 20, 0.001
STEPPER GCODE G92, X, -3, Y, 4
ct_eq_f "STEPPER GCODE G92, X, -3", Peek(STEPPER X), -3, 0.001
ct_eq_f "and Y", Peek(STEPPER Y), 4, 0.001
STEPPER POSITION HOME
ct_eq_f "STEPPER POSITION HOME ends it", Peek(STEPPER X), 0, 0.001
STEPPER GC G91
STEPPER GC G61
STEPPER GS "G64 G90"
ct_true "G91, G61, G64 and G90 alone on their lines", 1
STEPPER GC G91
On Error Skip
STEPPER GC G90 X3
ct_true "a mode and a position without a G0 or G1 is an error", MM.Errno <> 0
On Error Clear
STEPPER GC G1 X0 Y2 F6000
STEPPER GC G1 X0 Y-2 F6000
STEPPER GC G90
STEPPER GC G1 X10 Y10 F6000
STEPPER GC G92 X0
STEPPER GC G1 X5 Y10 F6000
STEPPER RUN
waitidle
ct_eq_f "G92 with a move waiting: X", Peek(STEPPER X), 5, 0.02
ct_eq_f "and Y, which it did not name", Peek(STEPPER Y), 10, 0.02
STEPPER GC G1 X25 Y30 F3000
Pause 100
STEPPER GC G92 X0 Y0
STEPPER GC G1 X-20 Y-20 F6000
waitidle
ct_eq_f "G92 while it moves", Peek(STEPPER X), -20, 0.02
STEPPER POSITION HOME
STEPPER LIMITS X, 0, 12
STEPPER GC G1 X10 F6000
STEPPER GC G92 X0
On Error Skip
STEPPER GC G1 X3 F6000
ct_true "the soft limits are the machine's", Instr(MM.ErrMsg$, "limits") > 0
On Error Clear
STEPPER GC G1 X2 F6000
waitidle
ct_eq_f "and a move inside them is made", Peek(STEPPER X), 2, 0.02
STEPPER POSITION X, 50
STEPPER LIMITS X, 0, 100
STEPPER CLEAR
STEPPER GC G1 X60 F6000
waitidle
ct_eq_f "a move after STEPPER CLEAR at 50", Peek(STEPPER X), 60, 0.02
STEPPER POSITION HOME
STEPPER GC G1 X10 Y5 F1000
STEPPER GC G1 X20 Y5 F6000
STEPPER POSITION Y, 40
STEPPER GC G1 X20 Y45 F6000
waitidle
ct_true "STEPPER POSITION with moves waiting", Abs(Peek(STEPPER Y) - 45) < 0.02 And Abs(Peek(STEPPER X) - 20) < 0.02
' a move that ends on half a step, and G92 before it is made: the next must not go a step too far or too short
STEPPER POSITION HOME
For i = 1 To 10
  STEPPER GC G1 X0.005 F6000
  STEPPER GC G92 X100
  STEPPER GC G1 X100 F6000
  STEPPER GC G92 X0
Next i
waitidle
ct_true "G92 on half a step, 10 times", Abs(Peek(STEPPER X)) < 0.002
STEPPER POSITION HOME
STEPPER POSITION X, 0.29
ct_eq_f "STEPPER POSITION takes the nearest step", Peek(STEPPER X), 0.29, 0.001
STEPPER POSITION X, 30
STEPPER GC G92 X7
STEPPER AXIS X, GP0, GP1, , 0, 100, 6000, 500
ct_eq_f "STEPPER AXIS again: the axis is at 0", Peek(STEPPER X), 0, 0.001
STEPPER GC G1 X4 F6000
waitidle
ct_eq_f "and a move starts from there", Peek(STEPPER X), 4, 0.02
STEPPER RESET
STEPPER AXIS X, GP0, GP1, , 0, 100, 6000, 500
STEPPER POSITION HOME
STEPPER RUN
STEPPER GC G1 X3 F6000
waitidle
ct_eq_f "after STEPPER RESET too", Peek(STEPPER X), 3, 0.02
STEPPER GC G1 X30 F1000
On Error Skip
STEPPER AXIS X, GP0, GP1, , 0, 100, 6000, 500
ct_true "an axis is not changed while it moves", MM.Errno <> 0
On Error Clear
waitidle
' (GP2 is a free pin: the axis moves off it when SPINDLE has it)
STEPPER SPINDLE GP2
STEPPER SPINDLE GP2, 1
On Error Skip
STEPPER SPINDLE GP0
ct_true "SPINDLE on an axis pin is refused, and it keeps its own", MM.Errno <> 0 And MM.Info$(PIN GP2) <> "OFF"
On Error Clear
On Error Skip
STEPPER GC G28 X0
ct_true "G28 X0 alone does not home all the axes", Instr(MM.ErrMsg$, "at least one axis") > 0
On Error Clear
STEPPER RESET
ct_eq_s "STEPPER RESET frees the pins", MM.Info$(PIN GP0) + MM.Info$(PIN GP2), "OFFOFF"
On Error Skip
STEPPER AXIS X, GP0, GP1, GP2, 0, 100, 6000, -1
ct_true "a refused STEPPER AXIS takes no pins", MM.Errno <> 0 And MM.Info$(PIN GP0) + MM.Info$(PIN GP2) = "OFFOFF"
On Error Clear
' the driver of an axis that is given again is on after STEPPER RUN (GP2 low), and with STEPPER RUN given before
STEPPER AXIS X, GP0, GP1, GP2, 0, 100, 6000, 500
STEPPER POSITION HOME
i = (Peek(WORD &HD0000010) >> 2) And 1
STEPPER RUN
i = i * 10 + ((Peek(WORD &HD0000010) >> 2) And 1)
STEPPER AXIS X, GP0, GP1, GP2, 0, 100, 6000, 500
i = i * 10 + ((Peek(WORD &HD0000010) >> 2) And 1)
ct_eq_i "the driver's enable pin", i, 100
STEPPER CLOSE
ct_eq_s "STEPPER CLOSE frees the pins", MM.Info$(PIN GP0), "OFF"
SetPin GP0, DOUT
STEPPER RESET
ct_eq_s "STEPPER RESET after CLOSE leaves a pin that is not its own", MM.Info$(PIN GP0), "DOUT"
SetPin GP0, OFF
ct_end
End
Sub waitidle
  For i = 1 To 40
    Pause 100
    If i > 3 And Peek(STEPPER ACTIVE) = 0 Then Exit For
  Next i
End Sub
