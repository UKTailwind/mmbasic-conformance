' REQ: FILE
' DIALECT: any
' COVERS: PRINT TAB( POS
' What PRINT writes is read back from a file, and from the console by the runner (the EXPECT lines below).
' EXPECT plain:|hello|
' EXPECT number:| 42|
' EXPECT negative:|-42|
' EXPECT joined:|a 1b-2|
' EXPECT tab:|ab       c|
' EXPECT twice:|onetwo|
' EXPECT pos:|abc 4|
Option Explicit
ct_begin "print"
Dim Integer i
Dim String s$, f$
f$ = ct_dir$ + "/print.txt"

Open f$ For Output As #1
Print #1, 5
Print #1, -5
Print #1, 1.5
Print #1, "a"; 5; "b"
Print #1, 1; 2; 3
Print #1, "no newline";
Print #1, " here"
Print #1, 100000000000
Print #1, 0.1 + 0.2
Print #1, 1e30
Print #1, 1.5e-10
Print #1, 2 ^ 0.5
Print #1, "a" "b" 1
Print #1,
Print #1, "last"
Close #1

Open f$ For Input As #1
ct_eq_s "a positive number has a space before it", nextline$(), " 5"
ct_eq_s "a negative number has its minus", nextline$(), "-5"
ct_eq_s "a fraction prints its digits", nextline$(), " 1.5"
ct_eq_s "a semicolon joins with nothing", nextline$(), "a 5b"
ct_eq_s "numbers joined by semicolons", nextline$(), " 1 2 3"
ct_eq_s "a semicolon at the end holds the line", nextline$(), "no newline here"
ct_eq_s "a large integer prints in full", nextline$(), " 100000000000"
ct_eq_s "0.1 + 0.2 prints as 0.3", nextline$(), " 0.3"
ct_eq_s "a large float prints in scientific form", nextline$(), " 1e+30"
ct_eq_s "a small float prints in scientific form", nextline$(), " 1.5e-10"
ct_eq_s "the square root of 2", Left$(nextline$(), 11), " 1.41421356"
ct_eq_s "a space separates like a semicolon", nextline$(), "ab 1"
ct_eq_s "print with nothing writes an empty line", nextline$(), ""
ct_eq_s "the last line", nextline$(), "last"
Close #1
Kill f$

' a comma writes one tab character. (Read with INPUT$: LINE INPUT expands a tab into spaces as it reads.)
Open f$ For Output As #1
Print #1, "x", "y";
Close #1
Open f$ For Input As #1
ct_eq_s "a comma writes a tab character", Input$(20, #1), "x" + Chr$(9) + "y"
Close #1
Kill f$

' --- the console: the runner compares the line after each marker with the EXPECT line of the same name
Print "#CT OUT plain"
Print "hello"
Print "#CT OUT number"
Print 42
Print "#CT OUT negative"
Print -42
Print "#CT OUT joined"
Print "a"; 1; "b"; -2
Print "#CT OUT tab"
Print "ab"; Tab(10); "c"
Print "#CT OUT twice"
Print "one";
Print "two"
Print "#CT OUT pos"
Print "abc"; Pos

ct_end
End

Function nextline$()
  Local String l$
  Line Input #1, l$
  nextline$ = l$
End Function
