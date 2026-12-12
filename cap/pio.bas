' REQ: CMD:PIO
' DIALECT: picomite
' COVERS: PIO PIO-CLEAR PIO-PROGRAM-LINE PIO-INIT-MACHINE PIO-START PIO-STOP PIO-READ PIO-WRITE PIO-ASSEMBLE PIO(
' COVERS: .PROGRAM .LINE .LABEL .END-PROGRAM JMP SET MOV PUSH PULL
' The clock is given in Hz, as the firmware takes it (its message: "Clock must be in range 4806 to 315000000").
' The first free PIO, state machine 0, no pin: programs that only move numbers between the registers and the FIFOs.
Option Explicit
ct_begin "pio"
Dim Integer P, v, a(3)
' the first PIO the firmware will give: a build's video, sound and radio take the others (a PC3 leaves only PIO 0)
For P = 0 To 3
  On Error Skip
  PIO Clear P
  If MM.Errno = 0 Then Exit For
Next P
On Error Clear
ct_true "one PIO is free for programs", P <= 2

' --- a program given as op-codes: put 5 in the receive FIFO, then stop in a loop
PIO Clear P
PIO Program Line P, 0, &HE025      ' set x, 5
PIO Program Line P, 1, &HA0C1      ' mov isr, x
PIO Program Line P, 2, &H8020      ' push block
PIO Program Line P, 3, &H0003      ' jmp 3
PIO Init Machine P, 0, 1000000
PIO Start P, 0
Pause 20
PIO Read P, 0, 1, v
ct_eq_i "op-codes: the number the program pushed", v, 5
PIO Read P, 0, 1, v
ct_eq_i "reading an empty FIFO gives -1", v, -1
PIO Stop P, 0

' --- an echo: what is written to the transmit FIFO comes back in the receive FIFO
PIO Clear P
PIO Program Line P, 0, &H80A0      ' pull block
PIO Program Line P, 1, &HA0C7      ' mov isr, osr
PIO Program Line P, 2, &H8020      ' push block
PIO Program Line P, 3, &H0000      ' jmp 0
PIO Init Machine P, 0, 1000000
PIO Start P, 0
PIO Write P, 0, 1, &H12345678
Pause 20
PIO Read P, 0, 1, v
ct_eq_i "a word written comes back", v, &H12345678
PIO Write P, 0, 3, 11, 22, 33
Pause 20
PIO Read P, 0, 3, a()
ct_eq_i "three words written come back in order", a(0) * 10000 + a(1) * 100 + a(2), 112233
PIO Stop P, 0

' --- the same first program through the assembler
PIO Clear P
PIO Assemble P, ".program ct"
PIO Assemble P, ".line 0"
PIO Assemble P, "set x, 7"
PIO Assemble P, "mov isr, x"
PIO Assemble P, "push block"
PIO Assemble P, "stay:"
PIO Assemble P, "jmp stay"
PIO Assemble P, ".end program"
PIO Init Machine P, 0, 1000000
PIO Start P, 0
Pause 20
PIO Read P, 0, 1, v
ct_eq_i "assembled: the number the program pushed", v, 7
PIO Stop P, 0
PIO Clear P

On Error Skip
PIO Start 9, 0
ct_err "a PIO that does not exist", ""
On Error Skip
PIO Start P, 9
ct_err "a state machine that does not exist", ""

ct_end
End
