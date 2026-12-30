' REQ: LONGSTRING
' DIALECT: any
' COVERS: LONGSTRING-COPY LONGSTRING-BASE64 LONGSTRING-AES128
' LONGSTRING COPY, BASE64 and AES128, into another array and into the array itself. Into itself, COPY emptied the string,
' and BASE64 ENCODE and the two AES ENCRYPTs wrote over text they had still to read (30 Dec 2026).
Option Explicit
ct_begin "longself"
Dim Integer a(40), b(40), c(40), i, j, bad
Dim String k$ = "0123456789abcdef", v$ = "fedcba9876543210"
setto 41
LongString Copy c(), a()
LongString Copy a(), a()
ct_eq_i "COPY of a long string to itself: its length", LLen(a()), 41
ct_eq_i "COPY of a long string to itself: its text", differ(a(), c(), 41), 0
Dim Integer small(1)
LongString Append small(), "abc"
On Error Skip
LongString Copy small(), a()
ct_err "COPY into an array that is too small", "too small"
ct_eq_s "that array is as it was", Str$(LLen(small())) + LGetStr$(small(), 1, 3), "3abc"

LongString Clear a()
LongString Append a(), "The quick brown fox"
LongString Base64 Encode a(), b()
ct_eq_s "BASE64 ENCODE", LGetStr$(b(), 1, LLen(b())), "VGhlIHF1aWNrIGJyb3duIGZveA=="
LongString Base64 Decode b(), c()
ct_eq_s "BASE64 DECODE", LGetStr$(c(), 1, LLen(c())), "The quick brown fox"
For i = 1 To 30
  setto i
  LongString Copy c(), a()
  LongString Base64 Encode a(), b()
  LongString Base64 Encode a(), a()
  bad = bad + differ(a(), b(), LLen(b())) + Abs(LLen(a()) - (i + 2) \ 3 * 4)
  LongString Base64 Decode a(), a()
  bad = bad + differ(a(), c(), i) + Abs(LLen(a()) - i)
Next i
ct_eq_i "BASE64 of a long string into itself, 1 to 30 bytes", bad, 0
' a result that just fills its array, with an array after it
Dim Integer full(3), after(3), before(3)
setto 18
For i = 0 To 3 : after(i) = -1 : before(i) = -1 : Next i
LongString Base64 Encode a(), full()
ct_eq_i "BASE64 ENCODE that fills its array", LLen(full()), 24
ct_true "it writes nothing past it", after(0) = -1 And after(3) = -1 And before(0) = -1 And before(3) = -1

setto 96
LongString Copy c(), a()
LongString AES128 Encrypt CBC k$, a(), b(), v$
LongString AES128 Encrypt CBC k$, a(), a(), v$
ct_eq_i "AES128 ENCRYPT CBC into itself", differ(a(), b(), 112) + Abs(LLen(a()) - 112), 0
LongString AES128 Decrypt CBC k$, a(), a()
ct_eq_i "AES128 DECRYPT CBC into itself", differ(a(), c(), 96) + Abs(LLen(a()) - 96), 0
LongString AES128 Encrypt CTR k$, a(), b(), v$
LongString AES128 Encrypt CTR k$, a(), a(), v$
ct_eq_i "AES128 ENCRYPT CTR into itself", differ(a(), b(), 112) + Abs(LLen(a()) - 112), 0
LongString AES128 Decrypt CTR k$, a(), a()
ct_eq_i "AES128 DECRYPT CTR into itself", differ(a(), c(), 96) + Abs(LLen(a()) - 96), 0

ct_end
End

Sub setto(n As Integer)
  Local Integer i
  LongString Clear a()
  For i = 1 To n : LongString Append a(), Chr$((i * 73 + n) And 255) : Next i
End Sub

Function differ(x() As Integer, y() As Integer, n As Integer) As Integer
  Local Integer i
  For i = Bound(x(), 0) To n - 1 + Bound(x(), 0)
    If LGetByte(x(), i) <> LGetByte(y(), i) Then differ = differ + 1
  Next i
End Function
