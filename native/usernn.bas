' REQ: LOADER FILE SD PSRAM
' DIALECT: picomite
' COVERS: USER USER(
' TIME: 120
' nn.mod as a USER module on the PicoMite (PicoMite main bf41969, apps/nn): TinyMaix's INT8 models run on pictures
' given as arrays, the outputs compared with the PC's to the bit (apps/nn/ref/nnref.c ran the same models on the same
' bytes). Its files are those apps/nn/make.py --ref writes (out/nn.mod, out/models), on the SD card in B:/nn: the
' runner does not send them (about a megabyte), so the module skips and names what is missing. The PicoMite's loader
' has no picture services, so RUN SCREEN and RUN PICTURE are refused there: that is checked. The module's heap is in
' the PSRAM. The CMM2's NN command is native/nn.bas.
Option Explicit
Option Base 0
ct_begin "usernn"
Dim Integer w, h, c, n, nmiss, k
Dim Float t
Dim String D$ = "B:/nn/models/", m$, pic$, last$, missing$

' --- the files, a name at a time
' (a card shared with a CMM2 has that machine's module as nn.mod, and the PicoMite's beside it as nn_picomite.mod)
Dim String u$ = "B:/nn/nn"
If MM.Info(EXISTS FILE "B:/nn/nn_picomite.mod") Then u$ = "B:/nn/nn_picomite"
nn_need u$ + ".mod"
Restore pics
Do
  Read m$, pic$
  If m$ = "" Then Exit Do
  If m$ <> last$ Then nn_need D$ + m$ + ".tmdl"
  last$ = m$
  nn_need D$ + m$ + "_" + pic$ + ".raw"
  nn_need D$ + m$ + "_" + pic$ + ".ref"
Loop
If nmiss > 0 Then
  ct_skip "the nn module's files are on the card", Str$(nmiss) + " not in B:/nn:" + missing$
  ct_end
  End
EndIf

' --- before a model
User Load u$
ct_noerr "user load of nn.mod"
Dim Float y0(9)
On Error Skip
User Run y0(), y0()
ct_err "user run before user model", "USER MODEL first"
On Error Skip
User Model ct_dir$ + "/usernn.bas"
ct_err "user model of a file that is not a model", "is not a TinyMaix model"

' --- every picture as an array: the outputs the PC's, to the bit
last$ = ""
Restore pics
Do
  Read m$, pic$
  If m$ = "" Then Exit Do
  If m$ <> last$ Then
    User Model D$ + m$ + ".tmdl"
    User Info w, h, c, n
    Print "#CT INFO " + m$ + ":"; w; " x"; h; " x"; c; ","; n; " outputs"
    If m$ = "mnist" Then ct_eq_i "user info of mnist: 28 x 28 x 1, 10 outputs", w * 1000000 + h * 10000 + c * 100 + n, 28280110
    last$ = m$
  EndIf
  Dim Float x(w * h * c - 1), y(n - 1), r(n - 1)
  User Read D$ + m$ + "_" + pic$ + ".raw", x(), BYTE
  Math Scale x(), 1 / 255, x()
  User Run x(), y()
  User Read D$ + m$ + "_" + pic$ + ".ref", r(), DOUBLE
  nn_same m$ + " " + pic$ + ": the PC's outputs, to the bit", y(), r()
  If m$ + pic$ = "vww960250" Then nn_answer "vww96 0250: no person", y(), 0
  If m$ + pic$ = "vww960389" Then nn_answer "vww96 0389: a person", y(), 1
  If m$ + pic$ = "vww962992" Then nn_answer "vww96 2992: a person", y(), 1
  If m$ = "mbnet128" Then nn_answer "mbnet128 tiger: ImageNet's 292, a tiger", y(), 292
  Erase x(), y(), r()
Loop

' --- the time, the model still MobileNet's
User Time t
Print "#CT INFO the last run (MobileNet, 128 x 128) took"; t; " ms"
ct_true "user time gives the network's time (more than 0)", t > 0
ct_true "user(time) is the same", Abs(User(TIME) - t) < 1e-9

' --- what the PicoMite refuses
User Info w, h, c, n
Dim Float bad(9), yo(n - 1)
On Error Skip
User Run bad(), yo()
ct_err "user run of an array the wrong size", "The model's input is"
On Error Skip
User Run Screen 0, 0, 128, 128, yo()
ct_err "user run screen: not on the PicoMite", "not on the PicoMite"
On Error Skip
User Run Picture "B:/nn/models/x.jpg", yo()
ct_err "user run picture: not on the PicoMite", "not on the PicoMite"

' --- USER FREE, USER CLOSE
User Free
On Error Skip
User Run bad(), yo()
ct_err "user free lets the model go", "USER MODEL first"
User Close
ct_noerr "user close"

ct_end
End

' a file the module needs: counted if it is not there, and named while the list has room
Sub nn_need(f$)
  If MM.Info(EXISTS FILE f$) = 0 Then
    nmiss = nmiss + 1
    If Len(missing$) < 120 Then missing$ = missing$ + " " + Mid$(f$, 7)
  EndIf
End Sub

' the outputs the same as the PC's, to the bit
Sub nn_same(l$, a!(), b!())
  Local Integer j, k
  For j = 0 To Bound(a!()) : k = k + (a!(j) <> b!(j)) : Next
  ct_eq_i l$, k, 0
End Sub

' the largest output's index (its value as information)
Sub nn_answer(l$, a!(), want%)
  Local Integer k
  Local Float m
  m = Math(MAX a!(), k)
  Print "#CT INFO " + l$ + ": p" + Str$(m, 1, 2)
  ct_eq_i l$, k, want%
End Sub

' the models and their pictures, as apps/nn/nn_models.bas has them
pics:
Data "mnist", "2", "cifar10", "20-7", "cifar10", "478-5", "cifar10", "51-8", "cifar10", "68-3", "cifar10", "75-2"
Data "cifar10", "94-4", "vww96", "0250", "vww96", "0384", "vww96", "0389", "vww96", "1111", "vww96", "1943"
Data "vww96", "2992", "mbnet128", "tiger", "", ""
