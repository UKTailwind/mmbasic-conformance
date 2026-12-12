' REQ: LONGSTRING FUN:JSON$(
' DIALECT: any
' COVERS: JSON$(
Option Explicit
ct_begin "json"
Dim Integer i
Dim String j$
Dim Integer ls(100)
j$ = "{'name':'Pico','coord':{'lat':51.5,'lon':-0.25},'list':[10,20,30],'ok':true}"
For i = 1 To Len(j$)
  If Mid$(j$, i, 1) = "'" Then Mid$(j$, i, 1) = Chr$(34)
Next i
LongString Append ls(), j$
ct_eq_s "json$: a string", Json$(ls(), "name"), "Pico"
ct_eq_s "json$: a nested number", Json$(ls(), "coord.lat"), "51.5"
ct_eq_s "json$: a negative number", Json$(ls(), "coord.lon"), "-0.25"
ct_eq_s "json$: an array element", Json$(ls(), "list[1]"), "20"
ct_eq_s "json$: a key that is not there", Json$(ls(), "nothing"), ""
ct_end
End
