' REQ: none
' DIALECT: any
' COVERS: PAUSE SETTICK-PAUSE
' COVERS: TIMER PAUSE SETTICK DATE$ TIME$ DATETIME$( EPOCH( DAY$( OPTION-MILLISECONDS
' Times are checked against a tolerance, and ticks are counted. The clock is read and never set.
Option Explicit
ct_begin "timing"
Dim Integer i, n, t0, t1, ticks, ticks2
Dim Float x
Dim String s$

' --- TIMER and PAUSE
t0 = Timer
Pause 100
t1 = Timer
ct_true "timer runs forward", t1 > t0
ct_true "pause 100 takes 100 ms (95 to 130)", t1 - t0 >= 95 And t1 - t0 <= 130
Timer = 0
ct_true "timer = 0 resets it", Timer < 20
Timer = 5000
ct_true "timer can be set", Timer >= 5000 And Timer < 5020
t0 = Timer
Pause 1.5
ct_true "pause of a fraction of a millisecond", Timer - t0 < 10

' --- SETTICK: counted, not timed
ticks = 0
SetTick 20, ontick
Pause 210
SetTick 0, 0
n = ticks
ct_true "settick 20 ms fires about 10 times in 210 ms (8 to 11)", n >= 8 And n <= 11
Pause 60
ct_eq_i "settick 0 stops it", ticks, n
ticks = 0 : ticks2 = 0
SetTick 20, ontick, 1
SetTick 50, ontick2, 2
Pause 210
SetTick 0, 0, 1
SetTick 0, 0, 2
ct_true "two tick timers: the first", ticks >= 8 And ticks <= 11
ct_true "two tick timers: the second (3 to 5)", ticks2 >= 3 And ticks2 <= 5

' --- the clock: its form, and conversions that do not depend on the time of day
s$ = Date$
ct_true "date$ is dd-mm-yyyy", Len(s$) = 10 And Mid$(s$, 3, 1) = "-" And Mid$(s$, 6, 1) = "-"
s$ = Time$
' TIME$ is hh:mm:ss, or hh:mm:ss.mmm while OPTION MILLISECONDS is ON: both are tried, and the option is left as it was.
n = Len(s$)
Option Milliseconds Off
s$ = Time$
ct_true "time$ is hh:mm:ss with OPTION MILLISECONDS OFF", Len(s$) = 8 And Mid$(s$, 3, 1) = ":" And Mid$(s$, 6, 1) = ":"
Option Milliseconds On
s$ = Time$
ct_true "time$ is hh:mm:ss.mmm with OPTION MILLISECONDS ON", Len(s$) = 12 And Mid$(s$, 9, 1) = "." And Mid$(s$, 3, 1) = ":"
ct_true "its milliseconds are digits", Val(Right$(s$, 3)) >= 0 And Val(Right$(s$, 3)) <= 999 And Instr("0123456789", Right$(s$, 1)) > 0
If n = 8 Then Option Milliseconds Off
ct_eq_s "datetime$(0)", DateTime$(0), "01-01-1970 00:00:00"
ct_eq_s "datetime$ of 1 January 2000", DateTime$(946684800), "01-01-2000 00:00:00"
ct_eq_s "datetime$ of a leap day", DateTime$(1709210096), "29-02-2024 12:34:56"
ct_eq_i "epoch of 1 January 2000", Epoch("01-01-2000 00:00:00"), 946684800
ct_eq_i "epoch and datetime$ round trip", Epoch(DateTime$(1234567890)), 1234567890
ct_eq_s "day$ of 1 January 2000", Day$("01-01-2000"), "Saturday"
ct_eq_s "day$ of 29 February 2024", Day$("29-02-2024"), "Thursday"
ct_eq_s "day$ with yyyy-mm-dd", Day$("2026-12-10"), "Thursday"
ct_true "epoch(now) is after 2024", Epoch(NOW) > 1704067200


' a PAUSE between THEN and ELSE, cut short by interrupts: it went on from memory that had been given back (30 Dec 2026)
Dim Integer condcalls, waited
ticks = 0 : waited = Timer
SetTick 5, ontick
If condfn() = 1 Then Pause 100 Else condcalls = 50
waited = Timer - waited
SetTick 0, ontick
ct_eq_i "IF ... THEN PAUSE ... ELSE works out its condition once", condcalls, 1
ct_true "IF ... THEN PAUSE ... ELSE waits its time", waited > 97 And waited < 130
ct_true "IF ... THEN PAUSE ... ELSE lets the interrupts run", ticks > 10

ct_end
End

Sub ontick
  ticks = ticks + 1
End Sub

Sub ontick2
  ticks2 = ticks2 + 1
End Sub

Function condfn() As Integer
  condcalls = condcalls + 1
  condfn = 1
End Function
