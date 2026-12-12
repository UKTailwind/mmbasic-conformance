' AUXILIARY: the second half of program.bas, reached by CHAIN. It declares nothing: every variable it uses,
' the assert routines' counters included, must have come across.
ct_eq_i "CHAIN keeps an integer", keep, 1234
ct_eq_f "CHAIN keeps a float", keepf, 2.5, 0
ct_eq_s "CHAIN keeps a string", keeps$, "kept"
ct_eq_i "CHAIN keeps an array", keepa(0) + keepa(3), 50
ct_eq_s "CHAIN passes its command line", MM.CmdLine$, "chained arg"
ct_true "MM.INFO(CURRENT) is the chained program", Instr(LCase$(MM.Info(CURRENT)), "program2.bas") > 0
ct_end
End
