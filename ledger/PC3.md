# Coverage ledger: PC3 (8.00.00RC3)

348 keywords: 236 covered by a module, 29 classed as not machine-testable, **83 with nothing**.
1871 sub-keywords known from the source (a superset: no build has them all); 141 named by a module.

## With nothing

`.side set`  `.wrap`  `.wrap target`  `ADC`  `Arc`  `Astro`  `Autosave`  `Bezier`  `Bitstream`  `Blit Memory`  `Calc`  `Clear`  `CMM2 Load`  `CMM2 Run`  `Colour Map`  `Configure`  `CtrlVal(`  `DefineFont`  `Device`  `Draw3D`  `Drive`  `End DefineFont`  `Files`  `Fill`  `Flag(`  `Flags`  `Frame`  `GUI`  `I2C`  `In`  `Interrupt`  `IReturn`  `IRQ`  `IRQ CLEAR`  `IRQ NEXT`  `IRQ NOWAIT`  `IRQ PREV`  `IRQ SET`  `IRQ WAIT`  `Keyboard`  `LMid(`  `Location`  `Mandelbrot`  `Map`  `Memory`  `New`  `Nop`  `OneShot`  `Out`  `Ram`  `Randomize`  `Ray`  `RESOLUTION`  `RTC`  `SPI2`  `Star`  `SYNC`  `TILE`  `Tilemap`  `Trace`  `Turtle`  `Wait`  `WatchDog`  `WEB`  `ZModem`  `@(`  `Click(`  `GetScanLine`  `LInput(`  `MM.ADDRESS$`  `MM.CODE`  `MM.DISPLAY`  `MM.FLAGS`  `MM.HEIGHT`  `MM.HPOS`  `MM.MESSAGE$`  `MM.ONEWIRE`  `MM.PERSISTENT`  `MM.TOPIC$`  `MM.USB`  `MM.VPOS`  `MM.WIDTH`  `MsgBox(`

## Not machine-testable

| keyword | reason |
|---|---|
| `Bluetooth` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Camera` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `CPU` | ends or restarts the session: exercised by the flashing step and the upgrade test, not by a module |
| `Edit` | works a person's screen and keyboard: the editor and file manager have their own on-demand suite (tests/editor in the CMM2 tree); nothing yet on the PicoMite |
| `Edit File` | works a person's screen and keyboard: the editor and file manager have their own on-demand suite (tests/editor in the CMM2 tree); nothing yet on the PicoMite |
| `FM` | works a person's screen and keyboard: the editor and file manager have their own on-demand suite (tests/editor in the CMM2 tree); nothing yet on the PicoMite |
| `Gamepad` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Help` | works a person's screen and keyboard: the editor and file manager have their own on-demand suite (tests/editor in the CMM2 tree); nothing yet on the PicoMite |
| `Humid` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `I2CLCD` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `IR` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Keypad` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `LCD` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Mouse` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `OneWire` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Slew` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Stepper` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `TEMPR START` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `TMC22xx` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Update Firmware` | ends or restarts the session: exercised by the flashing step and the upgrade test, not by a module |
| `Wii` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Wii Classic` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Wii Nunchuck` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `WS2812` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Distance(` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `GPS(` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `KeyDown(` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `TEMPR(` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |
| `Touch(` | needs an attached device the bench does not have (a sensor, a controller, a panel, a motor driver) |

## Covered

| keyword | modules | sub-keywords named / known |
|---|---|---|
| `*/` | comments |  |
| `.end program` | pio |  |
| `.label` | pio |  |
| `.line` | pio |  |
| `.program` | pio |  |
| `/*` | comments |  |
| `Array Add` | arrays |  |
| `Array Insert` | arrays |  |
| `Array Set` | arrays |  |
| `Array Slice` | arrays |  |
| `Bit(` | strings |  |
| `Blit` | blit | 3 / 19 |
| `Box` | prims |  |
| `Byte(` | strings |  |
| `Call` | subfun |  |
| `Case` | flow |  |
| `Case Else` | flow |  |
| `Cat` | strings | 0 / 1 |
| `Chain` | program | 0 / 1 |
| `Chdir` | fsops, runner |  |
| `Circle` | prims | 0 / 1 |
| `Close` | comms, file | 0 / 1 |
| `CLS` | modes, prims, screen |  |
| `Color` | screen |  |
| `Colour` | screen |  |
| `Const` | vars |  |
| `Continue` | flow | 0 / 1 |
| `Copy` | fsops | 0 / 4 |
| `CSub` | csub |  |
| `Data` | data |  |
| `Date$` | timing |  |
| `Dim` | kernel, vars | 0 / 3 |
| `Do` | flow | 0 / 1 |
| `Else` | flow, kernel | 0 / 1 |
| `Else If` | flow | 0 / 1 |
| `ElseIf` | flow | 0 / 1 |
| `End` | kernel | 0 / 1 |
| `End CSub` | csub |  |
| `End Function` | kernel, subfun |  |
| `End If` | flow |  |
| `End Select` | flow |  |
| `End Sub` | kernel, subfun |  |
| `End Type` | b_struct |  |
| `EndIf` | flow, kernel |  |
| `Erase` | vars |  |
| `Error` | errors, kernel |  |
| `Execute` | syntax | 0 / 2 |
| `Exit` | flow |  |
| `Exit Do` | flow |  |
| `Exit For` | flow |  |
| `Exit Function` | subfun |  |
| `Exit Sub` | subfun |  |
| `Flash` | flash | 4 / 14 |
| `Flush` | file |  |
| `Font` | screen |  |
| `For` | flow | 0 / 1 |
| `FRAMEBUFFER` | prims | 0 / 14 |
| `Function` | kernel, subfun |  |
| `GoSub` | flow |  |
| `GoTo` | flow |  |
| `I2C2` | comms | 4 / 9 |
| `If` | flow, kernel |  |
| `Inc` | strings | 0 / 1 |
| `Input` | console, file |  |
| `Jmp` | pio | 0 / 20 |
| `Kill` | file, fsops | 0 / 1 |
| `Let` | arrays, syntax |  |
| `Library` | library | 4 / 13 |
| `Line` | prims | 0 / 3 |
| `Line Input` | console, file |  |
| `List` | runner | 0 / 9 |
| `Load` | runner | 0 / 7 |
| `Local` | subfun, vars | 0 / 3 |
| `LongString` | longstr |  |
| `Loop` | flow | 0 / 1 |
| `Math` | math | 36 / 106 |
| `MID$(` | strings |  |
| `Mkdir` | fsops, runner |  |
| `MODE` | modes |  |
| `Mov` | pio | 0 / 20 |
| `Next` | flow | 0 / 1 |
| `On` | flow, kernel | 2 / 8 |
| `Open` | comms, file | 0 / 1 |
| `Option` | kernel | 2 / 269 |
| `Pause` | timing |  |
| `Pin(` | analog, pins | 0 / 2 |
| `PIO` | pio | 8 / 34 |
| `Pixel` | modes, prims |  |
| `Play` | audio | 3 / 31 |
| `Poke` | memory | 6 / 10 |
| `Polygon` | prims |  |
| `Port(` | pins |  |
| `Print` | file, kernel, print |  |
| `Pull` | pio | 0 / 20 |
| `Pulse` | pins |  |
| `Push` | pio | 0 / 20 |
| `PWM` | c_pwm, pwm | 1 / 2 |
| `RBox` | prims |  |
| `Read` | data | 0 / 2 |
| `ReDim` | vars | 0 / 1 |
| `Rem` | syntax |  |
| `Rename` | fsops |  |
| `Restore` | data |  |
| `Return` | flow |  |
| `Rmdir` | fsops |  |
| `Run` | loader, program, runner, services, zipapp | 0 / 1 |
| `Save` | runner | 0 / 7 |
| `Seek` | file |  |
| `Select Case` | flow | 0 / 1 |
| `Servo` | c_pwm | 0 / 1 |
| `Set` | pio | 0 / 20 |
| `SetPin` | pins | 7 / 52 |
| `SetTick` | timing |  |
| `Sort` | vars |  |
| `SPI` | comms, spi_after_sd | 2 / 4 |
| `Sprite` | sprites | 16 / 63 |
| `SQL` | sql |  |
| `Static` | vars | 0 / 3 |
| `Struct` | b_arraycopystruct, b_mathstruct, b_nestedstruct, b_struct, b_structparam |  |
| `Sub` | kernel, subfun |  |
| `Text` | prims |  |
| `Thread` | t_args, t_bind_p, t_cond_p, t_data, t_end, t_error, t_eval, t_exitint, t_fail, t_locals_p, t_lock_p, t_loops, t_mainend, t_many_p, t_mutex, t_pack, t_pause, t_prio, t_priolist, t_queue_p, t_rot, t_slice, t_stop_p, t_stopcut, t_temp, t_tick, t_wait, t_yield | 0 / 18 |
| `Time$` | timing |  |
| `Timer` | timing |  |
| `Triangle` | prims | 0 / 2 |
| `Type` | b_arraycopystruct, b_mathstruct, b_nestedstruct, b_struct, b_structparam |  |
| `User` | usermod | 0 / 2 |
| `VAR` | savedvars | 3 / 3 |
| `While` | flow | 0 / 1 |
| `XModem` | runner | 0 / 1 |
| `*` | expr |  |
| `+` | expr |  |
| `/` | expr |  |
| `<` | expr |  |
| `<<` | expr |  |
| `<=` | expr |  |
| `<>` | expr |  |
| `=` | expr |  |
| `=<` | expr |  |
| `=>` | expr |  |
| `>` | expr |  |
| `>=` | expr |  |
| `>>` | expr |  |
| `Abs(` | numfun |  |
| `ACos(` | numfun |  |
| `And` | expr |  |
| `As` | subfun |  |
| `Asc(` | convert |  |
| `ASin(` | numfun |  |
| `Atan2(` | numfun |  |
| `Atn(` | numfun |  |
| `base$(` | convert |  |
| `Bin$(` | convert |  |
| `Bin2str$(` | convert | 0 / 11 |
| `Bound(` | vars |  |
| `Choice(` | strings | 0 / 1 |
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
| `Eval(` | strings | 0 / 1 |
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
| `Json$(` | json |  |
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
| `MM.ErrLine` | mminfo |  |
| `MM.ErrMsg$` | errors |  |
| `MM.Errno` | errors |  |
| `MM.FONTHEIGHT` | prims, screen |  |
| `MM.FONTWIDTH` | prims, screen |  |
| `MM.HRES` | prims, screen |  |
| `MM.I2C` | comms |  |
| `MM.Info$(` | mminfo |  |
| `MM.Info(` | mminfo | 24 / 120 |
| `MM.VER` | mminfo |  |
| `MM.VRES` | prims, screen |  |
| `MM.WATCHDOG` | mminfo |  |
| `Mod` | expr |  |
| `Not` | expr |  |
| `Oct$(` | convert |  |
| `Or` | expr |  |
| `Peek(` | memory | 6 / 22 |
| `Pi` | numfun |  |
| `Pos` | print |  |
| `Pulsin(` | pins |  |
| `Rad(` | numfun |  |
| `RGB(` | prims, screen | 0 / 25 |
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
| `Trim$(` | strings | 0 / 3 |
| `UCase$(` | strings |  |
| `Until` | flow |  |
| `Val(` | convert |  |
| `Xor` | expr |  |
| `\` | expr |  |
| `^` | expr |  |

## Sub-keywords not yet named, for the covered keywords

- `Blit`: 2, A, B, COMPRESSED, F, FLASH, FRAMEBUFFER, L, LOAD, LOADBMP, MEMORY332, MERGE, N, R, RESIZE, T
- `Cat`: NOEND
- `Chain`: NOEND
- `Circle`: F
- `Close`: GPS
- `Continue`: DO
- `Copy`: A2A, A2B, B2A, B2B
- `Dim`: FLOAT, INTEGER, STRING
- `Do`: NOEND
- `Else`: NOEND
- `Else If`: NOEND
- `ElseIf`: NOEND
- `End`: NOEND
- `Execute`: BITBANG, RUN
- `Flash`: ALL, DISK LOAD, ERASE ALL, LOAD, LOAD IMAGE, MODBUFF LOAD, O, OVERWRITE, RUN, UF2
- `For`: NOEND
- `FRAMEBUFFER`: A, B, CLOSE, COPY, CREATE, F, L, LAYER, MERGE, N, R, SYNC, WAIT, WRITE
- `I2C2`: READ, SLAVE CLOSE, SLAVE OPEN, SLAVE READ, SLAVE WRITE
- `Inc`: NOEND
- `Jmp`: 0, ASSEMBLE, CLEAR, CONFIGURE, DMA RX, DMA TX, EXECUTE, INIT MACHINE, INTERRUPT, MAKE RING BUFFER, OFF, PROGRAM, PROGRAM LINE, READ, SET BASE, START, STOP, SYNC, WRITE, WRITEFIFO
- `Kill`: ALL
- `Library`: BITBANG, DISK LOAD, DISK SAVE, LIST ALL, O, OFF, OVERWRITE, RAM, SYMBOLS
- `Line`: AA, GRAPH, PLOT
- `List`: ALL, COLLISIONS, COMMANDS, FUNCTIONS, OPTIONS, PINS, SYSTEM I2C, TYPE, VARIABLES
- `Load`: BMP, CONTEXT, DATA, IMAGE, JPG, KEEP, PNG
- `Local`: FLOAT, INTEGER, STRING
- `Loop`: NOEND
- `Math`: ABS, ACOS, ACOSH, AES128, ARG, ASIN, ASINH, ATAN, ATANH, BASE64, CARG, CHI, CHI_P, CLAMP, CONJ, COS, CPLX, CRC12, CROSSING, C_MULT, DECODE, DECRYPT CBC, DECRYPT CTR, DECRYPT ECB, DIV, ENCODE, ENCRYPT CBC, ENCRYPT CTR, ENCRYPT ECB, EXP, FFT, HEX, IMAG, INIT, INTERPOLATE, INVERSE, LOG, MADGWICK, MAHONY, MOD, MUL, M_PRINT, PHASE, PID, POLAR, POW, POWER, PROJ, Q_CREATE, Q_EULER, Q_INVERT, Q_MULT, Q_ROTATE, Q_VECTOR, RANDOMIZE, REAL, SENSORFUSION, SHIFT, SIN, SINC, SQRT, START, STOP, SUB, TAN, U, V_MULT, V_PRINT, V_ROTATE, WINDOW
- `Mov`: 0, ASSEMBLE, CLEAR, CONFIGURE, DMA RX, DMA TX, EXECUTE, INIT MACHINE, INTERRUPT, MAKE RING BUFFER, OFF, PROGRAM, PROGRAM LINE, READ, SET BASE, START, STOP, SYNC, WRITE, WRITEFIFO
- `Next`: NOEND
- `On`: ABORT, CLEAR, IGNORE, PS2, RESTART, SKIP
- `Open`: GPS
- `Option`: 1024, 1024X600, 1024X768, 1280, 1280X720, 2, 3, 4, 640, 640X480, 720, 720X400, 720X576, 8, 800, 800X480, 800X600, 848, 848X480, ANGLE, AUDIO, AUTOREFRESH, AUTORUN, B, BACKLIGHT KBD, BACKLIGHT LCD, BAUDRATE, BE, BLACK, BLUE, BLUETOOTH, BMP, BOTH, BR, BREAK, BROWN, CASE, CDC POLL RATE, CERULEAN, CMM1.5, COBALT, COLORCODE, COLOURCODE, COMBINED CS, COMPILE, CONSOLE, CONTINUATION LINES, COUNT, CPUSPEED, CYAN, CYW43 PINS, DEFAULT, DEFAULT COLORS, DEFAULT COLOURS, DEFAULT MODE, DEGREES, DISABLE, DISK LOAD, DISK SAVE, DISPLAY, ENABLE, ES, ESCAPE, EXPLICIT, F1, F5, F6, F7, F8, F9, FAST, FAST AUDIO, FLOAT, FORMAT, FR, FT6336, FUCHSIA, GAMEMITE, GC9A01, GPS, GR, GREEN, GT911, GUI CONTROLS, HDMI PINS, HDMIBASIC, HDMIUSB, HDMIUSBI2S, HEARTBEAT, I2C, I2S, ILI9163, ILI9341, ILI9341BUFF, ILI9341_16, ILI9341_8, ILI9481, ILI9481IPS, ILI9486_16, ILI9488, ILI9488BUFF, ILI9488P, ILI9488PBUFF, ILI9488W, ILI9488WBUFF, INTEGER, INVERT, IPS_4_16, IT, KEYBOARD, KEYBOARD PINS, KEYBOARD REPEAT, L, LANDSCAPE, LCD SPI, LCD320, LCDPANEL, LCDPANEL CONSOLE, LCDPANEL NOCONSOLE, LEGACY, LILAC, LIST, LOCAL KEYBOARD, LOCAL VARIABLES, LOGGING, LOWER, MAGENTA, MIDGREEN, MODBUFF, MOUSE, MOUSE SENSITIVITY, MYRTLE, N5110, NOCHECK, NONE, NORESET, NOSCROLL, OFF, OLIMEX, OLIMEXUSB, ON, ONLY, P, PALM PICO, PFM, PICO, PICO BACKPACK, PICO COMPUTER, PICO COMPUTER 3, PICO PALM, PICO PLUS 2, PICOCALC, PICOMITE, PICOMITEVGA V1.0, PICOMITEVGA V1.1, PICORESTOUCHLCD2.8, PICORESTOUCHLCD3.5, PIN, PLATFORM, PNG, PORTRAIT, POWER, PRINTSCREEN, PROFILING, PS2 PINS, PSRAM PIN, PWM, RADIANS, RADIO, RED, RESET, RESOLUTION, RL, RLANDSCAPE, RP, RP2040GEEK, RP2040LCD0.96, RP2040LCD1.28, RP2350PC, RPORTRAIT, RTC AUTO, RUST, SAMPLE, SCREEN, SCREEN KEYBOARD, SDCARD, SDIO, SERIAL, SERIAL CONSOLE, SHADOW, SLOW, SPI, SSD1306I2C, SSD1306I2C32, SSD1306SPI, SSD1331, SSD1963_4, SSD1963_4_16, SSD1963_5, SSD1963_5A, SSD1963_5A_16, SSD1963_5_12BUFF, SSD1963_5_16, SSD1963_5_16BUFF, SSD1963_5_BUFF, SSD1963_7, SSD1963_7A, SSD1963_7A_16, SSD1963_7_12BUFF, SSD1963_7_16, SSD1963_7_16BUFF, SSD1963_7_BUFF, SSD1963_8, SSD1963_8_16, ST7365P, ST7365PBUFF, ST7735, ST7735S, ST7735S_W, ST7789, ST7789_135, ST7789_320, ST7789_320BUFF, ST7796S, ST7796SBUFF, ST7796SP, ST7796SPBUFF, ST7920, STRING, SWEETIEPI, SYMBOLS, SYSTEM I2C, SYSTEM SPI, TAB, TCP SERVER PORT, TELNET CONSOLE, TEST, TFTP, TITLE, TOUCH, UDP SERVER PORT, UK, UPPER, US, USB EDITION V1.0, USER, VCC, VGA BASIC, VGA DESIGN 1, VGA DESIGN 2, VGA PINS, VGA222_320, VGA222_320X240, VGA222_360, VGA222_360X200, VGA222_640, VGA222_640X480, VGA222_720, VGA222_720X400, VIRTUAL_C, VIRTUAL_M, VS1053, WEB, WEB MESSAGES, WHITE, WIFI, YELLOW
- `Pin(`: BOOTSEL, TEMP
- `PIO`: .WRAP, .WRAP TARGET, 0, CONFIGURE, DMA RX, DMA RX POINTER, DMA TX, DMA TX POINTER, EXECCTRL, EXECUTE, FDEBUG, FLEVEL, FSTAT, INTERRUPT, MAKE RING BUFFER, NEXT LINE, OFF, PINCTRL, PROGRAM, READFIFO, RX, SET BASE, SHIFTCTRL, SYNC, TX, WRITEFIFO
- `Play`: ARRAY, BBC ENVELOPE, BBC SOUND, CLOSE, CMD, CONTINUE, FLAC, HALT, LOAD SOUND, MIDI, MIDIFILE, MODFILE, MODSAMPLE, MP3, NEXT, NOTE, O, OFF, ON, PAUSE, PREVIOUS, RELEASE, RESUME, SAMPLE, SOUND, STREAM, TEST, WAV
- `Poke`: DISPLAY, HRES, VARTBL, VRES
- `Pull`: 0, ASSEMBLE, CLEAR, CONFIGURE, DMA RX, DMA TX, EXECUTE, INIT MACHINE, INTERRUPT, MAKE RING BUFFER, OFF, PROGRAM, PROGRAM LINE, READ, SET BASE, START, STOP, SYNC, WRITE, WRITEFIFO
- `Push`: 0, ASSEMBLE, CLEAR, CONFIGURE, DMA RX, DMA TX, EXECUTE, INIT MACHINE, INTERRUPT, MAKE RING BUFFER, OFF, PROGRAM, PROGRAM LINE, READ, SET BASE, START, STOP, SYNC, WRITE, WRITEFIFO
- `PWM`: SYNC
- `Read`: RESTORE, SAVE
- `ReDim`: PRESERVE
- `Run`: DEFINE
- `Save`: CLEAR, COMPRESSED IMAGE, CONTEXT, DATA, IMAGE, PERSISTENT, PNG
- `Select Case`: IS
- `Servo`: OFF
- `Set`: 0, ASSEMBLE, CLEAR, CONFIGURE, DMA RX, DMA TX, EXECUTE, INIT MACHINE, INTERRUPT, MAKE RING BUFFER, OFF, PROGRAM, PROGRAM LINE, READ, SET BASE, START, STOP, SYNC, WRITE, WRITEFIFO
- `SetPin`: 0, CIN, COM1, COM2, FFIN, FIN, HEARTBEAT, I2C, I2C2, INT, INTB, INTL, IR, PIN, PIO0, PIO1, PIO2, PULLDOWN, PULLUP, PWM0A, PWM0B, PWM10A, PWM10B, PWM11A, PWM11B, PWM1A, PWM1B, PWM2A, PWM2B, PWM3A, PWM3B, PWM4A, PWM4B, PWM5A, PWM5B, PWM6A, PWM6B, PWM7A, PWM7B, PWM8A, PWM8B, PWM9A, PWM9B, SPI, SPI2
- `SPI`: READ, WRITE
- `Sprite`: A, B, C, CAMA, CAMX, CAMY, CASTDIST, CASTSIDE, CASTWALL, CASTX, CASTY, CELL, COLLISION, D, DEFINE, DIST, DOOR, E, H, HIDE SAFE, INTERRUPT, L, LOAD, LOADBMP, LOADPNG, MAPH, MAPW, N, NOINTERRUPT, NOSTINTERRUPT, OBJECT, OFF, RAY, S, SCROLL, SET TRANSPARENT, SPRITES, SPRITEX, SPRITEY, ST, STINTERRUPT, T, V, W, WALL, X, Y
- `Static`: FLOAT, INTEGER, STRING
- `Thread`: EXIT, FLAG, HOLD, LIST, LOCALS, LOCK, NEST, PAUSE, PRIORITY, RELEASE, RESUME, SIZE, SLICE, START, STOP, UNLOCK, WAIT, YIELD
- `Triangle`: RESTORE, SAVE
- `User`: CLOSE, LOAD
- `While`: NOEND
- `XModem`: NOEND
- `Bin2str$(`: BIG, DOUBLE, INT16, INT32, INT64, INT8, SINGLE, UINT16, UINT32, UINT64, UINT8
- `Choice(`: NOEND
- `DateTime$(`: NOW, UTC
- `Day$(`: NOW
- `Dir$(`: ALL, DIR, FILE
- `Epoch(`: NOW, UTC
- `Eval(`: BITBANG
- `MM.Info(`: ADC, ADC DMA, ANGLE, ARG, AUDIO, AUTOREFRESH, AUTORUN, BASE, BATTERY, BBC BUFFER, BCOLOR, BIOS, BLUETOOTH, BOOT, BOOT COUNT, BREAK, CALLTABLE, CHARGING, CHEAPMAX, CHEAPTOTAL, COMPILE, CONSOLE, CPUSPEED, DEBUG, DEFAULT, EXPLICIT, FCOLOR, FLASH ADDRESS, FLASH SIZE, FLASHTOP, FONT, FONT ADDRESS, FONT POINTER, FREE, HEAPEND, HEIGHT, HPOS, ID, INTERRUPTS, IP ADDRESS, KEYBOARD, LCD320, LCDPANEL, LOCK, MAX CONNECTIONS, MAX GP, MAX VARS, MODBUFF ADDRESS, MODIFIED, ONEWIRE, PERSISTENT, PIO RX DMA, PIO TX DMA, PLATFORM, PROGRAM, PS2, PSRAM SIZE, PWM COUNT, PWM DUTY, PWM SLICE, SCREENBUFF, SCROLL, SDCARD, SERIAL, SPEAKER, SPI SPEED, SSID, STACK, STACK FREE, STACKPEAK, SYSTEM HEAP, SYSTEM I2C, SYSTICK, TCP PORT, TCP REQUEST, TCPIP STATUS, TELNET, THREAD, TILE HEIGHT, TIMEZONE, TLSHEAP, TLSHEAPERR, TLSHEAPMAX, TOUCH, TRACK, UDP PORT, USB, USB PID, USB VID, USBDRIVE, VALID CPUSPEED, VARCNT, VPOS, WIDTH, WIFI STATUS, WRITEBUFF
- `Peek(`: A, ACTIVE, BP, BUFFER, CFUNADDR, INT8, PROGMEM, SP, STATUS, STEPPER, VARHEADER, VARTBL, WP, X, Y, Z
- `RGB(`: BEIGE, BLACK, BLUE, BROWN, CERULEAN, COBALT, CYAN, FUCHSIA, GOLD, GRAY, GREEN, GREY, LIGHTGRAY, LIGHTGREY, LILAC, MAGENTA, MIDGREEN, MYRTLE, ORANGE, PINK, RED, RUST, SALMON, WHITE, YELLOW
- `Str2bin(`: UINT64
- `Trim$(`: B, L, R
