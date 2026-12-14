# MMBasic conformance suite

One suite for the PicoMite and the Colour Maximite 2. The plan is in the CMM2 tree:
`D:\Dropbox\VSCode-STM32\CMM2V1.5\docs\Conformance_Test_Plan.md`. This is phases 1 to 4 of it, as run on the PC3, the Palm Pico and the PicoCalc on 10 and 11 December 2026.

    python mmct.py run pc3                  the whole suite on the station stations/pc3.toml
    python mmct.py run pc3 --only file,fsops
    python mmct.py run pc3 --tier core      core, cap, native, net or borrowed (comma separated)
    python mmct.py run pc3 --build HDMIUSB --tier core    the station flashed with another build for now: checked
                                            against that build's keyword list (going through the variants)
    python mmct.py run pc3 --no-restart     without the CPU RESTART a run begins with
    python mmct.py run pc3 --port COM7      on that port, not the one the profile's USB identity finds
    python mmct.py card pc3                 the human check: test card, tone, a key (human/SHEET.md)
    python mmct.py reset pc3                the profile's reset command, for a board that no longer answers
    python mmct.py list                     the modules, what each needs and covers
    python native/build.py                  the native tier's images: svctest.app and its spoiled copies, the CSUBs
    python tools/abi.py lock                the services table's lock rewritten (at a release, on purpose)
    python mmct.py static                   tier 0: every build's surface file and the services table's lock, no board
    python mmct.py ledger PC3               every keyword of a build: covered, not testable, or nothing
    python tools/gen_surface.py             every build's commands and functions, from the source (about 3 minutes)
    python tools/inventory.py picomite      every keyword and sub-keyword the source reads (or cmm2)
    python mmct.py cmd pc3 "PRINT MM.VER"   commands at the station's prompt

The exit status is 0 when nothing is red. Each run writes `results/<station>_<time>/`: `SUMMARY.md`, `result.json`,
`surface.json` (the commands and functions the firmware lists) and `console.log` (everything the board said).

## What is here

| | |
|---|---|
| `mmct.py` | The runner. Needs Python 3.11 or later and pyserial. |
| `preamble.bas` | The assert routines (`ct_begin`, `ct_eq_i`, `ct_err` ...), added to the end of every module. |
| `kernel/k00.bas` | What the preamble relies on, compared with `k00.expected`. If it fails, the run stops. |
| `probe.bas` | Prints what the station has, for the capability set. |
| `core/` | Tier 1: the language and the file system. Every station. |
| `cap/` | Tier 2: what only some builds have. `prims.bas` draws in a framebuffer and reads it back. |
| `native/` | Tier 3: native code. `svctest.c` is a loadable program that tests the loader and the services table, run section by section by `loader.bas` and `services.bas`; `csub/*.c` become the CSUBs of `csub.bas` (generated from `csub.bas.in`); `usermod.bas` runs the SDK's USER module example; `zipapp.bas` and `sql.bas` run programs as shipped in the firmware tree. `build.py` makes `out/`. |
| `abi/` | The services table of each firmware as locked: `tools/abi.py`. |
| `net/` | Tier 4: the network, against the runner's own peer (`tools/peer.py`: one port, TCP lines echoed, UDP datagrams echoed and remembered, a 5000-byte file over HTTP, a TFTP client). `webclient.bas` is BASIC's WEB client commands; `appnet.bas` is the loader's socket services and curl as shipped. `tftp.bas` is the station's TFTP server with the peer as its client (the peer's `TFTP` command: files written and read back at once). A module that names `@PEERIP@` or `@PEERPORT@` makes the runner start the peer, on this PC's address on the station's network (or the profile's `peer_ip`). The PC's firewall must let Python listen. The peer takes port 47011, or the next ten up that is free, so two runs at once on this PC each have their own. Its TFTP client makes good a lost packet as a real client does (a request or a block sent again, a busy server waited out), and reports how often (`resent`, `busy`): a poor Wi-Fi link costs time, not the test. |
| `human/` | Tier 5: `testcard.bas` and the sheet a person ticks. |
| `borrowed.toml` | Programs in the firmware trees that already check themselves, run as they are. |
| `stations/` | One profile a station: port, family, the device name it must report, the test folder. |
| `xfail.toml` | The known failures, each with its reason. An entry's `station` and `test` may each be a list. |
| `manual.toml` | The keywords that cannot be machine-tested on the bench, each group with its reason. |
| `suite.toml` | Where the two firmware trees and ninja are. |
| `surface/<version>/` | Each build's command and token tables as its own compile flags give them (`gen_surface.py`), and `MATRIX.md`: the keywords that are not in every build. A run compares the board's LIST COMMANDS and LIST FUNCTIONS with its build's file. |
| `inventory/` | Every keyword and the sub-keywords its handler reads (`inventory.py`). |
| `ledger/<BUILD>.md` | The surface and the inventory against the modules' COVERS lines. |
| `tools/linecount.bas` | A helper: the number of lines in each .bas file of a folder. |

## Writing a module

The first comment lines say what it needs and what it tests; then it reports through the preamble.

    ' REQ: FILE
    ' DIALECT: any
    ' COVERS: MKDIR CHDIR RMDIR
    Option Explicit
    ct_begin "fsops"
    ...
    ct_eq_i "mkdir makes a folder", MM.Info(EXISTS DIR d$), 1
    On Error Skip
    MkDir d$
    ct_err "mkdir of a folder that is there", ""
    ...
    ct_end
    End

More header lines, where a module needs them:

    ' ARGS: alpha 42              the command line the runner gives RUN (MM.CMDLINE$)
    ' AUX: program2.bas           a second file to send (it starts with ' AUXILIARY and gets the preamble too)
    ' ANSWER name: Fred           what the runner types when the module prints "#CT ASK name" (a trailing \ = no Enter)
    ' EXPECT tab:|ab       c|     the console line that must follow "#CT OUT tab": what PRINT itself writes
    ' TIME: 120                   the module's time limit in seconds (60 if not given)
    ' PRE: FLASH SAVE 1           a command the runner gives at the prompt before RUN (what a program may not do)
    ' POST: FLASH ERASE 1         and one after the module has ended
    ' REQ: PIN:GP0 PIN:GP1        pins the module drives: the station's profile must list them as free (pins = [...])

    ' PUT: picomite:apps/zip/out/zip.app -> @CTDIR@/zip.app    a file of a firmware tree (or of the suite) put there
    ' TALLY: PASS FAIL            a program's own "PASS what" / "FAIL what" lines are counted as results
    ' FIND list:|CT_BEGIN "x"|    a console line that must be somewhere after "#CT OUT list", before the next #CT line
    ' PRE cmm2: LIBRARY LOAD ...  a REQ, COVERS, TIME, ARGS, AUX, PRE, POST or PUT line for one family only (picomite or cmm2)

An image (anything but .bas and .txt) is sent at its exact length: XMODEM pads to 128 bytes and the loader refuses a
padded program, so the runner sends it padded and a small BASIC program on the board cuts it to length. A file is
sent only if it has changed here or its copy there has gone (`results/<station>_sent.json`). Results a loaded program
prints itself are numbered a1, a2 ...; the runner counts them apart from the module that ran the program.

`@CTDIR@` in a module, an auxiliary file or a PRE/POST line is replaced by the station's test folder. `@CTFAMILY@` in a
module, an AUX path or a PUT source is replaced by the station's family (`picomite` or `cmm2`): the native images are
built for each (`native/out/<family>/`, by `python native/build.py`), and a shipped program comes from that family's
tree (`' PUT: @CTFAMILY@:apps/zip/out/zip.app -> ...`).

One module serves both firmwares wherever the feature is in both; `ct_family$` chooses the few lines that differ. A
CMM2's RUN takes a loadable program's words as they stand on the line, a PicoMite's as a string expression: run
`svctest.app` with the preamble's `ct_run f$, words$` (on a CMM2 the words go through a file), and write the RUN of
any other program once for each family. A CMM2 has no LOAD for a program: to have one in memory at the prompt, run it
(see `cap/flash.bas`). A known failure may name a `family` in `xfail.toml` in place of a station.

A feature only some builds have gets a capability from `probe.bas`, for a module's REQ. `MATHNN` is the MATH commands
for neural networks (SIGMOID, TANH, SOFTMAX, V_OUTER, CONV2D, POOL), in both firmwares from December 2026:
`core/nnmath.bas` and `core/nnbase1.bas` need it, so an older build has them n/a. `native/nn.bas` is the CMM2's NN
command (REQ CMD:NN, DIALECT cmm2), on its branch nn-math; `native/usernn.bas` is the same module, nn.mod, as a
PicoMite USER module (arrays only: the PicoMite refuses RUN SCREEN and RUN PICTURE). The runner does not send their
files (about a megabyte, built by each tree's apps/nn/make.py --ref): nn.mod, the models and the pictures must
already be on the card, in A:/nn on a CMM2 and B:/nn on a PicoMite, or the module skips and names what is missing.

A CMM2's pins (Peter, 12 December 2026): a profile may list GP0-GP9, GP14-GP20 and GP26-GP28. Never pin 40 (GP10: the
factory-reset pin), never the plug-in Wi-Fi module's pins (32, 33, 38 and 40: GP22, GP21, GP11, GP10), never SPI2, and
one name a pin (GP43 is GP6): the runner refuses a CMM2 profile that lists GP10, GP11, GP21, GP22 or GP40-GP46.
`MM.INFO(PIN n)` names the mode on a PicoMite and says "In Use" or "Unused" on a CMM2: compare with `ct_pinstate$("DOUT")`. A module that
writes the saved variables, the flash slots or the library asks for `VARSFREE` or `FLASHFREE`, which a profile gives
only where the owner has said they may be overwritten.

No line may be longer than 255 characters, comments included: use several COVERS lines. In REQ and COVERS a
keyword's spaces are written as dashes (`CMD:ARRAY-SET`, `MATH-SET`, `MM.INFO(-HEAP`).

Rules (the plan has the reasons): print no version, memory figure or time; check a time against a tolerance; use
RND only for its range; make your own files under `ct_dir$ + "/<module>"` and remove them; leave the clock, the
options, the current directory and the pins as you found them. A module that draws must start with
`Option Console Serial` (under `On Error Skip`): where the screen is the console, the `#CT` lines are otherwise drawn
over what is being read back.

## What the runner does to a station

A run begins with `CPU RESTART` (Peter, 11 December 2026), so that every run starts from the board as a reset leaves
it: the screen mode, the font, the colours and the pins are not what the last program left. The runner types nothing
while the board starts (a key during start-up can stop a board): it reads until the start-up ends at the prompt, or
stops for 5 s (15 s after a "connecting" line), or nothing has come for 6 s; then it asks for a prompt, and on a board
with Wi-Fi waits for its address. `--no-restart` leaves the restart out.

## Which port

A station's profile names its board by USB, not by its COM number, which changes (Peter, 12 December 2026):
`usb_serial` is a USB-serial bridge's own serial number (a CH343 has one) or a native-USB PicoMite's (its chip's ID);
`usb_location` is the hub socket, for a bridge with no serial number (a CH340), as long as its lead stays there. The
runner finds the port from Windows' list, opening none; if the board is not there it stops and lists the ports with
their serial numbers and sockets. It never tries a port by typing into it: another session's board may be on it.
`port` is used only when the profile names no USB identity, and `--port COMx` overrides everything. `chip_id`, if
given, is checked against MM.INFO(ID) once connected (a PicoMite gives 11 hex digits, a CMM2 24), so that another
board behind the same bridge is refused; a profile without one is told the board's ID. `any_board = true` lets any
board of the profile's `device` run there with a note instead (a CMM2's MM.DEVICE$ is the board's kind; a PicoMite's
names only the firmware build, so not for those): cmm2g3 has it, as the G3s are the same board. Every run's
MM.INFO(ID) is in its SUMMARY.md, and the record of files sent (`results/<station>_sent.json`) belongs to one board:
another board, or a record without the board's ID, has every file sent again.

It changes no option. It sends the modules to the profile's `dir` (A:/ct) by XMODEM and RUNs them from there, with
the current directory set to that folder before every module and put back at the end. RUN "file" replaces the program in memory,
which a test station does not need kept (Peter, 14 December 2026): the runner notes it in result.json
(`program_before`) and neither saves it nor puts it back. (It used to, with LOAD, which a CMM2 does not have.)

## A station that stops answering

A profile's `reset` is a command that restarts the board when Ctrl-C no longer reaches it (the PC3's drives its debug
probe with OpenOCD). The runner uses it when a module hangs, marks that module HUNG and goes on with the next.

A board that crashes and restarts itself comes back to its prompt, so the run goes on as if the module had ended. The
runner names the crash as the module's problem: a CMM2's "Restarted after a crash", or a PicoMite's first `*** FAULT`
line (it prints its registers on two such lines before its restart banner; a watchdog restart prints neither). The
restart leaves the board in A:/, which is why the folder is set again before every module. The network peer is told
when each module ends, and a TFTP command still running for a module that crashed stops before its next packet.

## Not yet done (see the plan's phases)

The watchdog is not armed by the modules. Five of the eight stations have no profile (Pico, Pico W, Pico 2 VGA,
CMM2 G1, CMM2 G3). There is no surface from a previous release to compare with yet. The inventory's sub-keywords are
a superset, not per build. The ledger's "with nothing" list is the work list for more modules. A program's exit
code still cannot be read from BASIC, and the layout check is the suite's lock, not a compile-time assert in the
firmware. svctest.c has only been built with the PicoMite's SDK.

Of phase 4: the runner does not flash a station itself. Going through the builds that have no station is done by
hand for now: flash the build, set its options, and run with `--build NAME`. The station as a server (WEB TCP
INTERRUPT, WEB UDP INTERRUPT, MQTT, TLS) is not tested: those need an OPTION changed or an outside service. The
release checklist and `release_preflight.py` have not been changed to require a green run: that waits until every
station has a profile.
