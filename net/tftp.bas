' REQ: WIFI CMD:WEB LONGSTRING FILE
' DIALECT: any
' COVERS: WEB-TCP-CLIENT-REQUEST
' TIME: 200
' The station's TFTP server, with the runner's peer (tools/peer.py) as its client: up to eight times, 10,000 bytes
' written to a file and read back at once, with no pause after the write's last ACK. A read asked for that soon
' was refused with "Only one connection at a time is supported" (CMM2, December 2026: the server's own console
' message polled the network before the write had been closed). Then the file as the station has it.
' On the CMM2 the refusal showed only with OPTION RADIO BOTH and OPTION TELNET CONSOLE ON together (about a third
' of reads refused on 617858b; fixed in 9b1f33f): a station without both passes whatever the build.
' The server tells the console of each transfer; those lines are not the module's.
Option Explicit
ct_begin "tftp"
Const PEER$ = "@PEERIP@"
Const PORT = @PEERPORT@
Const SIZE = 10000
Const ROUNDS = 8
Dim Integer i, n, total, buf(100)
Dim String s$, r$, f$ = "@CTDIR@/tftp.tmp", crlf$ = Chr$(13) + Chr$(10)

On Error Skip
Kill f$
On Error Clear
On Error Skip
WEB Open TCP Client PEER$, PORT
ct_noerr "a TCP connection to the peer opens"
s$ = ""
On Error Skip
WEB TCP Client Request "TFTP " + MM.Info(IP ADDRESS) + " " + f$ + " " + Str$(SIZE) + " " + Str$(ROUNDS) + crlf$, buf(), 95000
ct_noerr "the peer answers when its transfers are done"
If LLen(buf()) > 0 Then s$ = LGetStr$(buf(), 1, Min(LLen(buf()), 200))
On Error Skip
WEB Close TCP Client
On Error Clear
If Instr(s$, Chr$(13)) Then s$ = Left$(s$, Instr(s$, Chr$(13)) - 1)
r$ = s$                                 ' the peer's answer, or nothing if none came
' The peer makes good a packet the Wi-Fi loses, as a real client does (resent, busy: how often), so a lost packet
' costs time and not the test. It begins no new round once 55 s have gone: rounds may then be fewer than asked.
Print "#CT INFO the peer: " + s$
ct_eq_i "no transfer failed", field%(s$, "failed"), 0
ct_eq_i "no read asked for straight after a write was refused", field%(s$, "refused"), 0
ct_true "every file read back is the file written", field%(s$, "rounds") >= 1 And field%(s$, "same") = field%(s$, "rounds")
' A slow link is shown, not failed: a skip says how many rounds ran and how long the slowest took.
If field%(s$, "rounds") < ROUNDS Then
  ct_skip "all" + Str$(ROUNDS) + " rounds run", "only" + Str$(field%(s$, "rounds")) + " in the time: the slowest took" + Str$(field%(s$, "slowest")) + " s, with" + Str$(field%(s$, "resent")) + " packets resent"
Else
  ct_ok "all" + Str$(ROUNDS) + " rounds run"
EndIf

n = -1
On Error Skip
n = MM.Info(FILESIZE f$)
On Error Clear
ct_eq_i "the file on the station is as long as the one sent", n, SIZE
total = 0
On Error Skip
Open f$ For Input As #9
If MM.Errno = 0 Then
  Do While Not Eof(#9)
    s$ = Input$(250, #9)
    For i = 1 To Len(s$)
      total = total + Asc(Mid$(s$, i, 1))
    Next i
  Loop
  Close #9
EndIf
On Error Clear
ct_eq_i "and its bytes add up to the same", total, field%(r$, "sum")
On Error Skip
Kill f$
On Error Clear
ct_end
End

Function field%(a$, k$)
  Local Integer p = Instr(a$, k$ + "=")
  field% = -1
  If p Then field% = Val(Mid$(a$, p + Len(k$) + 1))
End Function
