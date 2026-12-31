' REQ: none
' DIALECT: any
' COVERS: LET, DIM
' A variable called after a command is read as the variable where = follows it, an array too when it has its type letter:
' BOX%(1) = 5 was "Argument count" (31 December 2026). Without the letter it is the command, as IF (x) = y THEN must be.
Option Explicit
ct_begin "cmdarray"
Dim Integer box%(3), line%(3, 3), x
Dim Float print!(3), a!(3)
Dim String text$(9), if$(2), z$(2)
Dim Integer b%(3) = (0, 1, 2, 3)
box%(1) = 5 : BOX%( 2 ) = 6
ct_eq_i "an integer array called after a command", box%(1) * 10 + box%(2), 56
print!(1) = 2.5 : Print! (3) = 1.5
ct_eq_f "a floating point one", print!(1) + print!(3), 4, 0
if$(1) = "yes" : text$(3) = "t"
ct_eq_s "a string one", if$(1) + text$(3), "yest"
line%(1, 2) = 7 : line% (b%(2), (1 + 2)) = 8
ct_eq_i "two dimensions, and brackets in the index", line%(1, 2) * 10 + line%(2, 3), 78
text$(Len("(") + Instr(")(", "(")) = "a=b)"
ct_eq_s "a bracket in a string in the index", text$(3), "a=b)"
box%(Instr("a=b)", "=")) = 9 ' box%(1) = 1
ct_eq_i "an = in the index and in a comment", box%(2) * 10 + box%(1), 95
If 1 Then box%(1) = 1
If 0 Then box%(2) = 1 Else box%(2) = 2
ct_eq_i "after THEN and ELSE", box%(1) * 10 + box%(2), 12
Execute "box%(3)=4"
ct_eq_i "in EXECUTE", box%(3), 4
Inc box%(3) : setit box%()
ct_eq_i "changed by INC and in a SUB", box%(3) * 100 + box%(0), 577
ct_eq_i "a local one", own(4), 8
' the commands are still the commands
x = 0
If (b%(1)) = 1 Then x = 1
If b%(1) = 1 Then Inc x
ct_eq_i "IF (a) = b THEN", x, 2
Execute "Print (b%(1)) = 1, b%(2) = 1;"
Print
ct_true "PRINT (a) = b", 1
z$(1) = "q" : Mid$(z$(1), 1, 1) = "z"
ct_eq_s "MID$() = x", z$(1), "z"
On Error Skip
Execute "box%(1=5"
ct_true "an index that is not closed is an error", MM.Errno <> 0
On Error Clear
ct_end
End
Sub setit line%()
  line%(0) = 77
End Sub
Function own(n%) As Integer
  Local Integer line%(2)
  line%(1) = n% * 2
  own = line%(1)
End Function
