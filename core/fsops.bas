' REQ: FILE
' DIALECT: any
' COVERS: MKDIR CHDIR RMDIR CWD$ RENAME COPY KILL DIR$( MM.INFO(EXISTS-DIR) MM.INFO(EXISTS-FILE) MM.INFO(MODIFIED)
' Everything is made in <test folder>/fsops and removed at the end; the current directory is put back.
Option Explicit
ct_begin "fsops"
Dim Integer i, n
Dim String s$, d$, home$, list$

home$ = Cwd$
d$ = ct_dir$ + "/fsops"
ct_eq_i "the folder is not there to start with", MM.Info(EXISTS DIR d$), 0

' --- MKDIR
MkDir d$
ct_eq_i "mkdir makes a folder", MM.Info(EXISTS DIR d$), 1
If ct_family$ = "cmm2" Then
  ct_eq_i "exists file says 0 for a folder (the CMM2's answer)", MM.Info(EXISTS FILE d$), 0
Else
  ct_eq_i "exists file says -1 for a folder", MM.Info(EXISTS FILE d$), -1
EndIf
On Error Skip
MkDir d$
ct_err "mkdir of a folder that is there", ""
MkDir d$ + "/sub"
MkDir d$ + "/sub/deeper"
ct_eq_i "nested mkdir", MM.Info(EXISTS DIR d$ + "/sub/deeper"), 1

' --- CHDIR and CWD$
ChDir d$
ct_eq_s "cwd after chdir", LCase$(Cwd$), LCase$(d$)
ChDir "sub"
ct_eq_s "chdir to a relative path", LCase$(Cwd$), LCase$(d$ + "/sub")
ChDir ".."
ct_eq_s "chdir ..", LCase$(Cwd$), LCase$(d$)
ChDir d$ + "/sub/deeper"
ct_eq_s "chdir to a full path", LCase$(Cwd$), LCase$(d$ + "/sub/deeper")
On Error Skip
ChDir d$ + "/nowhere"
ct_err "chdir to a folder that is not there", ""
ChDir d$

' --- files by relative name
mk "one.txt", "1"
mk "two.txt", "22"
mk "three.dat", "333"
mk "sub/inner.txt", "4444"
ct_eq_i "a file made by relative name", MM.Info(EXISTS FILE d$ + "/one.txt"), 1
ct_eq_i "a file made in a sub folder", MM.Info(FILESIZE d$ + "/sub/inner.txt"), 4
ct_eq_s "modified: a date and a time", Mid$(MM.Info(MODIFIED d$ + "/one.txt"), 5, 1) + Mid$(MM.Info(MODIFIED d$ + "/one.txt"), 14, 1), "-:"
s$ = d$ + "/nowhere.txt"
ct_eq_s "modified of a file that is not there", MM.Info(MODIFIED s$), ""
' (the name came back on the CMM2, until 30 Dec 2026)
ct_eq_s "modified of a file that is not there, the name a join", MM.Info(MODIFIED d$ + "/nowhere.txt"), ""
ct_eq_i "exists dir of the current folder", MM.Info(EXISTS DIR "."), 1
' (a string, not a number, on the CMM2 until 30 Dec 2026)
ct_eq_i "exists dir of the current folder, made by a function", MM.Info(EXISTS DIR Left$(".x", 1)), 1

' --- DIR$
n = 0 : list$ = ""
s$ = Dir$("*.txt", FILE)
Do While s$ <> ""
  n = n + 1
  list$ = list$ + LCase$(s$) + ";"
  s$ = Dir$()
Loop
ct_eq_i "dir$ *.txt finds two files", n, 2
ct_true "dir$ returned both names", Instr(list$, "one.txt;") > 0 And Instr(list$, "two.txt;") > 0
n = 0
s$ = Dir$("*", FILE)
Do While s$ <> ""
  n = n + 1
  s$ = Dir$()
Loop
ct_eq_i "dir$ * finds three files", n, 3
n = 0 : list$ = ""
s$ = Dir$("*", DIR)
Do While s$ <> ""
  n = n + 1
  list$ = list$ + LCase$(s$) + ";"
  s$ = Dir$()
Loop
ct_true "dir$ DIR finds the sub folder", Instr(list$, "sub;") > 0
ct_eq_s "dir$ with no match", Dir$("*.zzz", FILE), ""

' --- RENAME
Rename "one.txt" As "uno.txt"
ct_eq_i "rename: the old name is gone", MM.Info(EXISTS FILE d$ + "/one.txt"), 0
ct_eq_i "rename: the new name is there", MM.Info(FILESIZE d$ + "/uno.txt"), 1
Rename d$ + "/uno.txt" As d$ + "/sub/moved.txt"
ct_eq_i "rename moves to another folder", MM.Info(EXISTS FILE d$ + "/sub/moved.txt"), 1
Rename "sub/deeper" As "sub/deep2"
ct_eq_i "rename of a folder", MM.Info(EXISTS DIR d$ + "/sub/deep2"), 1
On Error Skip
Rename "nothing.txt" As "x.txt"
ct_err "rename of a file that is not there", ""

' --- COPY
Copy "two.txt" To "copy.txt"
ct_eq_i "copy makes the new file", MM.Info(FILESIZE d$ + "/copy.txt"), 2
ct_eq_i "copy leaves the old file", MM.Info(FILESIZE d$ + "/two.txt"), 2
ct_eq_s "copy has the same content", content$("copy.txt"), "22"
big d$ + "/big.bin"
Copy d$ + "/big.bin" To d$ + "/sub/big2.bin"
ct_eq_i "copy of a 4900 byte file: length", MM.Info(FILESIZE d$ + "/sub/big2.bin"), 4900
ct_eq_i "copy of a 4900 byte file: content", check%(d$ + "/sub/big2.bin"), check%(d$ + "/big.bin")
On Error Skip
Copy "nothing.txt" To "x.txt"
ct_err "copy of a file that is not there", ""

' --- long and mixed-case names
mk "A Long File Name With Spaces.Text", "long"
ct_eq_i "a long name with spaces", MM.Info(FILESIZE d$ + "/A Long File Name With Spaces.Text"), 4
ct_eq_i "names are not case sensitive", MM.Info(EXISTS FILE d$ + "/a long file name with spaces.text"), 1

' --- RMDIR, KILL
On Error Skip
RmDir d$ + "/sub"
ct_err "rmdir of a folder that is not empty", ""
Kill "sub/inner.txt"
Kill "sub/moved.txt"
Kill "sub/big2.bin"
RmDir "sub/deep2"
RmDir "sub"
ct_eq_i "rmdir of an empty folder", MM.Info(EXISTS DIR d$ + "/sub"), 0
Kill "two.txt"
Kill "three.dat"
Kill "copy.txt"
Kill "big.bin"
Kill "A Long File Name With Spaces.Text"
ChDir home$
RmDir d$
ct_eq_i "the module's folder is removed", MM.Info(EXISTS DIR d$), 0
ct_eq_s "the current directory is put back", Cwd$, home$

ct_end
End

Sub mk(n$, c$)
  Open n$ For Output As #1
  Print #1, c$;
  Close #1
End Sub

Function content$(n$)
  Open n$ For Input As #1
  content$ = Input$(255, #1)
  Close #1
End Function

Sub big(n$)
  Local Integer k
  Open n$ For Output As #1
  For k = 1 To 100
    Print #1, Str$(k, 4) + String$(44, Chr$(64 + (k Mod 26))) + "|";
  Next k
  Close #1
End Sub

Function check%(n$)
  Local Integer k, c
  Local String b$
  Open n$ For Input As #1
  Do While Not Eof(#1)
    b$ = Input$(250, #1)
    For k = 1 To Len(b$)
      c = (c * 31 + Asc(Mid$(b$, k, 1))) And &HFFFFFFF
    Next k
  Loop
  Close #1
  check% = c
End Function
