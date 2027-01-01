' REQ: CMD:NN LOADER DISPLAY
' DIALECT: cmm2
' COVERS: NN NN-OPEN NN-INFO NN-RUN NN-READ NN-TIME NN-CLOSE
' TIME: 180
' PUT: out/@CTFAMILY@/modtest.mod -> @CTDIR@/modtest.mod
' The NN command (CMM2 branch nn-math, docs/Neural_Net_Plan.md stage B, 12 December 2026): neural networks run by the
' module A:/nn/nn.mod, each kind of input (an array, a picture, the screen), the outputs compared with the PC's where
' the input is the same bytes and the answers where it is not. From the CMM2's apps/nn/nn_check.bas.
' Its files are not sent by the runner yet (the NN command is not merged): nn.mod, the models apps/nn/make.py --ref
' writes (A:/nn/models) and its pictures (A:/nn/pics) must be on the card, or the module skips and says what is
' missing. When nn-math is merged, PUT lines from the cmm2 tree take the place of that. The mode is put back.
Option Explicit
Option Base 0
ct_begin "nn"
Dim Integer w, h, c, n, h0, h1, nmiss
Dim Float t, tn
Dim String M$ = "A:/nn/models/", P$ = "A:/nn/pics/", mode$, missing$
' the files, a name at a time (a string of them all is past MMBasic's 255 characters)
nn_need "A:/nn/nn.mod"
nn_need M$ + "mnist.tmdl" : nn_need M$ + "mnist_2.raw" : nn_need M$ + "mnist_2.ref"
nn_need M$ + "mbnet128.tmdl" : nn_need M$ + "mbnet128_tiger.raw" : nn_need M$ + "mbnet128_tiger.ref"
nn_need M$ + "vww96.tmdl"
nn_need P$ + "mnist2.png" : nn_need P$ + "tiger128.png" : nn_need P$ + "tiger224.jpg" : nn_need P$ + "tiger1k.jpg"
nn_need P$ + "vww0389.jpg" : nn_need P$ + "vww2992.jpg" : nn_need P$ + "vww0250.jpg"
If nmiss > 0 Then
  ct_skip "the NN module's files are on the card", Str$(nmiss) + " of 15 not in A:/nn:" + missing$
  ct_end
  End
EndIf
mode$ = Str$(MM.Info(MODE))                 ' "1.8": mode 1, 8 bits a pixel

' --- before NN OPEN
Dim Float y0(9)
On Error Skip
NN RUN y0(), y0()
ct_err "nn run before nn open", "NN OPEN first"
On Error Skip
NN OPEN ct_dir$ + "/nn.bas"
ct_err "nn open of a file that is not a model", "is not a TinyMaix model"

' --- MNIST: an array, and a grey PNG of the same bytes
h0 = MM.Info(HEAP)
NN OPEN M$ + "mnist.tmdl"
Print "#CT INFO the module and MNIST take"; (h0 - MM.Info(HEAP)) \ 1024; " KB of the heap"
NN INFO w, h, c, n
ct_eq_i "nn info: 28 x 28 x 1, 10 outputs", w * 1000000 + h * 10000 + c * 100 + n, 28280110
Dim Float x1(w * h * c - 1), y1(n - 1), r1(n - 1)
NN READ M$ + "mnist_2.raw", x1(), BYTE
Math Scale x1(), 1 / 255, x1()
NN RUN x1(), y1()
NN READ M$ + "mnist_2.ref", r1(), DOUBLE
nn_same "mnist from an array: the PC's outputs", y1(), r1()
NN RUN PICTURE P$ + "mnist2.png", y1()
nn_same "mnist from a grey PNG of the same bytes: the PC's outputs", y1(), r1()

' --- MobileNet: a larger model, so the module is loaded again with more heap
h1 = MM.Info(HEAP)
NN OPEN M$ + "mbnet128.tmdl"
Print "#CT INFO the module loaded again for MobileNet takes"; (h1 - MM.Info(HEAP)) \ 1024; " KB more of the heap"
NN INFO w, h, c, n
Dim Float x2(w * h * c - 1), y2(n - 1), r2(n - 1)
NN READ M$ + "mbnet128_tiger.raw", x2(), BYTE
Math Scale x2(), 1 / 255, x2()
NN RUN x2(), y2()
NN READ M$ + "mbnet128_tiger.ref", r2(), DOUBLE
nn_same "mobilenet from an array: the PC's outputs", y2(), r2()
t = Timer : NN RUN PICTURE P$ + "tiger128.png", y2() : t = Timer - t
nn_same "mobilenet from a PNG of the same bytes: the PC's outputs", y2(), r2()
Print "#CT INFO run picture of a 128 x 128 PNG took"; Int(t); " ms"
t = Timer : NN RUN PICTURE P$ + "tiger224.jpg", y2() : t = Timer - t
nn_answer "a 224 x 224 JPEG of the tiger, scaled down: tiger", y2(), 292
Print "#CT INFO run picture of a 224 x 224 JPEG took"; Int(t); " ms"
t = Timer : NN RUN PICTURE P$ + "tiger1k.jpg", y2() : t = Timer - t
nn_answer "a 1024 x 1024 JPEG, decoded at an eighth: tiger", y2(), 292
Print "#CT INFO run picture of a 1024 x 1024 JPEG took"; Int(t); " ms"
NN TIME tn
Print "#CT INFO nn time: the network took"; Int(tn); " ms"
' (a PC needs less than 10 ms, so it is held against what the whole command took)
ct_true "nn time gives the network's time (more than nothing, and not more than the whole run picture took)", tn > 0 And tn <= t + 1

' --- the screen
Mode 1, 16
CLS
Load Png P$ + "tiger128.png", 0, 0
NN RUN SCREEN 0, 0, 128, 128, y2()
nn_answer "the PNG on a screen of 16-bit colour: tiger", y2(), 292
nn_diff "16-bit colour: the largest difference from the PC's outputs", y2(), r2()
Load Jpg P$ + "tiger224.jpg", 200, 0
NN RUN SCREEN 200, 0, 224, 224, y2()
nn_answer "the 224 x 224 JPEG on the screen, scaled down: tiger", y2(), 292
Mode 1, 8
Load Png P$ + "tiger128.png", 0, 0
NN RUN SCREEN 0, 0, 128, 128, y2()
nn_answer "the PNG on a screen of 256 colours: tiger", y2(), 292
nn_diff "256 colours: the largest difference from the PC's outputs", y2(), r2()
On Error Skip
NN RUN SCREEN 700, 0, 200, 200, y2()
ct_noerr "an area past the screen's edge: no error (that part reads as black, as BLIT READ's)"

' --- person detection: smaller, so the module stays as it is
h = MM.Info(HEAP)
NN OPEN M$ + "vww96.tmdl"
h = MM.Info(HEAP) - h                       ' (on a line of its own: a call's own memory would count too)
ct_true "a smaller model after a larger: the module not loaded again (the heap within 4 KB)", Abs(h) < 4096
Dim Float y3(1)
NN RUN PICTURE P$ + "vww0389.jpg", y3()
nn_answer "photo 0389 (as JPEG): a person", y3(), 1
NN RUN PICTURE P$ + "vww2992.jpg", y3()
nn_answer "photo 2992: a person", y3(), 1
NN RUN PICTURE P$ + "vww0250.jpg", y3()
nn_answer "photo 0250: no person", y3(), 0
On Error Skip
NN RUN PICTURE ct_dir$ + "/nn.bas", y3()
ct_err "run picture of a file that is not a picture", "is neither a JPEG nor a PNG"

' --- a USER module beside NN (the suite's own, as native/usermod.bas loads it)
User Load ct_dir$ + "/modtest.mod"
ct_eq_s "a USER module loaded beside NN answers", User(FMT$ "%.2f", 3.14159), "3.14"
NN RUN PICTURE P$ + "vww0389.jpg", y3()
nn_answer "and nn still runs beside it: a person", y3(), 1
User Close
NN RUN PICTURE P$ + "vww0250.jpg", y3()
nn_answer "user close leaves nn: no person", y3(), 0

' --- NN CLOSE
h1 = MM.Info(HEAP)
NN CLOSE
On Error Skip
NN RUN y3(), y3()
ct_err "nn close: the module gone", "NN OPEN first"
Print "#CT INFO nn close gave back"; (MM.Info(HEAP) - h1) \ 1024; " KB of the heap"

Mode Int(Val(mode$)), Val(Mid$(mode$, Instr(mode$, ".") + 1))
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

Sub nn_diff(l$, a!(), b!())
  Local Integer j
  Local Float m
  For j = 0 To Bound(a!()) : m = Max(m, Abs(a!(j) - b!(j))) : Next
  Print "#CT INFO " + l$ + ":"; m
End Sub
