' REQ: LOADER FILE CMD:USER CMD:THREAD
' DIALECT: picomite
' COVERS: THREAD USER(
' No other thread runs in the BASIC that a module's call runs (a FUNCTION in its argument), and an interrupt that comes
' due in it for another thread is held back until it is over. It was not looked for again afterwards: a SETTICK of a
' thread in a long PAUSE never ran its routine again (31 December 2026). The module is usermod's.
' PUT: out/@CTFAMILY@/modtest.mod -> @CTDIR@/modtest.mod
' (For the CMM2 too, DIALECT: any, once its Thread.c has the correction.)
Option Explicit
ct_begin "threadhold"
Dim Integer n, was
Dim String s$

User Load ct_dir$ + "/modtest.mod"
Thread Start 1, owner
Pause 120
was = n
ct_true "the thread's interrupt runs", n > 0
s$ = User(FMT$ "%.2f", slow(1.5))
ct_eq_s "the module's function", s$, "1.50"
was = n
Timer = 0
Do While Timer < 1000
Loop
ct_true "the thread's interrupt goes on after the module's call", n - was > 15
SetTick 0, 0
Thread Stop 1
User Close
ct_end
End

Function slow(v)
  Local Float t = Timer
  Do While Timer - t < 130
  Loop
  slow = v
End Function
Sub ontick
  n = n + 1
End Sub
Sub owner
  SetTick 50, ontick
  Pause 9000
End Sub
