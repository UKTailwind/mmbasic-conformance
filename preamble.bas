
' ---------------------------------------------------------------------------------------------------------------
' preamble.bas: the assert routines. The runner adds this file to the END of every module, so that a line number
' in an error message is the module's own. It uses only what every build has (kernel/k00.bas tests exactly that).
'
'   ct_begin "name"                      first statement of a module (after OPTION lines)
'   ct_true  "label", condition
'   ct_eq_i  "label", got%, want%
'   ct_eq_f  "label", got!, want!, tolerance!
'   ct_eq_s  "label", got$, want$
'   ct_err   "label", "text"             after a statement under ON ERROR SKIP: it gave an error containing text
'   ct_noerr "label"                     after a statement under ON ERROR SKIP: it gave no error
'   ct_skip  "label", "reason"
'   ct_free%("GP0,GP1")                 1 if the station's profile lists every one of those pins as free
'   ct_end                               last statement of a module
' ---------------------------------------------------------------------------------------------------------------
Sub ct_begin(n$)
  Dim Integer ct_np, ct_nf, ct_ns, ct_ix
  Dim String ct_name$, ct_dir$, ct_pins$, ct_family$
  ct_name$ = n$
  ct_family$ = "@CTFAMILY@"              ' picomite or cmm2: for the few places where the two firmwares differ
  ct_pins$ = "@CTPINS@"                  ' the pins the station's profile says are free: GP0,GP1,...
  ct_dir$ = "@CTDIR@"                    ' the station's test folder: the runner puts the profile's dir here
  Print "#CT BEGIN " + n$ + " 1"
End Sub

Sub ct_ok(l$)
  ct_ix = ct_ix + 1
  ct_np = ct_np + 1
  Print "#CT OK " + Str$(ct_ix) + " " + l$
End Sub

Sub ct_fail(l$, d$)
  ct_ix = ct_ix + 1
  ct_nf = ct_nf + 1
  Print "#CT FAIL " + Str$(ct_ix) + " " + l$ + " | " + d$
End Sub

Sub ct_skip(l$, d$)
  ct_ix = ct_ix + 1
  ct_ns = ct_ns + 1
  Print "#CT SKIP " + Str$(ct_ix) + " " + l$ + " | " + d$
End Sub

Sub ct_true(l$, c%)
  If c% Then
    ct_ok l$
  Else
    ct_fail l$, "false"
  EndIf
End Sub

Sub ct_eq_i(l$, g%, w%)
  If g% = w% Then
    ct_ok l$
  Else
    ct_fail l$, "got=" + Str$(g%) + " want=" + Str$(w%)
  EndIf
End Sub

Sub ct_eq_f(l$, g!, w!, t!)
  If Abs(g! - w!) <= t! Then
    ct_ok l$
  Else
    ct_fail l$, "got=" + Str$(g!) + " want=" + Str$(w!)
  EndIf
End Sub

Sub ct_eq_s(l$, g$, w$)
  If g$ = w$ Then
    ct_ok l$
  Else
    ct_fail l$, "got=[" + Left$(g$, 60) + "] want=[" + Left$(w$, 60) + "]"
  EndIf
End Sub

' run a loadable program with its words. A PicoMite's RUN takes them as a string. A CMM2's takes them as they stand
' on the line, so there the words go in the file ct_run.arg and the program is given "@ct_run.arg": svctest.app
' reads its words from such a file (no other program does: for those, write the line out for each family).
' An error is left in MM.ERRNO for the caller.
Sub ct_run(f$, a$)
  If ct_family$ = "cmm2" And a$ <> "" Then
    Open "ct_run.arg" For Output As #8
    Print #8, a$
    Close #8
    On Error Skip
    Run f$, @ct_run.arg
  ElseIf a$ = "" Then
    On Error Skip
    Run f$
  Else
    On Error Skip
    Run f$, a$
  EndIf
End Sub

Sub ct_err(l$, w$)
  Local Integer e = MM.Errno
  Local String m$ = MM.ErrMsg$
  On Error Clear
  If e = 0 Then
    ct_fail l$, "no error, wanted [" + w$ + "]"
  ElseIf w$ <> "" And Instr(LCase$(m$), LCase$(w$)) = 0 Then
    ct_fail l$, "error [" + Left$(m$, 80) + "] wanted [" + w$ + "]"
  Else
    ct_ok l$
  EndIf
End Sub

Sub ct_noerr(l$)
  Local Integer e = MM.Errno
  Local String m$ = MM.ErrMsg$
  On Error Clear
  If e = 0 Then
    ct_ok l$
  Else
    ct_fail l$, "error [" + Left$(m$, 80) + "]"
  EndIf
End Sub

' 1 if every pin named (as "GP0,GP1") is one the station's profile says is free
' what MM.INFO(PIN n) says of a pin in mode m$ (OFF, DIN, DOUT, AIN ...): a PicoMite names the mode, a CMM2 says
' only "Unused" or "In Use"
Function ct_pinstate$(m$)
  ct_pinstate$ = m$
  If ct_family$ = "cmm2" Then ct_pinstate$ = Choice(m$ = "OFF", "Unused", "In Use")
End Function

Function ct_free%(want$)
  Local Integer k = 1
  Local String p$ = Field$(want$, 1, ",")
  ct_free% = 1
  Do While p$ <> ""
    If Instr("," + ct_pins$ + ",", "," + UCase$(p$) + ",") = 0 Then ct_free% = 0
    k = k + 1
    p$ = Field$(want$, k, ",")
  Loop
End Function

Sub ct_end
  If ct_family$ = "cmm2" Then
    On Error Skip
    Kill "ct_run.arg"
    On Error Clear
  EndIf
  Print "#CT END " + ct_name$ + " pass=" + Str$(ct_np) + " fail=" + Str$(ct_nf) + " skip=" + Str$(ct_ns)
End Sub
