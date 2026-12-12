' REQ: FILE FLASHFREE CMD:LIBRARY
' DIALECT: any
' COVERS: LIBRARY LIBRARY-SAVE LIBRARY-DELETE LIBRARY-LIST LIBRARY-LOAD
' Replaces the library: only where the station's profile says it may be overwritten (FLASHFREE). The runner puts
' libpart.bas in the library before the module runs, and deletes the library afterwards: on a PicoMite with LOAD
' and LIBRARY SAVE, on a CMM2 (no LOAD for a program) with LIBRARY LOAD. A CMM2's LIBRARY LIST ALL writes to the
' console only, so the runner reads its first line.
' AUX: libpart.bas
' PRE: LIBRARY DELETE
' PRE picomite: LOAD "@CTDIR@/libpart.bas"
' PRE picomite: LIBRARY SAVE
' PRE picomite: OPEN "@CTDIR@/library.lst" FOR OUTPUT AS #1 : LIBRARY LIST ALL #1 : CLOSE #1
' PRE cmm2: LIBRARY LOAD "@CTDIR@/libpart.bas"
' POST: LIBRARY DELETE
' EXPECT list:|Function LIBTWICE%(V%)|
Option Explicit
ct_begin "library"
Dim Integer n, found
Dim String s$

On Error Skip
n = LibTwice%(21)
ct_noerr "a function in the library can be called"
ct_eq_i "and returns its value", n, 42
On Error Skip
LibGreet s$
ct_noerr "a sub in the library can be called"
ct_eq_s "and changes its argument", s$, "from the library"
ct_eq_i "a function in the program can call one in the library", four%(), 4

If ct_family$ = "cmm2" Then
  Print "#CT OUT list"
  Library List All
Else
  ' the runner listed the library to a file at the prompt (LIBRARY LIST was refused inside a program)
  Open ct_dir$ + "/library.lst" For Input As #1
  Do While Not Eof(#1)
    Line Input #1, s$
    If Instr(LCase$(s$), "libtwice") > 0 Then found = 1
  Loop
  Close #1
  Kill ct_dir$ + "/library.lst"
  ct_eq_i "library list shows what is in the library", found, 1
EndIf

ct_end
End

Function four%()
  four% = LibTwice%(2)
End Function
