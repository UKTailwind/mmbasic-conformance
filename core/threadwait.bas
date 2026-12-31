' REQ: CMD:THREAD
' DIALECT: any
' COVERS: THREAD
' THREAD WAIT and THREAD LOCK work out their arguments once, however many interrupts come while they wait, and the time
' they wait for is the one first asked for. A FUNCTION in an argument was called again after every interrupt (30 Dec 2026).
Option Explicit
ct_begin "threadwait"
Dim Integer cnt, n, bell, flagtime(2)
Dim Integer turns, seen = -1, was
Dim Float t
SetTick 5, ontick
Thread Start 1, holder
Pause 10

cnt = 0 : t = Timer : Thread Wait fn(1), fn(100) : t = Timer - t
ct_eq_i "THREAD WAIT with a time", cnt, 2
ct_true "THREAD WAIT waits its time", t > 98 And t < 125
cnt = 0 : t = Timer : Thread Wait Flag fn(7), fn(60) : t = Timer - t
ct_eq_i "THREAD WAIT FLAG with a time", cnt, 2
ct_true "THREAD WAIT FLAG waits its time", t > 58 And t < 85
bell = n + 6
cnt = 0 : Thread Wait Flag fn(3)
ct_eq_i "THREAD WAIT FLAG ended by an interrupt's routine", cnt * 10 + Flag(3), 11
cnt = 0 : t = Timer
On Error Skip
Thread Lock fn(2), fn(60)
ct_err "THREAD LOCK with a time", "timed out"
t = Timer - t
ct_eq_i "THREAD LOCK works out its arguments once", cnt, 2
ct_true "THREAD LOCK waits its time", t > 58 And t < 85
cnt = 0 : t = Timer : Thread Wait Flag fn(9), fn(30) : t = Timer - t
ct_eq_i "a wait after one that ended in an error", cnt, 2
ct_true "it waits its own time", t > 28 And t < 55

' two threads that wait at once, each for its own time
cnt = 0                                       ' (before the thread starts: it can have its first turn at once, and counts too)
Thread Start 2, waiter
t = Timer : Thread Wait Flag fn(11), fn(80) : t = Timer - t
ct_eq_i "two threads wait at once", cnt, 4
ct_true "the main program waits its own time", t > 78 And t < 105
ct_true "the thread waits its own time", flagtime(1) > 38 And flagtime(1) < 65

' inside THREAD HOLD the arguments are worked out while the others are still held
Thread Stop 1
Thread Start 1, counter
Pause 10
Thread Hold
was = turns
Thread Wait Flag 12, slow(10)
ct_eq_i "a time limit worked out inside THREAD HOLD", seen, was
Thread Release
Thread Stop 1
cnt = 0 : t = Timer
If fn(1) = 1 Then Thread Wait Flag fn(14), fn(50) Else cnt = 100
t = Timer - t
ct_eq_i "THREAD WAIT between THEN and ELSE", cnt, 3
ct_true "it waits its time", t > 48 And t < 75
SetTick 0, ontick
ct_end
End

Function fn(v)
  cnt = cnt + 1
  fn = v
End Function
Function slow(v)
  Local Integer i
  For i = 1 To 2000 : Next i
  seen = turns
  slow = v
End Function
Sub ontick
  n = n + 1
  If n = bell Then Flag(3) = 1
End Sub
Sub holder
  Thread Lock 2
  Do : Pause 5 : Loop
End Sub
Sub waiter
  Local Float t = Timer
  Thread Wait Flag fn(13), fn(40)
  flagtime(1) = Timer - t
End Sub
Sub counter
  Do : turns = turns + 1 : Loop
End Sub
