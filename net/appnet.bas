' REQ: WIFI LOADER FILE
' DIALECT: any
' COVERS: RUN
' TIME: 180
' The network through the loader's services, against the runner's peer: svctest.app's net section with the peer's
' address (a TCP line and a UDP datagram there and back, a refused connection), and curl as shipped fetching the
' peer's 5000-byte fixture over HTTP.
' AUX: ../native/out/@CTFAMILY@/svctest.app
' PUT: @CTFAMILY@:apps/curl/out/curl.app -> @CTDIR@/curl.app
Option Explicit
ct_begin "appnet"
Dim Integer i, bad, p, f
Dim String s$, l$

On Error Skip
Kill "svctest.res"
On Error Clear
ct_run "svctest.app", "net @PEERIP@ @PEERPORT@"
ct_noerr "svctest.app net runs with the peer's address"
p = -1 : f = 0
On Error Skip
Open "svctest.res" For Input As #9
If MM.Errno = 0 Then
  Do While Not Eof(#9)
    Line Input #9, l$
    If Left$(l$, 4) = "net " Then
      l$ = Mid$(l$, 5)
      p = Val(l$)
      f = Val(Mid$(l$, Instr(l$, " ") + 1))
    EndIf
  Loop
  Close #9
  Kill "svctest.res"
EndIf
On Error Clear
ct_true "its network section finished with nothing failed (17 checks or more)", p >= 17 And f = 0

On Error Skip
Kill "curl.out"
On Error Clear
If ct_family$ = "cmm2" Then          ' (a CMM2's RUN takes the words as they stand on the line)
  On Error Skip
  Run "curl.app", -s -o curl.out http://@PEERIP@:@PEERPORT@/fixture.bin
Else
  On Error Skip
  Run "curl.app", "-s -o curl.out http://@PEERIP@:@PEERPORT@/fixture.bin"
EndIf
ct_noerr "curl.app runs"
ct_eq_i "it fetched the peer's 5000 bytes", MM.Info(FILESIZE "curl.out"), 5000
bad = 0 : i = 0
If MM.Info(FILESIZE "curl.out") = 5000 Then
  Open "curl.out" For Input As #1
  Do While Not Eof(#1)
    s$ = Input$(250, #1)
    For p = 1 To Len(s$)
      If Asc(Mid$(s$, p, 1)) <> ((i * 7 + 3) And 255) Then bad = bad + 1
      i = i + 1
    Next p
  Loop
  Close #1
Else
  bad = -1
EndIf
ct_eq_i "and every byte is the peer's", bad, 0
On Error Skip
Kill "curl.out"
On Error Clear

ct_end
End
