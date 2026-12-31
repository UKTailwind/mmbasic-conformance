' REQ: PIN:GP0 PIN:GP1 PIN:GP2 PIN:GP3 PIN:GP4 CMD:STEPPER
' DIALECT: picomite
' COVERS: STEPPER HWLIMITS, STEPPER POSITION, STEPPER GC, STEPPER GCODE, STEPPER CLOSE
' A limit switch trips in the middle of a move and empties the buffer. With a dwell, an M3 or an M5 waiting after it,
' STEPPER POSITION left the planner where the lost moves would have ended: a move to 10 went to -26 (31 December 2026).
' The switch is GP4's input turned over (GPIO4_CTRL's INOVER), so nothing has to be wired.
' And G28 A homed X, Y and Z; STEPPER ENABLE after STEPPER CLOSE drove a pin that was no longer its own.
Option Explicit
Dim Integer n, i, a, b
ct_begin "steptrip"
STEPPER INIT
STEPPER AXIS X, GP0, GP1, , 0, 100, 6000, 500
STEPPER HWLIMITS GP2, GP3, GP4
tripit
STEPPER GC G4 P10
STEPPER POSITION HOME
STEPPER GC G1 X10 F6000
STEPPER RUN
waitidle
ct_eq_f "STEPPER POSITION after a trip, with a dwell waiting", Peek(STEPPER X), 10, 0.02
tripit
STEPPER POSITION X, 4
STEPPER GC G4 P10
STEPPER GC G92 X0
STEPPER GC G1 X10 F6000
STEPPER RUN
waitidle
ct_eq_f "G92 after a trip, with a dwell waiting", Peek(STEPPER X), 10, 0.02
On Error Skip
STEPPER GC G28 A
ct_true "G28 A does not home the other axes", Instr(MM.ErrMsg$, "at least one axis") > 0
On Error Clear
On Error Skip
STEPPER GCODE G28, X, 0, A, 1
ct_true "nor does STEPPER GCODE G28, X, 0, A, 1", Instr(MM.ErrMsg$, "at least one axis") > 0
On Error Clear
' a move that ends between two steps, STEPPER POSITION before it is made: 1 mm more is 100 steps more
For i = 0 To 24
  STEPPER POSITION HOME
  STEPPER GC G4 P20
  Execute "STEPPER GC G1 X" + Str$(0.005 + i * 0.01, 0, 3) + " F6000"
  STEPPER POSITION X, 20
  waitidle
  a = Cint(Peek(STEPPER X) * 100)
  STEPPER GC G91
  STEPPER GC G1 X1 F6000
  STEPPER GC G90
  waitidle
  b = Cint(Peek(STEPPER X) * 100)
  If b - a <> 100 Then Inc n
Next i
ct_eq_i "STEPPER POSITION with half a step waiting", n, 0
STEPPER CLOSE
STEPPER INIT
STEPPER AXIS X, GP0, GP1, GP3, 0, 100, 6000, 500
STEPPER CLOSE
SetPin GP3, DOUT
Pin(GP3) = 1
On Error Skip
STEPPER ENABLE ALL, 0
On Error Skip
STEPPER ENABLE ALL, 1
On Error Clear
ct_eq_i "after STEPPER CLOSE a pin is no longer STEPPER's", Pin(GP3), 1
SetPin GP3, OFF
' the position of an axis given before its STEPPER AXIS is not kept, by the planner neither (G1 Y5 went to 15)
STEPPER INIT
STEPPER AXIS X, GP0, GP1, , 0, 100, 6000, 500
STEPPER POSITION Y, 10
STEPPER AXIS Y, GP2, GP3, , 0, 100, 6000, 500
STEPPER GC G1 Y5 F6000
STEPPER RUN
waitidle
ct_eq_f "STEPPER POSITION Y before STEPPER AXIS Y", Peek(STEPPER Y), 5, 0.02
On Error Skip
STEPPER GCODE G92, X
ct_true "G92, X without a value is an error", MM.Errno <> 0
On Error Clear
STEPPER CLOSE
ct_end
End
Sub tripit
  STEPPER POSITION X, 0
  STEPPER GC G1 X50 F1200
  STEPPER RUN
  Pause 600
  Poke WORD &H40028024, Peek(WORD &H40028024) Or &H10000
  Pause 50
  Poke WORD &H40028024, Peek(WORD &H40028024) And &HFFFCFFFF
  Pause 20
End Sub
Sub waitidle
  Local Integer k
  For k = 1 To 200
    Pause 20
    If k > 3 And Peek(STEPPER ACTIVE) = 0 Then Exit For
  Next k
End Sub
