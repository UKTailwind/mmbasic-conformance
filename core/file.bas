' REQ: FILE
' DIALECT: any
' COVERS: OPEN CLOSE PRINT INPUT LINE-INPUT INPUT$( EOF( LOC( LOF( SEEK FLUSH KILL MM.INFO(EXISTS-FILE) MM.INFO(FILESIZE)
' Everything is made in <test folder>/file and removed at the end. No other module's files are used.
Option Explicit
ct_begin "file"
Dim Integer i, n, a, b
Dim Float x
Dim String s$, t$, d$, f$, g$

d$ = ct_dir$ + "/file"
On Error Skip
MkDir d$
On Error Clear
f$ = d$ + "/t1.txt"
g$ = d$ + "/t2.bin"
On Error Skip
Kill f$
On Error Skip
Kill g$
On Error Clear

' --- OUTPUT, then INPUT
Open f$ For Output As #1
Print #1, "line one"
Print #1, 123
Print #1, "a"; "b"; "c"
Print #1, 4.5, "x"
Close #1
ct_eq_i "the file exists", MM.Info(EXISTS FILE f$), 1
ct_eq_i "a file that is not there", MM.Info(EXISTS FILE d$ + "/nothing.txt"), 0
Open f$ For Input As #1
ct_eq_i "eof is false at the start", Eof(#1), 0
Line Input #1, s$
ct_eq_s "line input reads the first line", s$, "line one"
Line Input #1, s$
ct_eq_i "a number printed to a file reads back", Val(s$), 123
Line Input #1, s$
ct_eq_s "semicolons join with nothing between", s$, "abc"
Line Input #1, s$
ct_true "a comma tabs to the next zone", Left$(s$, 4) = " 4.5" And Right$(s$, 1) = "x" And Len(s$) > 5
ct_true "eof is true at the end", Eof(#1) <> 0
Close #1

' --- LOF and the line ending
Open f$ For Output As #1
Print #1, "12345"
Close #1
Open f$ For Input As #1
ct_eq_i "lof: five characters and CR LF", Lof(#1), 7
Close #1
ct_eq_i "MM.INFO(FILESIZE)", MM.Info(FILESIZE f$), 7
Open f$ For Output As #1
Print #1, "12345";
Close #1
ct_eq_i "a trailing semicolon writes no line ending", MM.Info(FILESIZE f$), 5

' --- APPEND
Open f$ For Append As #1
Print #1, "678";
Close #1
Open f$ For Input As #1
s$ = Input$(20, #1)
Close #1
ct_eq_s "append adds to the end", s$, "12345678"
' (at the end of the file, a string function or a join inside the count: its string came back on the CMM2, until 30 Dec 2026)
Open f$ For Input As #1
s$ = "abc"
ct_eq_s "input$ with a join in the count", Input$(Len(s$ + "defgh"), #1), "12345678"
ct_eq_s "input$ at the end of the file", Input$(5, #1), ""
ct_eq_s "input$ at the end of the file, a join in the count", Input$(Len(s$ + "de"), #1), ""
Close #1
Open f$ For Output As #1
Print #1, "new";
Close #1
ct_eq_i "output replaces the file", MM.Info(FILESIZE f$), 3

' --- INPUT #
Open f$ For Output As #1
Print #1, "10, 20, hello"
Print #1, "3.25"
Close #1
Open f$ For Input As #1
Input #1, a, b, s$
Input #1, x
Close #1
ct_eq_i "input # reads numbers", a + b, 30
ct_eq_s "input # reads a string", s$, "hello"
ct_eq_f "input # reads a float", x, 3.25, 1e-12

' --- every byte value, and INPUT$
Open g$ For Output As #2
For i = 0 To 255
  Print #2, Chr$(i);
Next i
Close #2
ct_eq_i "256 bytes written", MM.Info(FILESIZE g$), 256
Open g$ For Input As #2
s$ = Input$(128, #2)
t$ = Input$(200, #2)
ct_eq_i "input$ reads what was asked", Len(s$), 128
ct_eq_i "input$ stops at the end of the file", Len(t$), 128
n = 0
For i = 1 To 128
  If Asc(Mid$(s$, i, 1)) <> i - 1 Then n = n + 1
  If Asc(Mid$(t$, i, 1)) <> i + 127 Then n = n + 1
Next i
ct_eq_i "every byte value reads back", n, 0
ct_eq_s "input$ at the end gives nothing", Input$(10, #2), ""
ct_true "eof after reading everything", Eof(#2) <> 0
Close #2

' --- RANDOM, SEEK, LOC
Open g$ For Random As #3
ct_eq_i "lof of a file opened for random", Lof(#3), 256
Seek #3, 101
ct_eq_i "loc after seek", Loc(#3), 101
s$ = Input$(1, #3)
ct_eq_i "the first byte is number 1: byte 101 holds 100", Asc(s$), 100
ct_eq_i "loc moves on after a read", Loc(#3), 102
Seek #3, 1
Print #3, "ZZ";
Seek #3, 1
ct_eq_s "write in place, read back", Input$(3, #3), "ZZ" + Chr$(2)
ct_eq_i "writing in place does not change the length", Lof(#3), 256
Seek #3, 257
Print #3, "end";
ct_eq_i "writing at the end extends the file", Lof(#3), 259
Flush #3
Close #3
ct_eq_i "the length after flush and close", MM.Info(FILESIZE g$), 259

' --- three files open together
Open d$ + "/a.txt" For Output As #1
Open d$ + "/b.txt" For Output As #2
Open d$ + "/c.txt" For Output As #3
Print #1, "A" : Print #2, "B" : Print #3, "C"
Close #1, #2, #3
Open d$ + "/a.txt" For Input As #1
Open d$ + "/b.txt" For Input As #2
Open d$ + "/c.txt" For Input As #3
Line Input #3, s$ : Line Input #1, t$
ct_eq_s "three files open at once", s$ + t$, "CA"
Close #1, #2, #3

' --- errors
On Error Skip
Open d$ + "/missing.txt" For Input As #1
ct_err "input from a file that is not there", ""
Open f$ For Input As #1
On Error Skip
Open g$ For Input As #1
ct_err "a file number already in use", ""
Close #1
On Error Skip
Line Input #1, s$
ct_err "reading a closed file number", ""
On Error Skip
Close #1
ct_err "closing a file number that is not open", ""

' --- a long line
Open f$ For Output As #1
Print #1, String$(250, "q")
Close #1
Open f$ For Input As #1
Line Input #1, s$
Close #1
ct_eq_i "a 250 character line", Len(s$), 250

' --- tidy up
Kill f$
Kill g$
Kill d$ + "/a.txt"
Kill d$ + "/b.txt"
Kill d$ + "/c.txt"
ct_eq_i "kill removes the file", MM.Info(EXISTS FILE f$), 0
On Error Skip
Kill f$
ct_err "kill of a file that is not there", ""
RmDir d$
ct_eq_i "the module's folder is removed", MM.Info(EXISTS DIR d$), 0

ct_end
End
