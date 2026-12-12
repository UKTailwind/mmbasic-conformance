' REQ: FILE
' DIALECT: any
' COVERS: MM.VER MM.DEVICE$ MM.INFO( MM.INFO$( MM.ERRLINE MM.WATCHDOG
' COVERS: MM.INFO(-HEAP MM.INFO(-DRIVE MM.INFO(-UPTIME MM.INFO(-FREE-SPACE MM.INFO(-DISK-SIZE MM.INFO(-LINE
' COVERS: MM.INFO(-CURRENT MM.INFO(-OPTION MM.INFO(-ERRNO MM.INFO(-ERRMSG MM.INFO(-VERSION MM.INFO(-DEVICE
' What the firmware says about itself: only that each answer is of the right kind and agrees with the others.
Option Explicit
ct_begin "mminfo"
Dim Integer n, l1, l2
Dim Float u
Dim String s$

ct_true "MM.VER is a version number", MM.Ver > 5 And MM.Ver < 100
ct_true "MM.DEVICE$ is not empty", Len(MM.Device$) > 3
ct_eq_s "MM.INFO(DEVICE) is MM.DEVICE$", MM.Info(DEVICE), MM.Device$
ct_eq_f "MM.INFO(VERSION) is MM.VER", MM.Info(VERSION), MM.Ver, 0
ct_true "MM.INFO(HEAP) is free memory", MM.Info(HEAP) > 10000
ct_eq_s "MM.INFO(DRIVE) is the drive of the current directory", MM.Info(DRIVE), Left$(Cwd$, 2)
ct_eq_s "MM.INFO$( is MM.INFO(", MM.Info$(DRIVE), MM.Info(DRIVE)
ct_true "MM.INFO(FREE SPACE) is not nothing", MM.Info(FREE SPACE) > 0
ct_true "MM.INFO(DISK SIZE) is not less than the free space", MM.Info(DISK SIZE) >= MM.Info(FREE SPACE)
u = MM.Info(UPTIME)
Pause 150
ct_true "MM.INFO(UPTIME) is in seconds and runs", MM.Info(UPTIME) - u > 0.1 And MM.Info(UPTIME) - u < 0.4
ct_true "MM.INFO(CURRENT) names this program", Instr(LCase$(MM.Info(CURRENT)), "mminfo.bas") > 0
l1 = Val(MM.Info(LINE))
l2 = Val(MM.Info(LINE))
ct_eq_i "MM.INFO(LINE) is the line number", l2 - l1, 1
ct_eq_i "MM.INFO(OPTION BASE)", MM.Info(OPTION BASE), 0
ct_eq_s "MM.INFO(OPTION EXPLICIT)", MM.Info(OPTION EXPLICIT), "On"
ct_eq_s "MM.INFO(OPTION ANGLE)", MM.Info(OPTION ANGLE), "RADIANS"
Option Angle Degrees
ct_eq_s "MM.INFO(OPTION ANGLE) after OPTION ANGLE DEGREES", MM.Info(OPTION ANGLE), "DEGREES"
Option Angle Radians
ct_eq_i "MM.WATCHDOG is false after an ordinary start", MM.Watchdog, 0

l1 = Val(MM.Info(LINE)) : On Error Skip : Error "here"
ct_eq_i "MM.ERRLINE is the line of the error", MM.ErrLine, l1
ct_eq_s "MM.INFO(ERRMSG) is MM.ERRMSG$", MM.Info(ERRMSG), MM.ErrMsg$
ct_eq_i "MM.INFO(ERRNO) is MM.ERRNO", MM.Info(ERRNO), MM.Errno
On Error Clear

ct_end
End
