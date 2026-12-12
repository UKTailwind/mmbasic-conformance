' REQ: none
' DIALECT: any
' COVERS: ' REM LET EXECUTE
Option Explicit
ct_begin "syntax"
Dim Integer n, a, total
Dim String s$

n = 1 ' a comment after a statement
ct_eq_i "a comment after a statement", n, 1
Rem n = 99
ct_eq_i "REM is a comment", n, 1
n = 2 : Rem n = 98
ct_eq_i "REM after a colon", n, 2
s$ = "it's" ' the quote inside the string is not a comment
ct_eq_s "an apostrophe inside a string", s$, "it's"
s$ = "a:b" : n = 3
ct_eq_s "a colon inside a string", s$, "a:b"
ct_eq_i "the statement after it", n, 3

Let a = 5
ct_eq_i "LET", a, 5
Let s$ = "let" + "ter"
ct_eq_s "LET with a string", s$, "letter"

iF a = 5 tHeN n = 7 eLsE n = 8
ct_eq_i "keywords in any case", n, 7
N = 11
ct_eq_i "variables in any case", n, 11
n   =   2   *   (  3   +   4  )
ct_eq_i "spaces do not matter", n, 14
n=2*(3+4)+1
ct_eq_i "nor does their absence", n, 15

total = 1 + 2 + 3 + 4 + 5 + 6 + 7 + 8 + 9 + 10 + 11 + 12 + 13 + 14 + 15 + 16 + 17 + 18 + 19 + 20 + 21 + 22 + 23 + 24 + 25 + 26 + 27 + 28 + 29 + 30 + 31 + 32 + 33 + 34 + 35 + 36 + 37 + 38 + 39 + 40
ct_eq_i "a long line", total, 820

Execute "n = 42"
ct_eq_i "EXECUTE of an assignment", n, 42
s$ = "bump 8"
Execute s$
ct_eq_i "EXECUTE of a sub call from a variable", n, 50
On Error Skip
Execute "this is not basic"
ct_err "EXECUTE of nonsense is an error", ""

ct_end
End

Sub bump(v%)
  n = n + v%
End Sub
