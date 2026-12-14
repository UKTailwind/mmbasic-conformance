' REQ: WIFI CMD:GIT FILE
' DIALECT: cmm2
' COVERS: GIT GIT-CLONE GIT-STATUS GIT-PULL GIT-PUSH GIT-LOG GIT-CLOSE MM.INFO(-GIT
' TIME: 240
' The GIT command (CMM2V1.5 docs/Git_Plan.md, 8.00.00RC4, 14 December 2026) against GitHub, reading only, so that no
' token is needed and the three stations can run it at once: a clone of the public octocat/Spoon-Knife, its files
' and line endings, STATUS and MM.INFO(GIT ...), changes made on the card counted and kept by a PULL, LOG, a folder
' below the clone, and the errors (no GIT folder, a clone onto one, a repository that is not there, a bad name, a
' PUSH with no token). GitHub allows 60 requests an hour from one address without a token, and a run takes about ten:
' a refusal for that limit is a skip, not a failure. The clone is made in the test folder and removed.
' PUT: @CTFAMILY@:apps/git/out/zip/git/git.mod -> A:/git/git.mod
' PUT: @CTFAMILY@:apps/git/out/zip/git/cacert.pem -> A:/git/cacert.pem
Option Explicit
ct_begin "git"
Dim String d$, home$, s$
Dim Integer token
d$ = ct_dir$ + "/gitclone"
home$ = Cwd$
token = MM.Info(EXISTS FILE "A:/git/token")

' the clock: GitHub's certificate is checked against its dates, so it is set first (a G2 at 5 March 2026 was refused,
' 14 Dec 2026)
On Error Skip
WEB NTP
On Error Clear
git_clear

' a clone of a public repository
On Error Skip
GIT CLONE "octocat/Spoon-Knife", , d$
git_net "GIT CLONE of a public repository"
ct_noerr "GIT CLONE of a public repository"
If Not MM.Info(EXISTS DIR d$) Then                ' (nothing else can be checked without it)
  ct_end
  End
EndIf
ct_true "the files are on the card", MM.Info(EXISTS FILE d$ + "/README.md") And MM.Info(EXISTS FILE d$ + "/index.html") And MM.Info(EXISTS FILE d$ + "/styles.css")
ct_true "and the folder's record, .cmm2git", MM.Info(EXISTS FILE d$ + "/.cmm2git")
Chdir d$
Open "README.md" For Input As #1
s$ = Input$(255, #1)
Close #1
ct_true "a file held with LF on GitHub is CR LF on the card", Instr(s$, Chr$(13) + Chr$(10)) > 0
ct_eq_i "MM.INFO(GIT STATUS) straight after the clone", MM.Info(GIT STATUS), 0
ct_eq_s "MM.INFO$(GIT REPO)", MM.Info$(GIT REPO), "octocat/Spoon-Knife"
ct_eq_s "MM.INFO$(GIT BRANCH), the default branch", MM.Info$(GIT BRANCH), "main"
ct_eq_i "MM.INFO$(GIT COMMIT), seven digits", Len(MM.Info$(GIT COMMIT)), 7
On Error Skip
GIT STATUS
ct_noerr "GIT STATUS"

' changes on the card
Open "styles.css" For Append As #1
Print #1, "/* ct */"
Close #1
Open "ct_new.bas" For Output As #1
Print #1, "PRINT 1"
Close #1
Kill "index.html"
ct_eq_i "MM.INFO(GIT STATUS) counts a change, a new file and a deletion", MM.Info(GIT STATUS), 3
MkDir "ct_sub"
Chdir "ct_sub"
ct_eq_s "MM.INFO$(GIT REPO) from a folder below the clone", MM.Info$(GIT REPO), "octocat/Spoon-Knife"
Chdir d$
RmDir "ct_sub"
On Error Skip
GIT PULL
git_net "GIT PULL with nothing new on GitHub"
ct_noerr "GIT PULL with nothing new on GitHub"
ct_eq_i "and the changes here are kept", MM.Info(GIT STATUS), 3
On Error Skip
GIT LOG 2
git_net "GIT LOG"
ct_noerr "GIT LOG"
If token Then
  ct_skip "GIT PUSH without a token", "A:/git/token is on this card"
Else
  On Error Skip
  GIT PUSH "ct"
  ct_err "GIT PUSH without a token", "needs a GitHub token"
EndIf

' errors
Chdir ct_dir$
On Error Skip
GIT STATUS
ct_err "GIT STATUS outside a GIT folder", "Not a GIT folder"
On Error Skip
GIT CLONE "octocat/Spoon-Knife", , d$
ct_err "GIT CLONE onto a GIT folder", "a GIT folder already"
On Error Skip
GIT CLONE "not a name"
ct_err "GIT CLONE of a name that is not owner/name", "owner/name"
On Error Skip
GIT CLONE "octocat/no-such-repository-ct", , ct_dir$ + "/gitnone"
git_net "GIT CLONE of a repository that is not there"
ct_err "GIT CLONE of a repository that is not there", "not found"
ct_true "and no folder is left for it", Not MM.Info(EXISTS DIR ct_dir$ + "/gitnone")
On Error Skip
GIT CLOSE
ct_noerr "GIT CLOSE"

git_clear
Chdir home$
ct_end
End

' the clone removed, with what this module added to it
Sub git_clear
  On Error Skip : RmDir d$ + "/ct_sub"
  On Error Skip : Kill d$ + "/README.md"
  On Error Skip : Kill d$ + "/index.html"
  On Error Skip : Kill d$ + "/styles.css"
  On Error Skip : Kill d$ + "/ct_new.bas"
  On Error Skip : Kill d$ + "/.cmm2git"
  On Error Skip : Kill d$ + "/.cmm2git.new"
  On Error Skip : RmDir d$
  On Error Clear
End Sub

' after a command that asks GitHub: GitHub's refusal for its rate limit (60 an hour without a token) ends the module
' with a skip, as it says nothing of the firmware
Sub git_net(l$)
  If MM.Errno And Instr(LCase$(MM.ErrMsg$), "rate limit") Then
    On Error Clear
    ct_skip l$, "GitHub's limit of 60 requests an hour without a token: run again later"
    Chdir home$
    git_clear
    ct_end
    End
  EndIf
End Sub
