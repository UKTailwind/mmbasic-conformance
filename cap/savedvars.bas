' REQ: VARSFREE
' DIALECT: any
' COVERS: VAR VAR-SAVE VAR-RESTORE VAR-CLEAR
' Uses the saved-variable area: only run where the station's profile says nothing is kept there (VARSFREE).
Option Explicit
ct_begin "savedvars"
Dim Integer sv_i = 123, sv_a(3) = (1, 2, 3, 4)
Dim Float sv_f = 4.5
Dim String sv_s$ = "saved"

Var Save sv_i, sv_f, sv_s$, sv_a()
sv_i = 0 : sv_f = 0 : sv_s$ = "" : sv_a(2) = 0
Var Restore
ct_eq_i "var restore: an integer", sv_i, 123
ct_eq_f "var restore: a float", sv_f, 4.5, 0
ct_eq_s "var restore: a string", sv_s$, "saved"
ct_eq_i "var restore: an array", sv_a(2), 3
sv_i = 7
Var Save sv_i
sv_i = 0
Var Restore
ct_eq_i "var save again replaces the value", sv_i, 7
Var Clear
sv_i = 55 : sv_s$ = "changed"
Var Restore
ct_eq_i "after var clear, restore changes nothing", sv_i, 55
ct_eq_s "after var clear, restore changes nothing (string)", sv_s$, "changed"
ct_end
End
