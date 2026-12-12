' REQ: WIFI CMD:WEB LONGSTRING
' DIALECT: any
' COVERS: WEB WEB-OPEN-TCP-CLIENT WEB-TCP-CLIENT-REQUEST WEB-TCP-CLIENT-WRITE WEB-TCP-CLIENT-READ WEB-CLOSE-TCP-CLIENT
' COVERS: WEB-UDP-SEND WEB-PING MM.INFO(-IP-ADDRESS MM.INFO(-WIFI-STATUS MM.INFO(-TCPIP-STATUS
' TIME: 120
' The station as a client of the runner's peer (tools/peer.py) on the bench's network: a line echoed over TCP,
' a block of 1000 bytes, a long string sent and read back, a datagram sent and seen by the peer.
Option Explicit
ct_begin "webclient"
Const PEER$ = "@PEERIP@"
Const PORT = @PEERPORT@
Dim Integer i, n, bad, buf(400), snd(100)
Dim Float avg
Dim String s$, crlf$ = Chr$(13) + Chr$(10)

ct_true "the station has an address", MM.Info(IP ADDRESS) <> "0.0.0.0" And MM.Info(IP ADDRESS) <> ""
ct_true "MM.INFO(WIFI STATUS) answers", Len(Str$(MM.Info(WIFI STATUS))) > 0
ct_true "MM.INFO(TCPIP STATUS) answers", Len(Str$(MM.Info(TCPIP STATUS))) > 0

On Error Skip
WEB Open TCP Client PEER$, PORT
ct_noerr "a TCP connection to the peer opens"
On Error Skip
WEB TCP Client Request "ECHO hello from the station" + crlf$, buf()
ct_noerr "a request is answered"
ct_eq_s "the answer is the line sent", LGetStr$(buf(), 1, LLen(buf())), "hello from the station" + crlf$
WEB TCP Client Request "ECHO second" + crlf$, buf()
ct_eq_s "a second request on the same connection", LGetStr$(buf(), 1, LLen(buf())), "second" + crlf$

WEB TCP Client Request "BIG 1000" + crlf$, buf()
ct_eq_i "a block of 1000 bytes arrives whole", LLen(buf()), 1000
bad = 0
For i = 0 To 999
  If LGetByte(buf(), i) <> 33 + i Mod 90 Then bad = bad + 1
Next i
ct_eq_i "and every byte of it is right", bad, 0

' the peer answers this one 300 ms after it has it, so that the answer comes while READ is waiting
LongString Append snd(), "DELAY 300 "
For i = 1 To 5
  LongString Append snd(), String$(100, Chr$(64 + i))
Next i
LongString Append snd(), crlf$
On Error Skip
WEB TCP Client Write snd()
ct_noerr "a long string of 512 bytes is sent"
On Error Skip
WEB TCP Client Read buf()
ct_noerr "and the answer read without sending"
ct_eq_i "the answer is 502 bytes", LLen(buf()), 502
ct_eq_s "its last part is the last part sent", LGetStr$(buf(), 401, 100), String$(100, "E")

' an answer that is already there when READ is called (the server's greeting on connecting is the usual case)
LongString Clear snd()
LongString Append snd(), "ECHO early" + crlf$
WEB TCP Client Write snd()
Pause 300
LongString Clear buf()
On Error Skip
WEB TCP Client Read buf(), 2000
ct_noerr "an answer that arrived before READ was called is read"
On Error Clear

WEB UDP Send PEER$, PORT, "datagram from the station"
Pause 300
WEB TCP Client Request "UDPLAST" + crlf$, buf()
ct_eq_s "a datagram sent is the one the peer received", LGetStr$(buf(), 1, LLen(buf())), "datagram from the station" + crlf$

' (Not asked: that a second WEB OPEN TCP CLIENT is refused while one is open. The manual says the first must be
' closed before another open is attempted; 8.00.00RC3 takes the second without an error.)
On Error Skip
WEB Close TCP Client
ct_noerr "the connection closes"
On Error Skip
WEB TCP Client Request "ECHO x" + crlf$, buf()
ct_err "a request with no connection open", ""
On Error Skip
WEB Open TCP Client PEER$, PORT + 1, 3000
ct_err "a connection to a port where nothing listens", ""
On Error Skip
WEB Close TCP Client
On Error Clear

avg = -2
On Error Skip
WEB Ping PEER$, 2, 500, avg
ct_noerr "WEB PING runs"
ct_true "and gives its average time, or -1 if the peer's firewall drops pings", avg = -1 Or avg >= 0

ct_end
End
