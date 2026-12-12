' COVERS: PRINT IF THEN ELSE ENDIF SUB END-SUB FUNCTION END-FUNCTION DIM OPTION END ERROR ON
' k00: the kernel. What preamble.bas relies on, shown by printing fixed text that the runner compares with
' k00.expected. This is the one golden-compared program in the suite: it uses no assert routine, because it is the
' test of what the assert routines are made of. Every line it prints starts with K.
Option Explicit
Dim Integer a, n
Dim Float f
Dim String s$, t$

Print "K01 print"
a = 5
If a = 5 Then Print "K02 integer equal" Else Print "K02 BAD"
If a <> 6 Then Print "K03 integer not equal" Else Print "K03 BAD"
s$ = "ab" + "cd"
If s$ = "abcd" Then Print "K04 string concat and equal" Else Print "K04 BAD"
If s$ <> "abce" Then Print "K05 string not equal" Else Print "K05 BAD"
Print "K06 str " + Str$(42) + " " + Str$(-7)
f = 1.5
If f > 1.4 And f < 1.6 Then Print "K07 float compare" Else Print "K07 BAD"
If Abs(f - 1.5) <= 0.001 Then Print "K08 abs" Else Print "K08 BAD"
ksub "K09 sub with a string argument"
If ksq%(3) = 9 Then Print "K10 function" Else Print "K10 BAD"
n = 0
n = n + 1 : n = n + 1
If n = 2 Then Print "K11 colon separates statements" Else Print "K11 BAD"
If Left$("hello", 2) = "he" Then Print "K12 left" Else Print "K12 BAD"
If Len("hello") = 5 Then Print "K13 len" Else Print "K13 BAD"
If Instr("hello world", "wor") = 7 Then Print "K14 instr" Else Print "K14 BAD"
On Error Skip
Error "kernel"
If MM.Errno <> 0 Then Print "K15 error skipped, errno set" Else Print "K15 BAD"
t$ = MM.ErrMsg$
If Instr(t$, "kernel") > 0 Then Print "K16 errmsg" Else Print "K16 BAD " + t$
On Error Clear
If MM.Errno = 0 Then Print "K17 error cleared" Else Print "K17 BAD"
kglobal
If kg = 11 Then Print "K18 dim in a sub is global" Else Print "K18 BAD"
If 1 Then
  Print "K19 block if"
Else
  Print "K19 BAD"
EndIf
Print "K20 end"
End

Sub ksub(m$)
  Print m$
End Sub

Function ksq%(x%)
  ksq% = x% * x%
End Function

Sub kglobal
  Dim Integer kg = 11
End Sub
