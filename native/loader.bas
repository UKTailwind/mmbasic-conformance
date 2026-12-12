' REQ: LOADER FILE
' DIALECT: any
' COVERS: RUN
' TIME: 180
' The loader itself, with svctest.app (native/svctest.c, built by native/build.py): how a program is started, what
' it is given, how it ends, what is tidied up after it, and that a spoiled image is refused with its message.
' AUX: out/@CTFAMILY@/svctest.app out/@CTFAMILY@/svcreloc.app out/@CTFAMILY@/bad_api.app out/@CTFAMILY@/bad_crc.app
' AUX: out/@CTFAMILY@/bad_magic.app out/@CTFAMILY@/bad_short.app out/@CTFAMILY@/bad_long.app
' ANSWER appkey: k\
' ANSWER brk: \x03\
' EXPECT exit3:|svctest.app ended with code 3|
' EXPECT exit7:|svctest.app ended with code 7|
' EXPECT exit42:|svctest.app ended with code 42|
Option Explicit
ct_begin "loader"
Dim Integer n, keep = 1234, heap0, w0, h0, g1
Dim String s$, leak$, keeps$ = "kept"
Dim Integer res_p, res_f, res_s

On Error Skip
Kill "svctest.res"
On Error Clear

' --- a program runs and BASIC goes on with what it had
Open "loader.tmp" For Output As #3
Print #3, "before"
section "abi", 13
ct_eq_i "BASIC's variables are as they were", keep, 1234
ct_eq_s "its strings too", keeps$, "kept"
On Error Skip
Print #3, "after"
ct_noerr "a file BASIC had open is still open"
Close #3
Kill "loader.tmp"
' (a CMM2 G1 has no memory at the address programs are linked for: it lends its heap and always moves them)
g1 = ct_family$ = "cmm2" And Instr(MM.Device$, " G") = 0
ct_eq_i "the program was not moved: it loaded where it was linked (a G1 moves it)", moved%(), g1

' (the words as RUN itself passes them: on a CMM2 as they stand on the line)
If ct_family$ = "cmm2" Then
  On Error Skip
  Run "svctest.app", args one two three
Else
  On Error Skip
  Run "svctest.app", "args one two three"
EndIf
ct_noerr "svctest args runs"
lookup "args"
ct_true "svctest args: the words RUN passed arrive", res_f = 0 And res_p >= 5
section "console", 2
section "getc", 1

' --- the same program linked where nothing can be loaded: the loader must move it and apply its relocations
On Error Skip
Kill "svctest.res"
On Error Clear
ct_run "svcreloc.app", "abi"
ct_noerr "a program linked where it cannot be loaded runs"
ct_eq_i "it was moved", moved%(), 1
lookup "abi"
ct_true "and everything that needed relocating is right", res_f = 0 And res_p >= 13

' --- how a program ends: the loader prints a code that is not 0. (The code cannot be read from BASIC.)
Print "#CT OUT exit3"
ct_run "svctest.app", "exit r 3"
Print "#CT OUT exit7"
ct_run "svctest.app", "exit x 7"
Print "#CT OUT exit42"
ct_run "svctest.app", "exit l 42"
ct_ok "BASIC goes on after each way of ending"

' --- Ctrl-C taken by the program: the BASIC program that ran it goes on
section "break", 4
ct_ok "BASIC goes on after a Ctrl-C the program took"

' --- what a program leaves behind is tidied up. The program is run twice: the free heap after the second run
' must be what it was after the first (BASIC's own first use of a command can take a little memory once).
' (It also drives GP0 and leaves it driven, where the station's profile says that pin is free.)
w0 = MM.HRes : h0 = MM.VRes
If ct_free%("GP0") Then leak$ = "leak 0" Else leak$ = "leak"
section leak$, 1
ct_eq_i "the screen mode is put back: width", MM.HRes, w0
ct_eq_i "the screen mode is put back: height", MM.VRes, h0
If ct_free%("GP0") Then
  ct_eq_s "the pin it drove is unconfigured", MM.Info(PIN MM.Info(PINNO GP0)), ct_pinstate$("OFF")
Else
  ct_skip "the pin it drove is unconfigured", "the profile lists no free GP0"
EndIf
On Error Skip
Kill "svc_leak.tmp"
ct_noerr "the file it left open is closed (it can be removed)"
' The heap is read into a variable in a statement of its own: read inside an argument list it is lower by the
' string argument before it, which is alive at that moment.
heap0 = MM.Info(HEAP)
ct_run "svctest.app", leak$
On Error Skip
Kill "svc_leak.tmp"
On Error Clear
n = MM.Info(HEAP)
ct_eq_i "the blocks it took are given back: the heap is as after the first run", n, heap0

' --- images that must be refused, each with its message
ct_run "bad_magic.app", ""
ct_err "a file that is not an image", "Not a loadable program"
ct_run "bad_crc.app", ""
ct_err "an image with one byte changed", "The program file is damaged"
ct_run "bad_short.app", ""
ct_err "an image cut short", "The program file is damaged"
ct_run "bad_long.app", ""
ct_err "an image with padding after it", "The program file is damaged"
ct_run "bad_api.app", ""
ct_err "an image that needs a later services version", "Needs a newer firmware"
ct_run "no_such_file.app", ""
ct_err "an image that is not there", ""
n = MM.Info(HEAP)
ct_eq_i "after the refusals the heap is as it was", n, heap0

Kill "svctest.res"
ct_end
End

' run a section of svctest and check that it finished with nothing failed and at least so many checks
Sub section(a$, least%)
  Local String name$ = a$
  If Instr(a$, " ") > 0 Then name$ = Left$(a$, Instr(a$, " ") - 1)
  ct_run "svctest.app", a$
  If MM.Errno <> 0 Then
    ct_fail "svctest " + name$, "RUN gave [" + Left$(MM.ErrMsg$, 80) + "]"
    On Error Clear
    Exit Sub
  EndIf
  lookup name$
  If res_p < 0 Then
    ct_fail "svctest " + name$, "it did not finish"
  ElseIf res_f > 0 Or res_p < least% Then
    ct_fail "svctest " + name$, "pass=" + Str$(res_p) + " fail=" + Str$(res_f) + " wanted at least " + Str$(least%)
  Else
    ct_ok "svctest " + name$ + ": finished, nothing failed"
  EndIf
End Sub

' the last line for a section in svctest.res, into res_p, res_f, res_s (res_p = -1 if it is not there)
Sub lookup(name$)
  Local String l$
  Local Integer i
  res_p = -1 : res_f = 0 : res_s = 0
  On Error Skip
  Open "svctest.res" For Input As #9
  If MM.Errno <> 0 Then
    On Error Clear
    Exit Sub
  EndIf
  Do While Not Eof(#9)
    Line Input #9, l$
    If Left$(l$, Len(name$) + 1) = name$ + " " Then
      l$ = Mid$(l$, Len(name$) + 2)
      res_p = Val(l$)
      i = Instr(l$, " ")
      l$ = Mid$(l$, i + 1)
      res_f = Val(l$)
      i = Instr(l$, " ")
      res_s = Val(Mid$(l$, i + 1))
    EndIf
  Loop
  Close #9
End Sub

Function moved%()
  lookup "moved"
  moved% = res_p
End Function
