# Coverage ledger: CMM2 (8.00.00RC3)

314 keywords: 220 covered by a module, 21 classed as not machine-testable, **73 with nothing**.
1281 sub-keywords known from the source (a superset: no build has them all); 164 named by a module.

## With nothing

`ADC`  `Arc`  `Astro`  `AutoSave`  `Bezier`  `Bitbang`  `Bitstream`  `CAN`  `CC`  `Clear`  `Controller`  `CtrlVal(`  `DAC`  `DefineFont`  `Device`  `DHT22`  `Draw3D`  `Drive`  `End DefineFont`  `Files`  `Fill`  `Flag(`  `Flags`  `GUI`  `I2C`  `I2C3`  `Image`  `Interrupt`  `IReturn`  `Keyboard`  `LMid(`  `Location`  `Map`  `Memory`  `MMDebug`  `New`  `Page`  `Ram`  `Randomize`  `Ray`  `Resolution`  `SPI2`  `Star`  `SYNC`  `Tile`  `Tilemap`  `Trace`  `Turtle`  `WatchDog`  `WEB`  `ZModem`  `>>>`  `@(`  `Baudrate(`  `Classic(`  `Click(`  `Getscanline`  `LInput(`  `MM.ADDRESS$`  `MM.CODE`  `MM.DISPLAY`  `MM.FLAGS`  `MM.HEIGHT`  `MM.HPOS`  `MM.MESSAGE$`  `MM.MOUSE`  `MM.ONEWIRE`  `MM.TOPIC$`  `MM.USB`  `MM.VPOS`  `MM.WIDTH`  `MsgBox(`  `Nunchuk(`

## Not machine-testable

| keyword | reason |
|---|---|
| `Bluetooth` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `CPU` | ends or restarts the session: exercised by the flashing step and the upgrade test, not by a module |
| `Edit` | works a person's screen and keyboard: the editor and file manager have their own on-demand suite (tests/editor in the CMM2 tree); nothing yet on the PicoMite |
| `FM` | works a person's screen and keyboard: the editor and file manager have their own on-demand suite (tests/editor in the CMM2 tree); nothing yet on the PicoMite |
| `Gamepad` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Help` | works a person's screen and keyboard: the editor and file manager have their own on-demand suite (tests/editor in the CMM2 tree); nothing yet on the PicoMite |
| `Humid` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `IR` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Mouse` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `OneWire` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Slew` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Stepper` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `TEMPR START` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `TMC22xx` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Update Firmware` | ends or restarts the session: exercised by the flashing step and the upgrade test, not by a module |
| `WS2812` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Distance(` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `GPS(` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `KeyDown(` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `TEMPR(` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Touch(` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |

## Covered

| keyword | modules | sub-keywords named / known |
|---|---|---|
| `Array Add` | arrays |  |
| `Array Insert` | arrays |  |
| `Array Set` | arrays |  |
| `Array Slice` | arrays |  |
| `Bit(` | strings |  |
| `Blit` | blit | 3 / 35 |
| `Box` | prims | 0 / 4 |
| `Byte(` | strings |  |
| `Call` | subfun | 0 / 3 |
| `Case` | flow |  |
| `Case Else` | flow |  |
| `Cat` | strings |  |
| `Chain` | program | 0 / 1 |
| `Chdir` | fsops, runner |  |
| `Circle` | prims |  |
| `Close` | comms, file |  |
| `CLS` | modes, prims, screen |  |
| `Colour` | screen | 0 / 1 |
| `Const` | vars |  |
| `Continue` | flow | 0 / 1 |
| `Copy` | fsops |  |
| `CSub` | csub |  |
| `Data` | data |  |
| `Date$` | timing |  |
| `Dim` | kernel, vars | 0 / 3 |
| `Do` | flow |  |
| `Else` | flow, kernel |  |
| `ELSE IF` | flow |  |
| `ElseIf` | flow |  |
| `End` | kernel | 0 / 10 |
| `End CSub` | csub |  |
| `End Function` | kernel, subfun |  |
| `END IF` | flow |  |
| `End Select` | flow |  |
| `End Sub` | kernel, subfun |  |
| `End Type` | b_struct |  |
| `EndIf` | flow, kernel |  |
| `Erase` | vars |  |
| `Error` | errors, kernel |  |
| `Execute` | syntax |  |
| `Exit` | flow |  |
| `Exit Do` | flow |  |
| `Exit For` | flow |  |
| `Exit Function` | subfun |  |
| `Exit Sub` | subfun |  |
| `Flash` | flash | 4 / 12 |
| `Flush` | file |  |
| `Font` | screen |  |
| `For` | flow |  |
| `Framebuffer` | prims | 0 / 21 |
| `Function` | kernel, subfun |  |
| `GoSub` | flow |  |
| `GoTo` | flow |  |
| `I2C2` | comms | 4 / 5 |
| `If` | flow, kernel |  |
| `Inc` | strings |  |
| `Input` | console, file |  |
| `Kill` | file, fsops | 0 / 1 |
| `Let` | arrays, syntax |  |
| `Library` | library | 4 / 10 |
| `Line` | prims | 0 / 3 |
| `Line Input` | console, file |  |
| `List` | runner | 0 / 28 |
| `Load` | runner | 0 / 9 |
| `Local` | subfun, vars | 0 / 3 |
| `LongString` | longstr | 13 / 25 |
| `Loop` | flow |  |
| `Math` | math | 36 / 106 |
| `MID$(` | strings |  |
| `Mkdir` | fsops, runner |  |
| `Mode` | modes |  |
| `Next` | flow |  |
| `On` | flow, kernel | 2 / 7 |
| `Open` | comms, file |  |
| `Option` | kernel | 2 / 79 |
| `Pause` | timing |  |
| `Pin(` | analog, pins |  |
| `Pixel` | modes, prims | 0 / 2 |
| `Play` | audio | 3 / 33 |
| `Poke` | memory | 6 / 10 |
| `Polygon` | prims |  |
| `Port(` | pins |  |
| `Print` | file, kernel, print |  |
| `Pulse` | pins |  |
| `PWM` | c_pwm, pwm | 1 / 2 |
| `RBox` | prims |  |
| `Read` | data | 0 / 2 |
| `ReDim` | vars | 0 / 1 |
| `Rem` | syntax |  |
| `Rename` | fsops |  |
| `Restore` | data |  |
| `Return` | flow |  |
| `Rmdir` | fsops |  |
| `RUN` | loader, program, runner, services, zipapp | 0 / 10 |
| `Save` | runner | 0 / 6 |
| `Seek` | file |  |
| `Select Case` | flow | 0 / 1 |
| `Servo` | c_pwm | 0 / 2 |
| `SetPin` | pins | 7 / 19 |
| `SetTick` | timing | 1 / 3 |
| `Sort` | vars |  |
| `SPI` | comms, spi_after_sd | 2 / 4 |
| `Sprite` | sprites | 16 / 71 |
| `SQL` | sql | 15 / 16 |
| `Static` | vars | 0 / 3 |
| `Struct` | b_arraycopystruct, b_mathstruct, b_nestedstruct, b_struct, b_structparam | 0 / 13 |
| `Sub` | kernel, subfun |  |
| `Text` | prims |  |
| `Thread` | t_args, t_bind_p, t_cond_p, t_data, t_end, t_error, t_eval, t_exitint, t_fail, t_locals_p, t_lock_p, t_loops, t_mainend, t_many_p, t_mutex, t_pack, t_pause, t_prio, t_priolist, t_queue_p, t_rot, t_slice, t_stop_p, t_stopcut, t_temp, t_tick, t_wait, t_yield | 0 / 18 |
| `Time$` | timing |  |
| `Timer` | timing |  |
| `Triangle` | prims |  |
| `Type` | b_arraycopystruct, b_mathstruct, b_nestedstruct, b_struct, b_structparam |  |
| `User` | usermod | 0 / 2 |
| `Var` | savedvars | 3 / 3 |
| `While` | flow |  |
| `XModem` | runner |  |
| `*` | expr |  |
| `+` | expr |  |
| `/` | expr |  |
| `<` | expr |  |
| `<<` | expr |  |
| `<=` | expr |  |
| `<>` | expr |  |
| `=` | expr |  |
| `>` | expr |  |
| `>=` | expr |  |
| `>>` | expr |  |
| `Abs(` | numfun |  |
| `ACos(` | numfun |  |
| `AND` | expr |  |
| `As` | subfun |  |
| `Asc(` | convert |  |
| `ASin(` | numfun |  |
| `Atan2(` | numfun |  |
| `Atn(` | numfun |  |
| `Base$(` | convert |  |
| `Bin$(` | convert |  |
| `Bin2str$(` | convert | 0 / 11 |
| `Bound(` | vars |  |
| `Choice(` | strings |  |
| `Chr$(` | convert |  |
| `Cint(` | numfun |  |
| `Cos(` | numfun |  |
| `Cwd$` | fsops |  |
| `DateTime$(` | timing | 0 / 2 |
| `Day$(` | timing | 0 / 1 |
| `Deg(` | numfun |  |
| `Dir$(` | fsops | 0 / 3 |
| `Eof(` | file |  |
| `Epoch(` | timing | 0 / 2 |
| `Eval(` | strings | 0 / 9 |
| `Exp(` | numfun |  |
| `Field$(` | strings |  |
| `Fix(` | numfun |  |
| `Format$(` | convert |  |
| `Hex$(` | convert |  |
| `Inkey$` | console |  |
| `Input$(` | file |  |
| `Instr(` | strings, text |  |
| `Int(` | numfun |  |
| `INV` | expr |  |
| `JSON$(` | json |  |
| `LCase$(` | strings |  |
| `LCompare(` | longstr |  |
| `Left$(` | strings |  |
| `Len(` | strings |  |
| `LGetByte(` | longstr |  |
| `LGetStr$(` | longstr |  |
| `LInStr(` | longstr, text |  |
| `LLen(` | longstr |  |
| `Loc(` | comms, file |  |
| `Lof(` | comms, file |  |
| `Log(` | numfun |  |
| `Max(` | numfun |  |
| `Min(` | numfun |  |
| `MM.CMDLINE$` | program |  |
| `MM.DEVICE$` | mminfo |  |
| `MM.ERRLINE` | mminfo |  |
| `MM.ERRMSG$` | errors |  |
| `MM.ERRNO` | errors |  |
| `MM.FONTHEIGHT` | prims, screen |  |
| `MM.FONTWIDTH` | prims, screen |  |
| `MM.HRES` | prims, screen |  |
| `MM.I2C` | comms |  |
| `MM.Info(` | mminfo | 25 / 118 |
| `MM.VER` | mminfo |  |
| `MM.VRES` | prims, screen |  |
| `MM.WATCHDOG` | mminfo |  |
| `MOD` | expr |  |
| `Not` | expr |  |
| `Oct$(` | convert |  |
| `OR` | expr |  |
| `Peek(` | memory | 7 / 23 |
| `Pi` | numfun |  |
| `Pos` | print |  |
| `Pulsin(` | pins |  |
| `Rad(` | numfun |  |
| `RGB(` | prims, screen | 0 / 26 |
| `Right$(` | strings |  |
| `Rnd` | numfun |  |
| `Sgn(` | numfun |  |
| `Sin(` | numfun |  |
| `Space$(` | strings |  |
| `Sqr(` | numfun |  |
| `Step` | flow |  |
| `Str$(` | convert |  |
| `Str2bin(` | convert | 10 / 11 |
| `String$(` | strings |  |
| `Tab(` | print |  |
| `Tan(` | numfun |  |
| `Then` | flow, kernel |  |
| `To` | flow |  |
| `Trim$(` | strings |  |
| `UCase$(` | strings |  |
| `Until` | flow |  |
| `Val(` | convert |  |
| `XOR` | expr |  |
| `\` | expr |  |
| `^` | expr |  |

## Sub-keywords not yet named, for the covered keywords

- `Blit`: 2, CLOSE ALL, COMPRESSED, COPY, FLASH, FRAMEBUFFER, HIDE, HIDE ALL, HIDE SAFE, INTERRUPT, LOAD, LOADARRAY, LOADBMP, LOADPNG, MEMORY, MOVE, NEXT, NOINTERRUPT, NOSTINTERRUPT, OFF, RESIZE, RESTORE, SCROLL, SCROLLR, SET TRANSPARENT, SHOW, SHOW SAFE, STATIC, STATIC CLEAR, STINTERRUPT, SWAP, TRANSPARENCY
- `Box`: AND_PIXELS, FRAMEBUFFER, OR_PIXELS, XOR_PIXELS
- `Call`: FLOAT, INTEGER, STRING
- `Chain`: DEFINE
- `Colour`: MAP
- `Continue`: DO
- `Dim`: FLOAT, INTEGER, STRING
- `End`: COLOR, COLOUR, HIDE, LINK MOUSE, LOAD, NOEND, OFF, ON, SHOW, UNLINK MOUSE
- `Flash`: ALL, DISK LOAD, ERASE ALL, LOAD, LOAD IMAGE, O, OVERWRITE, RUN
- `Framebuffer`: 2, AFFINE, B, BACKUP, CLOSE, COPY, CREATE, CREATE 2, F, L, LAYER, LAYER TOP, MERGE, RESTORE, SPAN, T, WAIT, WARPH, WARPV, WINDOW, WRITE
- `I2C2`: READ
- `Kill`: ALL
- `Library`: DISK LOAD, DISK SAVE, LIST ALL, O, OVERWRITE, RAM
- `Line`: AA, GRAPH, PLOT
- `List`: ALL, COLLISIONS, COLOR, COLOUR, COMMANDS, COMMANDS V, FILES, FLASH, FLASH ALL, FUNCTIONS, FUNCTIONS V, HIDE, LINK MOUSE, LOAD, NAME, OFF, ON, OPTIONS, PAGES, PINS, PROFILE, PROFILE CSV, SHOW, SIZE, TIME, TYPE, UNLINK MOUSE, VARIABLES
- `Load`: BMP, CONTEXT, DATA, FONT, GIF, IMAGE, JPG, KEEP, PNG
- `Local`: FLOAT, INTEGER, STRING
- `LongString`: AES128, BASE64, DECODE, DECRYPT CBC, DECRYPT CTR, DECRYPT ECB, ENCODE, ENCRYPT CBC, ENCRYPT CTR, ENCRYPT ECB, LOAD, PRINT
- `Math`: ABS, ACOS, ACOSH, AES128, ARG, ASIN, ASINH, ATAN, ATANH, BASE64, CARG, CHI, CHI_P, CLAMP, CONJ, COS, CPLX, CRC12, CROSSING, C_MULT, DECODE, DECRYPT CBC, DECRYPT CTR, DECRYPT ECB, DIV, ENCODE, ENCRYPT CBC, ENCRYPT CTR, ENCRYPT ECB, EXP, FFT, HEX, IMAG, INIT, INTERPOLATE, INVERSE, LOG, MADGWICK, MAHONY, MOD, MUL, M_PRINT, PHASE, PID, POLAR, POW, POWER, PROJ, Q_CREATE, Q_EULER, Q_INVERT, Q_MULT, Q_ROTATE, Q_VECTOR, RANDOMIZE, REAL, SENSORFUSION, SHIFT, SIN, SINC, SQRT, START, STOP, SUB, TAN, U, V_MULT, V_PRINT, V_ROTATE, WINDOW
- `On`: ABORT, CLEAR, IGNORE, RESTART, SKIP
- `Option`: 2, 3, 4, 8, ANGLE, AUDIO, AUTORUN, BAUDRATE, BLUETOOTH, BMP, BOTH, BREAK, CACHE DEBUG, CACHE SUB, CASE, COLOR, COLORCODE, COLOUR, COLOURCODE, CR, CRLF, DAC, DEFAULT, DEFAULT COLORS, DEFAULT COLOURS, DEGREES, DISABLE, DOWN, ENABLE, ESCAPE, EXPLICIT, F11, F12, FLOAT, FORMAT, HIDE, INTEGER, LEGACY, LF, LINK MOUSE, LOAD, LOCAL VARIABLES, LOGGING, LOWER, NOCHECK, NONE, NORESET, OFF, ON, ONLY, PIN, PNG, PRINTSCREEN, RADIANS, RADIO, REVERSE, SCREEN KEYBOARD, SEARCH PATH, SHOW, STATUS, STRING, SYMBOLS, TAB, TCP SERVER PORT, TELNET CONSOLE, TFTP, TITLE, TRACECACHE, UDP SERVER PORT, UNLINK MOUSE, UP, UPPER, VCC, WEB, WEB MESSAGES, WIFI, Y_AXIS
- `Pixel`: FILL, FRAMEBUFFER
- `Play`: ARRAY, BBC ENVELOPE, BBC SOUND, CLOSE, CMD, EFFECT, FLAC, LOAD SOUND, MIDI, MIDIFILE, MODFILE, MODSAMPLE, MP3, NEXT, NOTE, OFF, ON, OPL, PAUSE, PHONETIC, PREVIOUS, RELEASE, RESET, RESUME, SAMPLE, SOUND, TEST, TTS, WAV, WRITE
- `Poke`: DISPLAY, HRES, VARTBL, VRES
- `PWM`: STOP
- `Read`: RESTORE, SAVE
- `ReDim`: PRESERVE
- `RUN`: AS, CAT, COLOR, DEFINE, ELSE, ELSE IF, END IF, EXIT DO, PIXEL FAST, WII
- `Save`: CLEAR, COMPRESSED IMAGE, CONTEXT, DATA, IMAGE, PNG
- `Select Case`: IS
- `Servo`: OFF, STOP
- `SetPin`: 0, CIN, FFIN, FIN, INTB, INTL, IR, OC, OOUT, PIN, PULLDOWN, PULLUP
- `SetTick`: FAST, RESUME
- `SPI`: READ, WRITE
- `Sprite`: 2, A, B, C, CAMA, CAMX, CAMY, CASTDIST, CASTSIDE, CASTWALL, CASTX, CASTY, CELL, COLLISION, COMPRESSED, D, DEFINE, DIST, DOOR, E, FLASH, FRAMEBUFFER, H, HIDE SAFE, INTERRUPT, L, LOAD, LOADBMP, LOADPNG, MAPH, MAPW, MEMORY, N, NOINTERRUPT, NOSTINTERRUPT, OBJECT, OFF, RAY, RESIZE, S, SCROLL, SCROLLR, SET TRANSPARENT, SPRITES, SPRITEX, SPRITEY, ST, STINTERRUPT, T, TRANSPARENCY, V, W, WALL, X, Y
- `SQL`: LONGSTRING
- `Static`: FLOAT, INTEGER, STRING
- `Struct`: CLEAR, COPY, EXTRACT, FIND, INSERT, LOAD, OFFSET, PRINT, SAVE, SIZEOF, SORT, SWAP, TYPE
- `Thread`: EXIT, FLAG, HOLD, LIST, LOCALS, LOCK, NEST, PAUSE, PRIORITY, RELEASE, RESUME, SIZE, SLICE, START, STOP, UNLOCK, WAIT, YIELD
- `User`: CLOSE, LOAD
- `Bin2str$(`: BIG, DOUBLE, INT16, INT32, INT64, INT8, SINGLE, UINT16, UINT32, UINT64, UINT8
- `DateTime$(`: NOW, UTC
- `Day$(`: NOW
- `Dir$(`: ALL, DIR, FILE
- `Epoch(`: NOW, UTC
- `Eval(`: AS, CAT, COLOR, ELSE, ELSE IF, END IF, EXIT DO, PIXEL FAST, WII
- `MM.Info(`: ANGLE, ARG, AUDIO, AUTORUN, BASE, BBC BUFFER, BCOLOR, BLUETOOTH, BOOT, BOOT COUNT, BREAK, CALLTABLE, CODE SIZE, COMPILE, CONSOLE, CONSOLE PORT, CPUSPEED, DEFAULT, DIRECTORY, DISPLAY, EXPLICIT, FCOLOR, FLASH ADDRESS, FONT, FONT ADDRESS, FONT POINTER, FRAMEBUFFER, FRAMEH, FRAMEV, FREE, HARDWARE, HEAPEND, HEAPI, HEAPS, HEIGHT, HPOS, I2C, ID, ID48, IHEAP, IP ADDRESS, KEYBOARD, LCDPANEL, LEGACY, LINES, LOCK, MAX CONNECTIONS, MAX GP, MAX PAGES, MAX VARS, MINHEAP, MODIFIED, MOUSE, ONEWIRE, OVERRUN, PAGE ADDRESS, PLATFORM, PROFILING, PROGRAM, PSRAM SIZE, RESET, RTC, SAMPLE PLAYING, SDCARD, SEARCH PATH, SHEAP, SSID, STACK, STACK FREE, STACK LOW, SYSTEM HEAP, SYSTEM I2C, TCP PORT, TCP REQUEST, TCPIP STATUS, TELNET, THREAD, TILE HEIGHT, TIMEZONE, TRACK, UDP PORT, USB, USB PID, USB VID, USBDRIVE, USBKEYBOARD, VARCNT, VPOS, WIDTH, WIFI STATUS, WRITE PAGE, WRITEBUFF, Y_AXIS
- `Peek(`: A, ACTIVE, BP, BUFFER, CFUNADDR, INT8, PROGMEM, SP, STATUS, STEPPER, VARHEADER, VARTBL, WP, X, Y, Z
- `RGB(`: BEIGE, BLACK, BLUE, BROWN, CERULEAN, COBALT, CYAN, FUCHSIA, GOLD, GRAY, GREEN, GREY, LIGHTGRAY, LIGHTGREY, LILAC, MAGENTA, MIDGREEN, MYRTLE, NOTBLACK, ORANGE, PINK, RED, RUST, SALMON, WHITE, YELLOW
- `Str2bin(`: UINT64
