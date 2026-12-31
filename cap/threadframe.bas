' REQ: DISPLAY CMD:THREAD
' DIALECT: cmm2
' COVERS: THREAD PAGE-COPY SYNC
' The last thread ends while the main program waits, and the main program's interrupts go on coming (cap/threadlast.bas is
' the PicoMite's). In PAGE COPY ...,B's wait for the frame each one that fell in the rest of the frame was taken and handed
' to nobody: a SETTICK of 20 ms counted 0 of 66 (31 December 2026).
Option Explicit
ct_begin "threadframe"
Dim Integer n, k
Dim Float t

SetTick 20, ontick
t = Timer
Do While Timer - t < 1000
  Thread Start 1, short
  Page Copy 0 To 0, B
  Thread Wait 1
  k = k + 1
Loop
t = (Timer - t) / 20
SetTick 0, 0
ct_true "every tick is counted when a thread ends in each frame wait", Abs(n - t) < 4
ct_true "PAGE COPY still waits for the frame", k > 20 And k < 110

' the interrupt is a thread's, and the main program's when that thread has ended
Thread Start 1, owner
Pause 30
n = 0
t = Timer
Do While Timer - t < 1000
  Thread Start 2, short
  Page Copy 0 To 0, B
  Thread Wait 2
Loop
t = (Timer - t) / 20
SetTick 0, 0
ct_true "and those of a thread that has ended", Abs(n - t) < 4

' the other waits a last thread can end in
Sync 15000
SetTick 20, ontick
n = 0
t = Timer
Do While Timer - t < 1000
  Thread Start 1, short
  Sync
  Thread Wait 1
  Thread Start 1, short
  Pause 5
  Thread Start 1, short
  Thread Wait 1
  Thread Wait Flag 3, 4
Loop
t = (Timer - t) / 20
SetTick 0, 0
ct_true "a last thread that ends in SYNC, PAUSE and THREAD WAIT", Abs(n - t) < 4
ct_eq_i "no thread is left", MM.Info(THREAD 1) + MM.Info(THREAD 2), 0
ct_end
End

Sub ontick
  n = n + 1
End Sub
Sub short
  Pause 1
End Sub
Sub owner
  SetTick 20, ontick
  Pause 10
End Sub
