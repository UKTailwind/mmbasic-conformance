' REQ: CMD:/*
' DIALECT: picomite
' COVERS: /* */
Option Explicit
ct_begin "comments"
Dim Integer n
n = 1
/* n = 97
   n = 96
   this is not basic at all
*/
ct_eq_i "a block comment is skipped", n, 1
/*
n = 95
*/ n = 94
ct_eq_i "what follows */ on its line is a comment too", n, 1
n = 2
ct_eq_i "statements after it run", n, 2
ct_end
End
