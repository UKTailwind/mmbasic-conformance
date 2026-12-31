' REQ: WIFI CMD:WEB CMD:THREAD
' DIALECT: picomite
' COVERS: WEB THREAD
' TIME: 60
' The first thread is started by a FUNCTION in a WEB command's own argument: its WEB command waits for that one
' (31 December 2026). For the CMM2 too once its Thread.c has the correction: then DIALECT any.
Option Explicit
ct_begin "threadfirst"
Dim Integer b(1000), done, over
On Error Ignore
' (192.0.2.1 is an address for documentation: nobody answers)
WEB OPEN TCP CLIENT ad$(), 81, 2500
over = done
On Error Abort
Timer = 0
Do While done = 0 And Timer < 9000
  Pause 20
Loop
ct_eq_i "the thread's WEB command waited for the one under way", over, 0
ct_eq_i "and ran after it", done, 1
ct_end
End
Function ad$()
  Thread Start 1, sc
  ad$ = "192.0.2.1"
End Function
Sub sc
  Pause 300
  WEB SCAN b()
  done = 1
End Sub
