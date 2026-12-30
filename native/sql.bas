' REQ: LOADER FILE SD CMD:SQL STRUCT
' DIALECT: any
' COVERS: SQL SQL( SQL-OPEN SQL-CLOSE SQL-EXEC SQL-QUERY SQL-CREATE SQL-INSERT SQL(-NEXT SQL(-FETCH SQL(-SELECT
' COVERS: SQL(-ROWS SQL(-ID SQL(-COLUMNS SQL(-NAME SQL(-ISNULL SQL(-TYPE
' TIME: 240
' SQLite as shipped (apps/sql/out/mod/sql.mod in the firmware tree), loaded by SQL OPEN from A:/sql. The largest
' program the loader carries: it shows a module of half a megabyte built before this firmware still loads and runs.
' The database is made on the SD card and removed.
' PUT: @CTFAMILY@:apps/sql/out/mod/sql.mod -> A:/sql/sql.mod
Type Member
  id As Integer
  name As String Length 20
  born As Integer
End Type
Option Explicit
ct_begin "sql"
Dim Integer i, n
Dim String s$, db$ = "B:/ct_sql.db"
If ct_family$ = "cmm2" Then db$ = "A:/ct_sql.db"     ' (a CMM2's SD card is A:)
Dim m As Member, all(9) As Member
Dim Integer el(3) = (10, 20, 30, 40)

On Error Skip
Kill db$
On Error Clear

On Error Skip
SQL Open db$
ct_noerr "SQL OPEN loads the module and makes the database"
SQL Exec "CREATE TABLE member(id INTEGER PRIMARY KEY, name TEXT, born INTEGER)"
SQL Exec "INSERT INTO member(name, born) VALUES('Ann', 1961)"
ct_eq_i "SQL(ROWS) after an insert", SQL(ROWS), 1
ct_eq_i "SQL(ID) is the new row's key", SQL(ID), 1
SQL Exec "INSERT INTO member(name, born) VALUES(?, ?)", "Bob", 1975
SQL Exec "INSERT INTO member(name, born) VALUES(?, ?)", "O'Hara", 1950
ct_eq_i "a parameter with a quote in it", SQL(ID), 3

SQL Query "SELECT name, born FROM member WHERE born > ? ORDER BY born", 1955
ct_eq_i "SQL(COLUMNS)", SQL(COLUMNS), 2
ct_eq_s "SQL(NAME n)", LCase$(SQL(NAME 2)), "born"
n = 0 : s$ = ""
Do While SQL(NEXT)
  n = n + 1
  s$ = s$ + SQL(1) + Str$(SQL(2)) + ";"
Loop
ct_eq_i "a query with a parameter: two rows", n, 2
ct_eq_s "in order, with their values", s$, "Ann1961;Bob1975;"

SQL Query "SELECT count(*), sum(born), avg(born) FROM member"
n = SQL(NEXT)
ct_eq_i "count", SQL(1), 3
ct_eq_i "sum", SQL(2), 5886
ct_eq_f "avg is a float", SQL(3), 1962, 1e-9
ct_eq_i "SQL(TYPE n) of a float", SQL(TYPE 3), 2
SQL Close Query

SQL Exec "UPDATE member SET born = ? WHERE name = ?", 1962, "Ann"
ct_eq_i "SQL(ROWS) after an update", SQL(ROWS), 1
SQL Exec "INSERT INTO member(name) VALUES('NoYear')"
SQL Query "SELECT born FROM member WHERE name = 'NoYear'"
n = SQL(NEXT)
ct_eq_i "SQL(ISNULL n) of a missing value", SQL(ISNULL 1), 1
SQL Close Query
SQL Exec "DELETE FROM member WHERE name = 'NoYear'"

' --- rows as structures
SQL Query "SELECT * FROM member ORDER BY id"
n = SQL(FETCH m)
ct_eq_s "SQL(FETCH) fills a structure by its members' names", m.name + Str$(m.born) + Str$(m.id), "Ann19621"
SQL Close Query
n = SQL(SELECT "SELECT * FROM member ORDER BY born", all())
ct_eq_i "SQL(SELECT) fills an array of structures", n, 3
ct_eq_s "in the query's order", all(0).name + all(2).name, "O'HaraBob"
m.id = 0 : m.name = "Cy" : m.born = 2001
SQL Insert m
ct_eq_i "SQL INSERT of a structure sets its key", m.id, 4

' --- a transaction of many rows, and a rollback
SQL Exec "CREATE TABLE reading(t INTEGER, v REAL)"
SQL Exec "BEGIN"
For i = 1 To 500
  SQL Exec "INSERT INTO reading(t, v) VALUES(?, ?)", i, i / 4
Next i
SQL Exec "COMMIT"
SQL Query "SELECT count(*), sum(t), max(v) FROM reading"
n = SQL(NEXT)
ct_eq_i "500 rows in one transaction", SQL(1), 500
ct_eq_i "their sum", SQL(2), 125250
ct_eq_f "a float column", SQL(3), 125, 1e-9
SQL Close Query
SQL Exec "BEGIN"
SQL Exec "DELETE FROM reading"
SQL Exec "ROLLBACK"
SQL Query "SELECT count(*) FROM reading"
n = SQL(NEXT)
ct_eq_i "ROLLBACK undoes the transaction", SQL(1), 500
SQL Close Query

' --- a value that a FUNCTION works out with SQL of its own, and one that fails (30 Dec 2026: the statement was made
' ready before its values were, and its tables stayed locked)
SQL Query "SELECT name FROM member WHERE id = ?", lastid()
n = SQL(NEXT)
ct_eq_s "a value from a FUNCTION that runs a query", SQL(1), "Cy"
SQL Close Query
On Error Skip
SQL Query "SELECT * FROM reading WHERE t = ?", "x" + 1
ct_err "a value that fails", ""
SQL Exec "DROP TABLE reading"
ct_noerr "its table is not held by the statement that failed"

' --- an element as a value: its index is worked out once (30 Dec 2026: twice, and the wrong element was stored)
SQL Exec "CREATE TABLE once(x INTEGER, y TEXT)"
n = 0
SQL Exec "INSERT INTO once(x, y) VALUES(?, ?)", el(nxt()), all(nxt()).name
ct_eq_i "a FUNCTION in a value's index runs once", n, 2
SQL Query "SELECT x, y FROM once"
i = SQL(NEXT)
ct_eq_i "the element", SQL(1), 20
ct_eq_s "a structure's member", SQL(2), "Bob"
SQL Close Query
On Error Skip
SQL Exec "INSERT INTO once(x) VALUES(?)", all().id
ct_err "a whole array of members is not a value", ""
SQL Exec "DROP TABLE once"

' --- several statements in one SQL EXEC: a value is worked out after the statements before its own have run (30 Dec
' 2026: they were all worked out first, and the key was the one from before the SQL EXEC)
SQL Exec "CREATE TABLE child(parent INTEGER)"
SQL Exec "INSERT INTO member(name) VALUES('Di'); INSERT INTO child(parent) VALUES(?); DELETE FROM member WHERE name = 'Di'", SQL(ID)
SQL Query "SELECT parent FROM child"
n = SQL(NEXT)
ct_eq_i "SQL(ID) in the second statement is the first one's key", SQL(1), 5
SQL Close Query

' --- errors, and what is on the card after closing
On Error Skip
SQL Exec "THIS IS NOT SQL"
ct_err "a statement that is not SQL", ""
On Error Skip
SQL Query "SELECT * FROM no_such_table"
ct_err "a table that is not there", ""
SQL Close
On Error Skip
SQL Exec "SELECT 1"
ct_err "a statement when no database is open", ""
SQL Open db$
SQL Query "SELECT count(*) FROM member"
n = SQL(NEXT)
ct_eq_i "the rows are there when the database is opened again", SQL(1), 4
SQL Close
Kill db$
ct_eq_i "the database file is removed", MM.Info(EXISTS FILE db$), 0

ct_end
End

Function nxt()
  n = n + 1
  nxt = n
End Function

Function lastid()
  SQL Query "SELECT max(id) FROM member"
  If SQL(NEXT) Then lastid = SQL(1)
End Function
