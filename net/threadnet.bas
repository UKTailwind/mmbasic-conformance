' REQ: WIFI CMD:WEB CMD:THREAD
' DIALECT: any
' COVERS: THREAD WEB
' TIME: 60
' The last thread ends while the main program is in a WEB command: the network is free again when the command is over,
' and the next thread's WEB command runs. The main program was left with it, and that thread waited for ever (31 December
' 2026). WEB SCAN is the command: it waits a second or more with the threads running, and asks nothing of the network.
Option Explicit
ct_begin "threadnet"
Dim Integer a(1000), b(1000), done

Thread Start 1, short
Web Scan a()
ct_eq_i "the thread ended during the scan", MM.Info(THREAD 1), 0
Thread Start 1, scan
Timer = 0
Do While done = 0 And Timer < 12000
  Pause 20
Loop
ct_eq_i "the next thread's scan runs", done, 1
If done = 0 Then Thread Stop 1
ct_end
End

Sub short
  Pause 200
End Sub
Sub scan
  Web Scan b()
  done = 1
End Sub
