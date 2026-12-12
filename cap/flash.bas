' REQ: FILE FLASHFREE CMD:FLASH
' DIALECT: any
' COVERS: FLASH FLASH-SAVE FLASH-ERASE FLASH-CHAIN FLASH-LIST MM.INFO(-FLASH
' Uses flash slot 1: only where the station's profile says the slots may be overwritten (FLASHFREE). The runner
' saves this program to the slot (FLASH SAVE is a prompt command); the program then chains to its copy there, so
' it runs twice: a file in the test folder says which pass this is.
' A CMM2 has no LOAD for a program: the runner runs this one first with "load" in that file, which only ends, to
' have it in memory for FLASH SAVE. Its FLASH LIST writes to the console only, so the runner looks for a line of it.
' PRE picomite: LOAD "@CTDIR@/flash.bas"
' PRE cmm2: OPEN "@CTDIR@/flash.stage" FOR OUTPUT AS #1 : PRINT #1, "load" : CLOSE #1
' PRE cmm2: RUN "@CTDIR@/flash.bas"
' PRE: FLASH ERASE 1
' PRE: FLASH SAVE 1
' POST: FLASH ERASE 1
' FIND list:|CT_BEGIN "flash"|
If MM.Info(EXISTS FILE "@CTDIR@/flash.stage") Then GoTo staged
Option Explicit
ct_begin "flash"
Dim Integer n, found
Dim String s$

ct_eq_i "a program run from a file is not from a flash slot", MM.Info(FLASH), 0
If ct_family$ = "cmm2" Then
  Print "#CT OUT list"
  Flash List 1, All
Else
  Open ct_dir$ + "/flash.lst" For Output As #1
  Flash List #1, 1, All
  Close #1
  Open ct_dir$ + "/flash.lst" For Input As #1
  Do While Not Eof(#1)
    Line Input #1, s$
    If Instr(s$, "ct_begin") > 0 Then found = 1
  Loop
  Close #1
  Kill ct_dir$ + "/flash.lst"
  ct_eq_i "flash list of the slot shows the program saved there", found, 1
EndIf

n = 77
Open ct_dir$ + "/flash.stage" For Output As #1
Print #1, "second pass"
Close #1
Flash Chain 1
ct_fail "flash chain does not come back", "it did"
ct_end
End

staged:
Open "@CTDIR@/flash.stage" For Input As #1
Line Input #1, s$
Close #1
Kill "@CTDIR@/flash.stage"
If s$ = "load" Then End
ct_eq_i "flash chain keeps the variables", n, 77
ct_eq_i "MM.INFO(FLASH) is the slot the program runs from", MM.Info(FLASH), 1
ct_end
End
