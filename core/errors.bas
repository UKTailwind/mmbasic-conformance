' REQ: none
' DIALECT: any
' COVERS: ON-ERROR ERROR MM.ERRNO MM.ERRMSG$
Option Explicit
ct_begin "errors"
Dim Integer i, n, a(3)
Dim Float x
Dim String s$

' --- the state before any error
ct_eq_i "errno starts at 0", MM.Errno, 0
ct_eq_s "errmsg starts empty", MM.ErrMsg$, ""

' --- SKIP
On Error Skip
Error "first"
ct_true "skip: errno is set", MM.Errno <> 0
ct_eq_s "skip: errmsg is the ERROR text", MM.ErrMsg$, "first"
On Error Clear
ct_eq_i "clear: errno back to 0", MM.Errno, 0
ct_eq_s "clear: errmsg empty", MM.ErrMsg$, ""

n = 0
On Error Skip
n = 1
ct_eq_i "skip with no error runs the statement", n, 1
ct_eq_i "skip with no error leaves errno 0", MM.Errno, 0

n = 0
On Error Skip 2
Error "one"
n = n + 1
ct_eq_i "skip 2: the statement after the error ran", n, 1
ct_true "skip 2: errno set", MM.Errno <> 0
On Error Clear

On Error Skip 3
n = 10
i = 1 \ 0
n = n + 1
ct_eq_i "skip 3: carries on past an error in the middle", n, 11
ct_err "skip 3: the middle statement's error", "Divide by zero"

' --- a new SKIP clears the last error
On Error Skip
Error "old"
On Error Skip
n = 0
ct_eq_i "a new skip clears errno", MM.Errno, 0

' --- IGNORE
On Error Ignore
Error "a"
i = 1 \ 0
a(9) = 1
n = 77
On Error Abort
ct_eq_i "ignore: ran through three errors", n, 77
ct_true "ignore: errno is set by the last", MM.Errno <> 0
On Error Clear

' --- the errors of common mistakes are caught and named
On Error Skip
a(4) = 1
ct_err "array index out of bounds", "bound"
On Error Skip
x = Sqr(-4)
ct_err "square root of a negative", ""
On Error Skip
s$ = Left$("abc", -1)
ct_err "negative length", ""
On Error Skip
nosuchsub 1, 2
ct_err "an unknown sub", ""
On Error Skip
i = Val("12") + nosuchfun(3)
ct_err "an unknown function", ""
On Error Skip
Open ct_dir$ + "/no_such_file.xyz" For Input As #1
ct_err "opening a file that is not there", ""
On Error Skip
Print #5, "x"
ct_err "printing to a file that is not open", ""
On Error Skip
GoTo no_such_label
ct_err "goto an unknown label", ""
On Error Skip
Next i
ct_err "NEXT without FOR", ""
On Error Skip
Error "custom text 123"
ct_err "ERROR with its own text", "custom text 123"

' --- an error in a function called under SKIP
On Error Skip
i = bad%(1)
ct_err "an error inside a function", "inner"

' --- after everything, the program is still running normally
n = 0
For i = 1 To 5 : n = n + i : Next i
ct_eq_i "still running after the errors", n, 15

ct_end
End

Function bad%(v%)
  Error "inner"
  bad% = v%
End Function
