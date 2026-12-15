' REQ: FILE
' DIALECT: any
' COVERS: LIST-ALL LIST-PINS OPTION-LIST LIBRARY-LIST FLASH-LIST FILES
' LIST ALL #n, LIST PINS #n, OPTION LIST #n, LIBRARY LIST ALL #n, FLASH LIST #n and FILES #n send what they list to
' the file open as #n, as PRINT #n does; the console has its output back after each (these lines would go to the
' file if it had not), and a program goes on after LIST ALL #n. A CMM2's FILES is the prompt's only.
Option Explicit
ct_begin "listto"
Dim Integer n, i, pins
Dim String s$, f$, src$, l$(8)
f$ = ct_dir$ + "/listto.txt"
src$ = ct_dir$ + "/listsrc.bas"

' --- LIST ALL #n, file$: the file as it is, its tabs and blank line included
Open src$ For Output As #1
Print #1, "' a line"
Print #1, Chr$(9) + "x = 1" + Chr$(9) + "' tabs"
Print #1, ""
Print #1, "Print x"
Close #1
Open f$ For Output As #1
List All #1, src$
Print #1, "after"
Close #1
' read as bytes: LINE INPUT makes spaces of tabs
Open src$ For Input As #1
s$ = Input$(255, #1)
Close #1
Open f$ For Input As #1
l$(1) = Input$(255, #1)
Close #1
ct_true "list all #n, file$: the file's tabs kept", Instr(l$(1), Chr$(9) + "x = 1" + Chr$(9)) > 0
ct_eq_s "list all #n, file$: the file as it is, then what print #n added", l$(1), s$ + "after" + Chr$(13) + Chr$(10)

' --- an error in a listing sent to #n: the console has the output back
Open f$ For Output As #1
On Error Skip
List All #1, ct_dir$ + "/nosuch.bas"
ct_err "list all #n of a file that is not there", ""
Close #1
On Error Skip
Option List #9
ct_err "option list to a file number not open", "not open"

' --- OPTION LIST #n
Open f$ For Output As #1
Option List #1
Close #1
s$ = ""
Open f$ For Input As #1
Do While Not Eof(#1)
  Line Input #1, l$(0)
  s$ = s$ + l$(0) + "|"
  If Len(s$) > 200 Then Exit Do
Loop
Close #1
ct_true "option list #n: the version line in the file", Instr(s$, "MMBasic") > 0

' --- LIST PINS #n: a line for each pin, not paged
Open f$ For Output As #1
List Pins #1
Close #1
n = 0 : pins = 0 : i = 0
Open f$ For Input As #1
Do While Not Eof(#1)
  Line Input #1, s$
  n = n + 1
  If Instr(s$, "GP") > 0 Then pins = pins + 1
  If Instr(UCase$(s$), "PRESS ANY KEY") > 0 Then i = 1
Loop
Close #1
ct_true "list pins #n: a line for each pin", n >= 20 And pins >= 20
ct_eq_i "list pins #n: no pause", i, 0

' --- LIBRARY LIST ALL #n and FLASH LIST #n
Open f$ For Output As #1
On Error Skip
Library List All #1
ct_noerr "library list all #n"
Close #1
Open f$ For Output As #1
Flash List #1
Close #1
s$ = ""
Open f$ For Input As #1
Do While Not Eof(#1)
  Line Input #1, l$(0)
  s$ = s$ + l$(0) + "|"
  If Len(s$) > 200 Then Exit Do
Loop
Close #1
ct_true "flash list #n: slot 1 in the file", Instr(s$, "Slot 1") > 0

' --- FILES #n
Open f$ For Output As #1
If ct_family$ = "cmm2" Then
  On Error Skip
  Files #1, src$
  ct_err "files #n in a program (the prompt's on a CMM2)", "program"
  Close #1
Else
  Files #1, src$
  Close #1
  s$ = ""
  Open f$ For Input As #1
  Do While Not Eof(#1)
    Line Input #1, l$(0)
    s$ = s$ + l$(0) + "|"
    If Len(s$) > 200 Then Exit Do
  Loop
  Close #1
  ct_true "files #n: the file listed", Instr(LCase$(s$), "listsrc.bas") > 0
EndIf

Kill f$
Kill src$
ct_end
