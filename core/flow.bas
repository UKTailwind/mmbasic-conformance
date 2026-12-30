' REQ: none
' DIALECT: any
' COVERS: CASE-ELSE END-IF ELSE-IF END-SELECT EXIT-DO EXIT-FOR WHILE UNTIL TO STEP THEN
' COVERS: IF ELSE ELSEIF ENDIF SELECT-CASE CASE FOR NEXT DO LOOP EXIT CONTINUE GOTO GOSUB RETURN ON
Option Explicit
ct_begin "flow"
Dim Integer i, j, k, n, a, b
Dim Float x
Dim String s$

' --- IF
n = 0
If 1 Then n = 1
ct_eq_i "single line if", n, 1
If 0 Then n = 2 Else n = 3
ct_eq_i "single line if else", n, 3
a = 0 : b = 0
If 0 Then a = 1 : b = 1
ct_eq_i "a false if skips the whole line", a + b, 0
If 5 > 3 Then
  n = 10
ElseIf 5 > 2 Then
  n = 20
Else
  n = 30
EndIf
ct_eq_i "block if takes the first true branch", n, 10
If 5 < 3 Then
  n = 10
ElseIf 5 > 2 Then
  n = 20
Else
  n = 30
End If
ct_eq_i "elseif branch, End If spelling", n, 20
If 5 < 3 Then
  n = 10
Else If 5 < 2 Then
  n = 20
Else
  n = 30
EndIf
ct_eq_i "else branch, Else If spelling", n, 30
n = 0
If 1 Then
  If 0 Then
    n = 1
  Else
    If 1 Then n = 2
  EndIf
EndIf
ct_eq_i "nested if", n, 2

' --- SELECT CASE
ct_eq_s "case single value", pick$(1), "one"
ct_eq_s "case list", pick$(3), "two or three"
ct_eq_s "case range", pick$(7), "five to nine"
ct_eq_s "case is", pick$(50), "big"
ct_eq_s "case else", pick$(-4), "other"
s$ = "dog"
Select Case s$
  Case "cat"
    n = 1
  Case "dog", "wolf"
    n = 2
  Case Else
    n = 3
End Select
ct_eq_i "case on strings", n, 2

' --- FOR
n = 0
For i = 1 To 10 : n = n + i : Next i
ct_eq_i "for sums 1 to 10", n, 55
ct_eq_i "for variable after the loop", i, 11
n = 0
For i = 10 To 1 Step -3 : n = n + 1 : Next i
ct_eq_i "for negative step count", n, 4
n = 0
For i = 5 To 1 : n = n + 1 : Next i
ct_eq_i "for with nothing to do runs no times", n, 0
n = 0
For x = 0 To 1 Step 0.25 : n = n + 1 : Next x
ct_eq_i "for float step count", n, 5
n = 0
For i = 1 To 3
  For j = 1 To 4
    n = n + 1
  Next j
Next i
ct_eq_i "nested for", n, 12
n = 0
For i = 1 To 10
  If i = 4 Then Exit For
  n = n + 1
Next i
ct_eq_i "exit for", n, 3
n = 0
For i = 1 To 10
  If i Mod 2 Then Continue For
  n = n + 1
Next i
ct_eq_i "continue for", n, 5
n = 0
For i = 1 To 2 : For j = 1 To 2 : For k = 1 To 2 : For a = 1 To 2 : For b = 1 To 2
  n = n + 1
Next b : Next a : Next k : Next j : Next i
ct_eq_i "five nested for loops", n, 32

' --- DO
n = 0 : i = 0
Do While i < 5 : i = i + 1 : n = n + i : Loop
ct_eq_i "do while", n, 15
n = 0 : i = 10
Do While i < 5 : n = n + 1 : Loop
ct_eq_i "do while false runs no times", n, 0
n = 0 : i = 0
Do : i = i + 1 : n = n + 1 : Loop Until i >= 3
ct_eq_i "loop until", n, 3
n = 0 : i = 0
Do : i = i + 1 : n = n + 1 : Loop While i < 4
ct_eq_i "loop while", n, 4
n = 0 : i = 0
Do Until i = 6 : i = i + 2 : n = n + 1 : Loop
ct_eq_i "do until", n, 3
n = 0
Do
  n = n + 1
  If n = 7 Then Exit Do
Loop
ct_eq_i "exit do", n, 7
n = 0 : i = 0
Do While i < 6
  i = i + 1
  If i < 4 Then Continue Do
  n = n + 1
Loop
ct_eq_i "continue do", n, 3

' --- GOTO GOSUB ON
n = 0
GoTo skipover
n = 99
skipover:
ct_eq_i "goto a label", n, 0
n = 1
GoSub addten
GoSub addten
ct_eq_i "gosub and return", n, 21
n = 0
On 2 GoTo ona, onb, onc
ona: n = n + 1
onb: n = n + 10
onc: n = n + 100
ct_eq_i "on n goto", n, 110
n = 0
On 3 GoSub ga, gb, gc
ct_eq_i "on n gosub", n, 3
' --- a FOR left by a GOTO after its variable was erased starts afresh: its NEXT found the ended loop as well (30 Dec 2026)
Dim Integer again
n = 0
restart:
again = again + 1
Dim Integer lv
For lv = 1 To 2
  For k = 1 To 2
    If again < 40 Then
      Erase lv
      GoTo restart
    EndIf
    n = n + 1
  Next k
Next lv
ct_eq_i "a loop started again after its variable was erased", again * 100 + n * 10 + lv, 4043

' --- the same FOR started again with another element for its counter, before its NEXT (30 Dec 2026: the first ran on)
Dim Integer el(2)
n = 0 : k = 0
elagain:
For el(k) = 1 To 2
  If k = 0 Then k = 1 : GoTo elagain
  n = n + 1
Next el(k)
ct_eq_i "a loop started again with another counter", n * 100 + el(0) * 10 + el(1), 213
' --- two FORs that share one NEXT, the first one's variable erased
Dim Integer sh
n = 0
For sh = 1 To 2
Erase sh : Dim Integer sh
For sh = 1 To 3
  n = n + sh
Next sh
ct_eq_i "a loop inside one that ended with its variable", n * 10 + sh, 64
' --- a FOR whose limit is an error that is skipped is no loop: a NEXT ran it, and EXIT FOR left it
n = 0
For i = 1 To 3
  For j = 1 To 2 : n = n + 1 : Next j
  On Error Skip
  For k = 1 To Asc(5)
  If i = 2 Then Exit For
Next i
ct_eq_i "exit for after a for that failed", i * 10 + n, 24

GoTo done

addten:
  n = n + 10
Return
ga: n = 1 : Return
gb: n = 2 : Return
gc: n = 3 : Return

done:
ct_end
End

Function pick$(v%)
  Select Case v%
    Case 1
      pick$ = "one"
    Case 2, 3
      pick$ = "two or three"
    Case 5 To 9
      pick$ = "five to nine"
    Case Is > 20
      pick$ = "big"
    Case Else
      pick$ = "other"
  End Select
End Function
