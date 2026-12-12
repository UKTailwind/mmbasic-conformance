' REQ: LOADER FILE CMD:USER
' DIALECT: any
' COVERS: USER USER(
' TIME: 120
' A USER module: native code kept beside the BASIC program, adding commands and functions that call the same
' services table. The module is the SDK's own example (tools/sdk/examples/user/modtest.c, built by
' native/build.py); its USER SVC prints PASS or FAIL for each service it tries, which the runner counts.
' PUT: out/@CTFAMILY@/modtest.mod -> @CTDIR@/modtest.mod
' TALLY: PASS FAIL
Option Explicit
ct_begin "usermod"
Dim Integer t0, t1
Dim String s$

On Error Skip
User Load "modtest"
ct_noerr "USER LOAD of a name with no extension, in the current directory"
On Error Skip
User Close
On Error Clear
On Error Skip
User Load "modtest.mod"
ct_noerr "USER LOAD with the extension, straight after one that failed"
On Error Skip
User Close
On Error Clear
On Error Skip
User Load ct_dir$ + "/modtest.mod"
ct_noerr "USER LOAD with a full path loads a module"
On Error Skip
User Svc
ct_noerr "a command of the module runs"
On Error Skip
t0 = User(MICROS)
ct_noerr "a function of the module runs"
Pause 20
t1 = User(MICROS)
ct_true "and returns a value from the services (microseconds that run)", t1 - t0 > 15000 And t1 - t0 < 60000
On Error Skip
s$ = User(FMT$ "%.2f", 3.14159)
ct_noerr "a function of the module that returns a string"
' (%f: loader/pmuser.h says the firmware's own printf, which a module is given, is not right for %e and %g)
ct_eq_s "formatted by the firmware's own printf", s$, "3.14"
' (USER LEAVE stopped a CMM2 dead until 11 December 2026: leave() from a module went back to where the last loadable
' program had been started. A CMM2 build from before that fix hangs here and needs a reset.)
On Error Skip
User Leave
ct_err "a module that tries to leave is stopped with an error", "cannot leave"
On Error Skip
User NoSuchCommand
ct_err "a command the module does not have", ""
On Error Skip
User Keep
ct_noerr "the module opens a file and keeps it open"
On Error Skip
User Close
ct_noerr "USER CLOSE unloads the module"
On Error Skip
Kill "A:/modtest.txt"
ct_noerr "which closed the file it had left open (it can be removed)"
On Error Skip
User Svc
ct_err "the module's commands are gone after USER CLOSE", ""

ct_end
End
