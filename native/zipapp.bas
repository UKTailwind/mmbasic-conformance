' REQ: LOADER FILE
' DIALECT: any
' COVERS: RUN
' TIME: 180
' Two shipped programs, as they are in the firmware tree (apps/zip/out): a folder is zipped, unzipped somewhere
' else, and every file compared with its original. It shows that programs built before this firmware still run
' on it, through files, directories, memory and the C library. (A CMM2's RUN takes a program's words as they
' stand on the line, a PicoMite's as a string: hence each RUN written twice.)
' PUT: @CTFAMILY@:apps/zip/out/zip.app -> @CTDIR@/zip.app
' PUT: @CTFAMILY@:apps/zip/out/unzip.app -> @CTDIR@/unzip.app
Option Explicit
ct_begin "zipapp"
Dim Integer i, n
Dim String s$

clean
MkDir "zt"
MkDir "zt/sub"
Open "zt/text.txt" For Output As #1
For i = 1 To 100
  Print #1, "the same line of text, over and over, which compresses well"
Next i
Close #1
Open "zt/bytes.bin" For Output As #1
For n = 1 To 4
  For i = 0 To 255
    Print #1, Chr$((i * n + n) And 255);
  Next i
Next n
Close #1
Open "zt/sub/inner.txt" For Output As #1
Print #1, "in a sub folder";
Close #1
Open "zt/empty.txt" For Output As #1
Close #1

If ct_family$ = "cmm2" Then
  On Error Skip
  Run "zip.app", -r -q ctz.zip zt
Else
  On Error Skip
  Run "zip.app", "-r -q ctz.zip zt"
EndIf
ct_noerr "zip.app runs"
ct_true "it made an archive", MM.Info(FILESIZE "ctz.zip") > 100
ct_true "smaller than the files that went in", MM.Info(FILESIZE "ctz.zip") < MM.Info(FILESIZE "zt/text.txt")
If ct_family$ = "cmm2" Then
  On Error Skip
  Run "unzip.app", -o -q ctz.zip -d zout
Else
  On Error Skip
  Run "unzip.app", "-o -q ctz.zip -d zout"
EndIf
ct_noerr "unzip.app runs"
ct_eq_i "the text file comes out the same", same%("zt/text.txt", "zout/zt/text.txt"), 1
ct_eq_i "the file of every byte value comes out the same", same%("zt/bytes.bin", "zout/zt/bytes.bin"), 1
ct_eq_i "the file in a sub folder comes out the same", same%("zt/sub/inner.txt", "zout/zt/sub/inner.txt"), 1
ct_eq_i "the empty file is there", MM.Info(EXISTS FILE "zout/zt/empty.txt"), 1
ct_eq_i "and is empty", MM.Info(FILESIZE "zout/zt/empty.txt"), 0

clean
ct_eq_i "everything is removed", MM.Info(EXISTS DIR "zt") + MM.Info(EXISTS DIR "zout") + MM.Info(EXISTS FILE "ctz.zip"), 0
ct_end
End

' 1 if the two files have the same length and bytes
Function same%(a$, b$)
  Local String x$, y$
  same% = 0
  If MM.Info(EXISTS FILE b$) <> 1 Then Exit Function
  If MM.Info(FILESIZE a$) <> MM.Info(FILESIZE b$) Then Exit Function
  Open a$ For Input As #1
  Open b$ For Input As #2
  same% = 1
  Do While Not Eof(#1)
    x$ = Input$(250, #1)
    y$ = Input$(250, #2)
    If x$ <> y$ Then same% = 0
  Loop
  Close #1, #2
End Function

Sub clean
  Local Integer k
  Local String f$(11) = ("zt/text.txt", "zt/bytes.bin", "zt/sub/inner.txt", "zt/empty.txt", "zout/zt/text.txt", "zout/zt/bytes.bin", "zout/zt/sub/inner.txt", "zout/zt/empty.txt", "ctz.zip", "ctz.tmp", "", "")
  Local String d$(5) = ("zt/sub", "zt", "zout/zt/sub", "zout/zt", "zout", "")
  For k = 0 To 9
    On Error Skip
    Kill f$(k)
  Next k
  For k = 0 To 4
    On Error Skip
    RmDir d$(k)
  Next k
  On Error Clear
End Sub
