' REQ: FILE
' DIALECT: any
' COVERS: RUN CHAIN MM.CMDLINE$ MM.INFO(CURRENT) MM.INFO(PATH)
' ARGS: alpha 42
' AUX: program2.bas
Option Explicit
ct_begin "program"
Dim Integer keep = 1234
Dim Float keepf = 2.5
Dim String keeps$ = "kept"
Dim Integer keepa(3) = (10, 20, 30, 40)

ct_eq_s "RUN passes its command line", MM.CmdLine$, "alpha 42"
ct_true "MM.INFO(CURRENT) is this program", Instr(LCase$(MM.Info(CURRENT)), "program.bas") > 0
ct_true "MM.INFO(PATH) is its folder", Instr(LCase$(MM.Info(PATH)), LCase$(ct_dir$)) = 1

' the rest of the module is program2.bas: the variables and the counts go with it
Chain ct_dir$ + "/program2.bas", "chained arg"
ct_fail "CHAIN does not come back", "it did"
ct_end
End
