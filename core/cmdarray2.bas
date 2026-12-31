' REQ: FILE
' DIALECT: picomite
' COVERS: LET, LIST, DATA, FLAGS, RUN, HELP
' The names whose own syntax has an = after them or takes any text: DATA% = 5 and FLAGS%(1) = 5 were taken as DATA and
' FLAGS, with no error, and LET BOX(1) = 5 was listed without its LET, which is then the BOX command (31 December 2026).
' On the CMM2 these names stay the commands' own.
Option Explicit
ct_begin "cmdarray2"
Dim Integer n, i
Dim Float circle(2), case, help
Dim String s$, f$
' names whose own syntax has an = after them, or takes any text
Dim Integer data%(2), flags%(2), m = MM.Flags
Dim String run$(2)
data%(1) = 5 : flags%(1) = 6 : run$(1) = "r"
ct_eq_i "arrays called DATA% and FLAGS%", data%(1) * 10 + flags%(1), 56
ct_eq_s "and RUN$", run$(1), "r"
ct_eq_i "FLAGS itself is not changed", MM.Flags, m
FLAGS = m + 1 : i = MM.Flags : FLAGS = m
ct_eq_i "FLAGS = n is the command", i, m + 1
Read i, s$
ct_eq_s "DATA is still DATA", Str$(i) + s$, "42x=5"
Data 42, "x=5"
help = 6 ' (the rest of a HELP line is put in quotes)
ct_eq_f "a variable called HELP", help, 6, 0
' without the letter an array takes a LET, and the listing has to keep it
Let circle(1) = 3 : Let case = 4
Let i = 9
ct_eq_i "LET CIRCLE(1) = 3 and LET CASE = 4", circle(1) * 10 + case, 34
f$ = "zz_cmda.txt"
Open f$ For Output As #1
List All #1
Close #1
n = 0
Open f$ For Input As #1
Do While Not Eof(#1)
  Line Input #1, s$
  s$ = LCase$(s$)
  If Left$(s$, 4) = "let " Then
    If Instr(s$, "let circle(1)") And Instr(s$, "let case") Then n = n + 1
  EndIf
  If Left$(s$, 5) = "i = 9" Then n = n + 10
Loop
Close #1
Kill f$
ct_eq_i "the listing keeps those LETs, and leaves the others out", n, 11
ct_end
