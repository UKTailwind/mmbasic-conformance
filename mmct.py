"""mmct.py: the MMBasic conformance runner (docs/Conformance_Test_Plan.md in the CMM2 tree).

  mmct.py run STATION [--only a,b] [--skip a,b] [--tier core,cap] [--build NAME] [--no-restart] [--port COMx]
                                                                 run the suite on one station (--build: the station
                                                                 has been flashed with another build for now; --port:
                                                                 that port, not the one the profile's USB names find)
  mmct.py list                                                   the modules, what each needs and covers
  mmct.py card STATION [--wait SECONDS]                          the human check: test card, tone, a key (human/SHEET.md)
  mmct.py reset STATION                                          the profile's reset command (a hung board)
  mmct.py static                                                 tier 0: checks over every build's surface file
  mmct.py ledger BUILD                                           every keyword: covered, not testable, or nothing
  mmct.py cmd STATION "PRINT MM.VER" [...]                       commands at the station's prompt

A station is stations/<name>.toml. A module is a .bas file under core/ or cap/ whose first comment lines say what it
needs (' REQ:), which firmware it is for (' DIALECT:) and what it tests (' COVERS:). The runner adds preamble.bas to
the end of each module, sends it to the station's test folder and RUNs it; the module reports in '#CT' lines:

  #CT BEGIN <module> 1
  #CT OK <n> <label>
  #CT FAIL <n> <label> | <detail>
  #CT SKIP <n> <label> | <reason>
  #CT END <module> pass=<p> fail=<f> skip=<s>

BEGIN with no END is a crash or a hang and fails the module, as does an MMBasic error outside ON ERROR SKIP.
xfail.toml lists the known failures: a listed failure is reported and is not red; a listed test that passes is
reported as fixed. The exit status is 0 only when nothing is red.

The runner changes no option on the station. RUN "file" replaces the program in memory, which a test station does
not need kept: the program that was there is noted in result.json (program_before), not saved or put back.
"""
import hashlib, json, os, re, sys, time, tomllib

import serial

HERE = os.path.dirname(os.path.abspath(__file__))
ANSI = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]|\x1b[=>78]|\r")
CHAR_GAP, LINE_GAP = 0.002, 0.03
TIERS = ("core", "cap", "native", "net", "borrowed")
SUITE = tomllib.load(open(os.path.join(HERE, "suite.toml"), "rb"))
FORCE = "--force" in sys.argv
PROTOCOL = 1
PAGER = "PRESS ANY KEY ..."


# ------------------------------------------------------------------------------------------------- the board
# What the console says by itself as a USB or Bluetooth device comes or goes, with the prompt after it: a touch monitor
# connects again when a module changes the video mode (the G1, 24 December 2026: taken for XMODEM R's refusal).
NOTICE = re.compile(rb"[^\n]*(?:[Cc]onnected|dongle not used)[^\n]*\n(?:> ?)?")


class Board:
    """A console on a serial port: the pacing and the prompt rules are those of the PicoMite's Bas/elite_tools/pc3.py."""

    def __init__(self, port, baud, finder=None):
        self.port, self.baud, self.finder = port, baud, finder    # finder: the port looked up again (find_port)
        self.s = serial.Serial(port, baud, timeout=0.05, write_timeout=5)
        self.raw = []

    def close(self):
        self.s.close()

    def reopen(self, wait):
        """The port closed and opened again: a USB console goes away with the processor and comes back, perhaps under
        another name (the finder looks it up again). True if it opened within wait seconds."""
        try:
            self.s.close()
        except (serial.SerialException, OSError):
            pass
        t0 = time.time()
        while time.time() - t0 < wait:
            try:
                if self.finder:
                    self.port = self.finder()
                self.s = serial.Serial(self.port, self.baud, timeout=0.05, write_timeout=5)
                return True
            except (serial.SerialException, OSError):      # (find_port's "not there" is an OSError too)
                time.sleep(0.5)
        return False

    def wait_boot(self, limit=45.0, silent=6.0):
        """After a restart, before anything is typed: the board's start-up read until it ends at the prompt, or has
        stopped for 5 s (15 s after a "connecting ..." line: Wi-Fi joining), or nothing has come for `silent` seconds
        (it was printed while the port was closed). A key during start-up can stop a board: a PicoMiteVGA at 504 MHz
        locked up when the runner's Ctrl-C reached it before the firmware could take one (12 December 2026; fixed in
        the firmware, but a runner should not race a start-up). True if the prompt was seen."""
        buf, t0, last = "", time.time(), None
        while time.time() - t0 < limit:
            try:
                t = self._read()
            except serial.SerialException:
                return False
            now = time.time()
            if t:
                buf, last = buf + t, now
                if self._at_prompt(ANSI.sub("", buf)):
                    return True
                continue
            if last is None:
                if now - t0 > silent:
                    return False
            else:
                tail = ANSI.sub("", buf).rstrip().rsplit("\n", 1)[-1]
                if now - last > (15.0 if re.search(r"connecting", tail, re.I) else 5.0):
                    return False
        return False

    def _read(self):
        b = self.s.read(4096)
        if b:
            t = b.decode("latin-1")
            self.raw.append(t)
            return t
        return ""

    def drain(self, quiet=0.2):
        out, last = "", time.time()
        while time.time() - last < quiet:
            t = self._read()
            if t:
                out += t
                last = time.time()
        return out

    @staticmethod
    def _at_prompt(clean):
        return clean.endswith("\n> ") or clean == "> " or clean.endswith("\n>") or clean == ">"

    def wait_prompt(self, timeout=10.0, on_text=None):
        """Output up to the '> ' prompt. on_text(clean so far) is called as output arrives (to answer a module)."""
        buf, t0 = "", time.time()
        late, last, asked = False, time.time(), False  # late: a prompt was seen and more text came after it
        while time.time() - t0 < timeout:
            t = self._read()
            if not t:
                # a prompt, then lines nobody asked for (the firmware's "TFTP transfer complete", a Wi-Fi notice),
                # then two seconds of nothing: the program had ended at that prompt
                if late and time.time() - last > 2.0:
                    return ANSI.sub("", buf), True
                # the same, where the line came so close behind the prompt that the two were read as one
                # ("> TFTP transfer complete"): ask once, with an empty line, whether the board is at its prompt
                if not asked and time.time() - last > 2.0 and re.search(r"(^|\n)> ?[^\n]+\n(?:[^\n]*\n){0,3}$", ANSI.sub("", buf)):
                    asked = True
                    self.s.write(b"\r")
                    last = time.time()
                continue
            last = time.time()
            buf += t
            if buf.rstrip().endswith(PAGER):              # a long listing pauses: answer, and drop the pause's text
                buf = buf.rstrip()[:-len(PAGER)]
                self.s.write(b" ")
                continue
            clean = ANSI.sub("", buf)
            if on_text:
                on_text(clean)
            if self._at_prompt(clean):
                time.sleep(0.08)
                tail = self._read()
                if not tail:
                    return clean, True
                buf += tail
                late = True
        return ANSI.sub("", buf), False

    def send_line(self, line):
        for ch in line + "\r":
            self.s.write(ch.encode("latin-1"))
            time.sleep(CHAR_GAP)
        time.sleep(LINE_GAP)

    def attention(self):
        """Ctrl-C twice, then a prompt. True if the board answered. A port that cannot be written to (a write that
        times out: a USB console that is not there, or a board stuck) or read is no answer, not a traceback."""
        try:
            for _ in range(2):
                self.s.write(b"\x03")
                time.sleep(0.3)
            self.drain(0.3)
            self.s.write(b"\r")
            if self.wait_prompt(5)[1]:
                return True
            self.s.write(b"\x18" * 8)                  # left waiting in XMODEM R by a run that was stopped: cancel it
            time.sleep(2.0)
            self.drain(0.3)
            self.s.write(b"\r")
            return self.wait_prompt(5)[1]
        except serial.SerialException:                 # (SerialTimeoutException is one)
            return False

    def restart(self, wait=45):
        """CPU RESTART, then a prompt again: the mode, the font, the colours, the pins and the rest as the board has
        them after a reset, whatever the last program left. The port is closed and opened again (a USB console goes
        away with the processor), and nothing is typed until the board has started (wait_boot). On a board with Wi-Fi
        the prompt is not enough: it is ready when it has its address again. True if the board answers."""
        try:
            self.drain(0.05)
            self.send_line("CPU RESTART")
            time.sleep(0.3)
            self.s.close()
        except (serial.SerialException, OSError):
            pass
        time.sleep(3.0)
        t0 = time.time()
        if not self.reopen(wait):
            return False
        self.wait_boot(max(5.0, wait - (time.time() - t0)))
        ok = False
        while not ok and time.time() - t0 < wait:
            try:
                self.drain(0.5)
            except serial.SerialException:
                self.reopen(5)
                continue
            ok = self.attention()
        if not ok:
            return False
        while time.time() - t0 < wait:                 # Wi-Fi: until the address is there (no Wi-Fi: an error, or none)
            try:
                out = self.cmd("PRINT MM.INFO(IP ADDRESS)")
            except (TimeoutError, serial.SerialException):
                break
            # The network is joined in the background, and its messages ("WiFi on the USB adapter", "... connecting to
            # WiFi...") may come in the answer: they are not the address. LIST FUNCTIONS then had "Starting TCP server"
            # among its names (a CMM2 G3 with a USB adapter, 24 December 2026)
            ips = re.findall(r"\b\d+\.\d+\.\d+\.\d+\b", out)
            if any(ip != "0.0.0.0" for ip in ips) or not (ips or "wifi" in out.lower()):
                break
            time.sleep(1.0)
        self.drain(1.0)                                # (what follows "WiFi connected": the servers' lines)
        return True

    def cmd(self, line, timeout=15.0):
        """One command at the prompt; its output without the echo and the prompt."""
        self.drain(0.05)
        self.send_line(line)
        out, ok = self.wait_prompt(timeout)
        if not ok:
            raise TimeoutError("no prompt after %r: %s" % (line, out[-300:]))
        body = [l for l in out.split("\n") if l.strip() not in ("", ">", line.strip())]
        return "\n".join(body)

    def _read_exact(self, n, deadline):
        buf = b""
        while len(buf) < n and time.time() < deadline:
            buf += self.s.read(n - len(buf))
        return buf

    def _read_reply(self, codes, deadline):
        """The receiver's next control code. What the console says by itself meanwhile is stepped over: a touch monitor
        that connects again in the middle of a file, after a module that changed the video mode (the G3, 24 December
        2026: each letter of its line was taken for a refusal of the block)."""
        while time.time() < deadline:
            b = self.s.read(1)
            if b and b[0] in codes:
                return b
        return b""

    def xmodem_send(self, devpath, data):
        """XMODEM R on the console, the file sent from here in 128-byte blocks padded with Ctrl-Z."""
        SOH, EOT, ACK, NAK, CAN = 1, 4, 6, 0x15, 0x18
        self.drain(0.05)
        self.send_line('XMODEM R "%s"' % devpath)
        time.sleep(0.3)
        crc, t0 = None, time.time()
        while time.time() - t0 < 5:                    # step over the echo: a C in the path is not a request
            b = self.s.read(1)
            if not b or b == b"\n":
                break
        seen = b""
        while time.time() - t0 < 30:
            b = self.s.read(1)
            if not b:
                continue
            seen += b
            if b[0] in (ord("C"), NAK):
                # the receiver's request, unless it is the first letter of a message ("Cannot ..."): a receiver
                # sends nothing more for a second or so after it
                more = self._read_exact(1, time.time() + 0.15)
                if more and more[0] not in (ord("C"), NAK) and (chr(more[0]).isalpha() or more in (b" ", b":")):
                    seen += more
                    continue
                crc = b[0] == ord("C")
                break
            if re.search(rb"(^|\n)> ?$", seen) and not NOTICE.sub(b"", seen).strip(b"\r\n> "):
                seen = b""                             # only a device's line and its prompt: the request is to come
                continue
            if b"rror" in seen or re.search(rb"(^|\n)> ?$", seen):
                # an error, or the prompt back with no request: XMODEM R refused (a CMM2 with no SD card says
                # "SD card not present", with no "Error" in it)
                said = (seen.decode("latin-1") + self.drain(0.3)).strip().rstrip(">").strip()
                raise IOError("XMODEM R \"%s\" refused: %s" % (devpath, " ".join(said.split())[:120]))
        if crc is None:
            raise TimeoutError("the station never asked for %s" % devpath)
        blk, pos = 1, 0
        while pos < len(data):
            chunk = data[pos:pos + 128]
            chunk += b"\x1a" * (128 - len(chunk))
            pkt = bytes([SOH, blk & 0xFF, (~blk) & 0xFF]) + chunk
            if crc:
                c = crc16(chunk)
                pkt += bytes([c >> 8, c & 0xFF])
            else:
                pkt += bytes([sum(chunk) & 0xFF])
            for _ in range(10):
                self.s.write(pkt)
                r = self._read_reply((ACK, NAK, CAN), time.time() + 5)
                if r and r[0] == ACK:
                    break
                if r and r[0] == CAN:
                    raise IOError("the station cancelled the transfer of %s" % devpath)
            else:
                raise IOError("%s: block %d was never acknowledged" % (devpath, blk))
            pos += 128
            blk += 1
        for _ in range(5):
            self.s.write(bytes([EOT]))
            r = self._read_reply((ACK, NAK, CAN), time.time() + 3)
            if r and r[0] == ACK:
                break
        out, ok = self.wait_prompt(30)
        if not ok:
            raise TimeoutError("no prompt after sending %s" % devpath)


def crc16(buf):
    crc = 0
    for b in buf:
        crc ^= b << 8
        for _ in range(8):
            crc = ((crc << 1) ^ 0x1021) & 0xFFFF if crc & 0x8000 else (crc << 1) & 0xFFFF
    return crc


# ------------------------------------------------------------------------------------------------- the suite
def read_text(path):
    return open(path, encoding="utf-8").read().replace("\r\n", "\n")


FAMILY = None                                           # the station's family while a run is on: header() keeps its lines


def header(text):
    """The ' REQ: / ' DIALECT: / ' COVERS: / ' TIME: lines at the top of a module."""
    h = {"REQ": [], "DIALECT": "any", "COVERS": [], "TIME": 60, "ARGS": None, "AUX": [], "ANSWER": {}, "EXPECT": {},
         "PRE": [], "POST": [], "PUT": [], "TALLY": False}
    for line in text.split("\n"):
        s = line.strip()
        if not s:
            continue
        if not s.startswith("'"):
            break
        t = re.match(r"'\s*(REQ|COVERS|TIME|ARGS|AUX|PRE|POST|PUT)\s+(picomite|cmm2)\s*:", s, re.I)
        if t:                                          # "' PRE cmm2: ...": a line for one firmware family only
            if FAMILY and t.group(2).lower() != FAMILY:
                continue
            s = "' %s:%s" % (t.group(1), s[t.end():])
        a = re.match(r"'\s*ANSWER\s+(\w+)\s*:\s?(.*)$", s, re.I)
        if a:                                          # what the runner types when the module prints "#CT ASK name"
            h["ANSWER"][a.group(1)] = a.group(2)
            continue
        a = re.match(r"'\s*EXPECT\s+(\w+)\s*:\s*\|(.*)\|\s*$", s, re.I)
        if a:                                          # the console line that must follow "#CT OUT name", between bars
            h["EXPECT"][a.group(1)] = a.group(2)
            continue
        a = re.match(r"'\s*FIND\s+(\w+)\s*:\s*\|(.*)\|\s*$", s, re.I)
        if a:                                          # a console line somewhere after "#CT OUT name", before the next #CT line
            h["EXPECT"][a.group(1)] = ("find", a.group(2))
            continue
        a = re.match(r"'\s*PUT\s*:\s*(\S+)\s*->\s*(\S+)\s*$", s, re.I)
        if a:                                          # a file from a firmware tree (root:path), put at a path there
            h["PUT"].append((a.group(1), a.group(2)))
            continue
        if re.match(r"'\s*TALLY\s*:\s*PASS\s+FAIL\s*$", s, re.I):
            h["TALLY"] = True                          # a program's own "PASS what" / "FAIL what" lines are counted
            continue
        a = re.match(r"'\s*(PRE|POST)\s*:\s*(.*)$", s, re.I)
        if a:                                          # a command at the prompt before RUN, or after the module ends
            h[a.group(1).upper()].append(a.group(2).strip())
            continue
        m = re.match(r"'\s*(REQ|DIALECT|COVERS|TIME|ARGS|AUX)\s*:\s*(.*)$", s, re.I)
        if not m:
            continue
        k, v = m.group(1).upper(), m.group(2).strip()
        if k == "REQ":
            # CMD:ARRAY-SET is the command ARRAY SET: a name's spaces are written as dashes here
            h["REQ"] += [(w.replace("-", " ") if ":" in w else w).upper() for w in v.replace(",", " ").split() if w.lower() != "none"]
        elif k == "COVERS":
            h["COVERS"] += v.replace(",", " ").split()
        elif k == "DIALECT":
            h["DIALECT"] = v.lower()
        elif k == "ARGS":
            h["ARGS"] = v
        elif k == "AUX":
            h["AUX"] += v.replace(",", " ").split()
        else:
            h["TIME"] = int(v)
    return h


def modules(tiers):
    out = []
    for tier in tiers:
        d = os.path.join(HERE, tier)
        if not os.path.isdir(d):
            continue
        for f in sorted(os.listdir(d)):
            if f.lower().endswith(".bas"):
                text = read_text(os.path.join(d, f))
                if re.match(r"'\s*AUXILIARY\b", text.lstrip(), re.I):
                    continue                           # sent with the module that names it in ' AUX:
                out.append({"name": f[:-4], "tier": tier, "text": text, "head": header(text)})
    return out


def borrowed():
    """Programs kept in the firmware trees that already check themselves, run as they are (borrowed.toml): the
    bridge until each is folded into a module. Judged by the lines they print, not by #CT lines."""
    p = os.path.join(HERE, "borrowed.toml")
    if not os.path.exists(p):
        return []
    cfg = tomllib.load(open(p, "rb"))
    out = []
    for x in cfg.get("borrowed", []):
        root, rel = x["path"].split(":", 1)
        path = os.path.join(cfg["roots"][root], rel)
        if x.get("kind") == "golden":                  # compared with the expected file beside it
            own = path[:-4] + ".picomite.expected"         # the PicoMite's own, where its output differs
            x["_expected"] = {"picomite": own if os.path.exists(own) else path[:-4] + ".expected", "cmm2": path[:-4] + ".expected"}
        out.append({"name": x["name"], "tier": "borrowed", "text": read_text(path), "borrowed": x,
                    "head": {"REQ": [r.upper() for r in x.get("req", [])], "DIALECT": x.get("dialect", "any"),
                             "COVERS": x.get("covers", []), "TIME": x.get("time", 60)}})
    return out


def parse_borrowed(out, x, family="picomite"):
    """Count the program's own verdict lines; the echo of the RUN command and the prompt are not among them."""
    r = {"begin": True, "ok": [], "fail": [], "skip": [], "errors": []}
    if x.get("kind") == "golden":
        got = [l.rstrip() for l in out.split("\n")[1:] if l.strip() != ">"]
        want = [l.rstrip() for l in read_text(x["_expected"][family]).split("\n")]
        while got and got[-1] == "":
            got.pop()
        while want and want[-1] == "":
            want.pop()
        if got == want:
            r["ok"] = [(str(i), l[:120]) for i, l in enumerate(got) if l.startswith("ok")] or [("1", "the output is the expected file")]
        else:
            for i in range(max(len(got), len(want))):
                g, w = (got[i] if i < len(got) else "<nothing>"), (want[i] if i < len(want) else "<nothing>")
                if g != w:
                    r["fail"].append((str(i + 1), "line %d differs | got=[%s] want=[%s]" % (i + 1, g[:70], w[:70])))
                    if len(r["fail"]) >= 4:
                        break
        r["end"] = (len(r["ok"]), len(r["fail"]), 0)
        return r
    lines = [l.strip() for l in out.split("\n")]
    pas, fal = re.compile(x.get("pass", r"\bPASS(ED)?\b")), re.compile(x.get("fail", r"\bFAIL(ED)?\b"))
    zero = re.compile(x["zero"]) if x.get("zero") else None
    for i, s in enumerate(lines):
        if zero and zero.search(s):
            continue                                   # a summary line such as "Failed: 0"
        if fal.search(s):
            r["fail"].append((str(i), s[:120]))
        elif pas.search(s):
            r["ok"].append((str(i), s[:120]))
        elif re.match(r"Error\b", s):
            r["errors"].append(s)
    r["end"] = (len(r["ok"]), len(r["fail"]), 0)
    if len(r["ok"]) < x.get("min_pass", 1):
        r["errors"].append("only %d passing lines, at least %d expected" % (len(r["ok"]), x.get("min_pass", 1)))
    return r


def parse_ct(out, expect=None, tally=False):
    """The #CT lines of a module's output, and whatever else looks like an MMBasic error. "#CT OUT name" says that
    the next line of console output is to be compared with the header's EXPECT name (what PRINT itself does can
    only be judged from here): those results are counted apart from the module's own (r["console"])."""
    r = {"begin": False, "end": None, "ok": [], "fail": [], "skip": [], "errors": [], "console": 0}
    lines = out.split("\n")
    for i, line in enumerate(lines):
        s = line.strip()
        if s.startswith("#CT "):
            p = s.split(" ", 3)
            kind = p[1] if len(p) > 1 else ""
            if kind == "OUT" and len(p) > 2:
                got, want = (lines[i + 1].rstrip("\r") if i + 1 < len(lines) else "<nothing>"), (expect or {}).get(p[2])
                r["console"] += 1
                if isinstance(want, tuple):            # FIND: any line of what follows, up to the next #CT line
                    seen = []
                    for l2 in lines[i + 1:]:
                        if l2.strip().startswith("#CT "):
                            break
                        seen.append(l2.strip())
                    if want[1].strip() in seen:
                        r["ok"].append(("c%d" % r["console"], "console: " + p[2]))
                    else:
                        r["fail"].append(("c%d" % r["console"], "console: %s | [%s] is not among the %d lines that follow" % (p[2], want[1], len(seen))))
                elif want is None:
                    r["fail"].append(("c%d" % r["console"], "console: %s | no EXPECT %s line in the module" % (p[2], p[2])))
                elif got.rstrip() == want.rstrip() and got[:len(want)] == want:
                    r["ok"].append(("c%d" % r["console"], "console: " + p[2]))
                else:
                    r["fail"].append(("c%d" % r["console"], "console: %s | got=[%s] want=[%s]" % (p[2], got, want)))
            elif kind == "BEGIN":
                r["begin"] = True
            elif kind == "END":
                m = re.search(r"pass=(\d+) fail=(\d+) skip=(\d+)", s)
                r["end"] = tuple(int(x) for x in m.groups()) if m else (-1, -1, -1)
            elif kind in ("OK", "FAIL", "SKIP") and len(p) > 3:
                r[kind.lower()].append((p[2], p[3]))
        elif tally and re.match(r"(PASS|FAIL) \S", s):
            r["console"] += 1
            (r["ok"] if s.startswith("PASS") else r["fail"]).append(("p%d" % r["console"], s[5:120]))
        elif re.match(r"Error\b", s) or re.match(r"\[\d+\] ", s) and i + 1 < len(lines) and lines[i + 1].startswith("Error"):
            r["errors"].append(s)
    return r


def load_surface(build, ver=None):
    """The build's commands and functions as gen_surface.py read them from the source; None if there is no file."""
    try:
        ver = ver or open(os.path.join(HERE, "surface", "latest.txt")).read().strip()
        d = json.load(open(os.path.join(HERE, "surface", ver, "%s.json" % build)))
        d["_version"] = ver
        return d
    except (OSError, TypeError):
        return None


def norm(w):
    """A keyword as the ledger compares it: LEFT$( and Left$ are one, MATH-SET is MATH SET, MM.INFO(EXISTS-FILE) is
    MM.INFO EXISTS FILE."""
    return re.sub(r"\s+", " ", w.upper().replace("-", " ").replace("(", " ").replace(")", " ")).strip()


def static():
    """Tier 0: what can be checked with no board, over every build's surface file."""
    ver = open(os.path.join(HERE, "surface", "latest.txt")).read().strip()
    xf, bad = load_xfail(), 0
    files = sorted(f for f in os.listdir(os.path.join(HERE, "surface", ver)) if f.endswith(".json"))
    for f in files:
        b = load_surface(f[:-5], ver)
        for what in ("commands", "tokens"):
            seen = {}
            for i, n in enumerate(b[what]):
                if n and n.upper() in seen:
                    label = "%s: %s %r is in the table twice (entries %d and %d)" % (b["build"], what[:-1], n, seen[n.upper()], i)
                    why = is_xfail(xf, "static", "static", label)
                    print(("xfail " if why else "FAIL  ") + label)
                    bad += 0 if why else 1
                seen.setdefault(n.upper(), i)
    sys.path.insert(0, os.path.join(HERE, "tools"))
    import abi                                          # the loadable programs' services table against its lock
    for label, ok, detail in abi.check():
        why = None if ok else is_xfail(xf, "static", "static", label)
        print(("ok    " if ok else "xfail " if why else "FAIL  ") + label + ("" if ok else " | " + detail))
        bad += 0 if (ok or why) else 1
    print("static: %d builds of %s checked, %d failures" % (len(files), ver, bad))
    return 1 if bad else 0


def ledger(build):
    """Every keyword of the build: covered by a module, classed as not machine-testable (manual.toml), or neither."""
    b = load_surface(build)
    if b is None:
        print("no surface file for %s" % build)
        return 2
    inv = {}
    ip = os.path.join(HERE, "inventory", b["family"] + ".json")
    if os.path.exists(ip):
        for r in json.load(open(ip))["keywords"]:
            inv.setdefault(norm(r["name"]), set()).update(norm(x["kw"]) for x in r["subkeywords"])
    covered = {}
    mods = modules(("core", "cap", "native")) + borrowed()
    mods.append({"name": "kernel", "head": header(read_text(os.path.join(HERE, "kernel", "k00.bas")))})
    # what every run depends on at the prompt: a run that got as far as a verdict has exercised these
    mods.append({"name": "runner", "head": {"COVERS": ["RUN", "XMODEM", "SAVE", "LOAD", "LIST", "MKDIR", "CHDIR"]}})
    for m in mods:
        for w in m["head"]["COVERS"]:
            covered.setdefault(norm(w), []).append(m["name"])
    manual = {}
    mp = os.path.join(HERE, "manual.toml")
    if os.path.exists(mp):
        for g in tomllib.load(open(mp, "rb")).get("group", []):
            for k in g["keywords"]:
                manual[norm(k)] = g["reason"]
    rows, seen = [], set()
    for what in ("list_commands", "list_functions"):
        for n in b[what]:
            k = norm(n)
            if not k or k in seen:
                continue
            seen.add(k)
            subs = sorted(inv.get(k, ()))
            subhit = [x for x in subs if (k + " " + x) in covered]
            state = "covered" if k in covered else ("manual" if k in manual else "none")
            rows.append({"name": n, "kind": what[5:-1], "state": state, "by": covered.get(k, []), "why": manual.get(k, ""),
                         "subs": subs, "subhit": subhit})
    os.makedirs(os.path.join(HERE, "ledger"), exist_ok=True)
    out = os.path.join(HERE, "ledger", build + ".md")
    tot = {s2: sum(r["state"] == s2 for r in rows) for s2 in ("covered", "manual", "none")}
    nsub, nsubhit = sum(len(r["subs"]) for r in rows), sum(len(r["subhit"]) for r in rows)
    with open(out, "w", encoding="utf-8") as f:
        f.write("# Coverage ledger: %s (%s)\n\n" % (build, b["_version"]))
        f.write("%d keywords: %d covered by a module, %d classed as not machine-testable, **%d with nothing**.\n" % (len(rows), tot["covered"], tot["manual"], tot["none"]))
        f.write("%d sub-keywords known from the source (a superset: no build has them all); %d named by a module.\n\n" % (nsub, nsubhit))
        f.write("## With nothing\n\n" + "  ".join("`%s`" % r["name"] for r in rows if r["state"] == "none") + "\n\n")
        f.write("## Not machine-testable\n\n| keyword | reason |\n|---|---|\n")
        for r in rows:
            if r["state"] == "manual":
                f.write("| `%s` | %s |\n" % (r["name"].replace("|", "\\|"), r["why"]))
        f.write("\n## Covered\n\n| keyword | modules | sub-keywords named / known |\n|---|---|---|\n")
        for r in rows:
            if r["state"] == "covered":
                f.write("| `%s` | %s | %s |\n" % (r["name"].replace("|", "\\|"), ", ".join(sorted(set(r["by"]))), "%d / %d" % (len(r["subhit"]), len(r["subs"])) if r["subs"] else ""))
        f.write("\n## Sub-keywords not yet named, for the covered keywords\n\n")
        for r in rows:
            miss = [x for x in r["subs"] if x not in r["subhit"]]
            if r["state"] == "covered" and miss:
                f.write("- `%s`: %s\n" % (r["name"], ", ".join(miss)))
    print("%s (%s): %d keywords: %d covered, %d not machine-testable, %d with nothing; sub-keywords %d of %d  -> %s" % (
        build, b["_version"], len(rows), tot["covered"], tot["manual"], tot["none"], nsubhit, nsub, out))
    return 0


def load_xfail():
    p = os.path.join(HERE, "xfail.toml")
    if not os.path.exists(p):
        return []
    return tomllib.load(open(p, "rb")).get("xfail", [])


def is_xfail(xf, station, module, label):
    """The entry's reason if the failure is listed. An entry's station and test are each a name or a list of names
    (stations = "all" or none: every station of the family; no test: every test of the module)."""
    names = lambda v: v if isinstance(v, list) else [v]
    for x in xf:
        st_ok = {"all", station} & set(names(x.get("station", "all")))
        if st_ok and x.get("family", FAMILY) == FAMILY and x["module"] == module and ("test" not in x or label in names(x["test"])):
            return x.get("reason", "listed")
    return None


# ------------------------------------------------------------------------------------------------- a run
def capabilities(b, st, log):
    """What the firmware says it has: the keywords it lists, what probe.bas prints, what the profile adds."""
    caps, info = set(w.upper() for w in st.get("capabilities", [])), {}
    if st.get("family") == "cmm2":
        # Peter, 12 December 2026: never pin 40 (GP10, the factory-reset pin) nor the Wi-Fi module's pins (32, 33, 38
        # and 40: GP22, GP21, GP11, GP10); GP40 to GP46 are second names of GP26-28 and GP6-9 (GP43 is GP6): one name a pin
        banned = {"GP10", "GP11", "GP21", "GP22"} | {"GP%d" % n for n in range(40, 47)}
        bad = sorted(banned & {p.upper() for p in st.get("pins", [])})
        if bad:
            raise IOError("the profile lists %s as free: on a CMM2 these are never driven (pin 40, the Wi-Fi module's "
                          "pins, or a second name for a pin)" % ", ".join(bad))
    caps |= {"PIN:" + p.upper() for p in st.get("pins", [])}       # the pins a module may drive: REQ: PIN:GP0
    surface = {"commands": [], "functions": []}
    for what, tag in (("COMMANDS", "CMD"), ("FUNCTIONS", "FUN")):
        out = b.cmd("LIST " + what, 30)
        log.write("--- LIST %s\n%s\n" % (what, out))
        for line in out.split("\n"):
            if line.strip().lower().startswith("total of"):
                surface["total_" + what.lower()] = int(re.search(r"\d+", line).group())
                continue
            s = line.strip()                           # names in columns: 15 characters on a PicoMite, 19 on a CMM2
            col = 19 if st.get("family") == "cmm2" else 15
            for w in (s[i:i + col].strip() for i in range(0, len(s), col)):
                if w:
                    surface[what.lower()].append(w)
                    caps.add("%s:%s" % (tag, w.upper()))
    return caps, info, surface


SENT = {}                                               # what this station was sent before: name -> [sha1, size there]
FIXLEN = """' _fixlen.bas: XMODEM pads a file to a whole number of 128-byte blocks, and the loader refuses a padded
' program. This copies the first n bytes of src to dst and removes src. RUN "_fixlen.bas", "src|dst|n"
Option Explicit
Dim String a$ = MM.CmdLine$, s$
Dim String src$ = Field$(a$, 1, "|"), dst$ = Field$(a$, 2, "|")
Dim Integer n = Val(Field$(a$, 3, "|")), k
Open src$ For Input As #1
Open dst$ For Output As #2
Do While n > 0
  k = Min(n, 255)
  s$ = Input$(k, #1)
  If Len(s$) = 0 Then Exit Do
  Print #2, s$;
  n = n - Len(s$)
Loop
Close #1, #2
Kill src$
Print "#FIX " + Str$(MM.Info(FILESIZE dst$))
"""


def tftp_put(host, name, data, patience=40):
    """data sent to the station's own TFTP server as name (a whole path, A:/ct/x.bas), at its exact length. If the
    server's answer to the request is lost, or late, the request sent again is refused as a second connection, and so is
    any other until the server gives the first one up: that is the Wi-Fi's doing (a G2's run, 29 December 2026, stopped
    as HUNG by it), so it is waited out, as peer.py's own client does."""
    end = time.time() + patience
    while True:
        try:
            return tftp_put_once(host, name, data)
        except IOError as ex:
            if "one connection" not in str(ex) or time.time() > end:
                raise
            print("  (TFTP: the server was busy for %s: tried again)" % name)
            time.sleep(2)


def tftp_put_once(host, name, data):
    import socket, struct
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.settimeout(1.5)
    try:
        to, pkt = (host, 69), struct.pack(">H", 2) + name.encode("latin-1") + b"\0octet\0"
        block, last = 0, len(data) // 512 + 1
        while block <= last:
            for _ in range(8):
                s.sendto(pkt, to)
                try:
                    while True:
                        r, peer = s.recvfrom(1024)
                        op, n = struct.unpack(">HH", r[:4])
                        if op == 5 and block and b"one connection" in r:
                            continue                    # (the answer to a request that was sent twice: not this block's)
                        if op == 5:
                            raise IOError("TFTP refused %s: %s" % (name, r[4:].decode("latin-1").strip("\0")))
                        if op == 4 and n == block & 0xFFFF:
                            break
                    to = peer
                    break
                except socket.timeout:
                    continue
            else:
                raise IOError("TFTP: no answer for %s at block %d of %d" % (name, block, last))
            block += 1
            pkt = struct.pack(">HH", 3, block & 0xFFFF) + data[(block - 1) * 512:block * 512]
    finally:
        s.close()


def send_tftp(b, st, path, data):
    """send()'s way for a profile with upload = "tftp" (Peter, 20 December 2026, after XMODEM lost step with a CMM2
    G2: "do the load again using zmodem or tftp"). Every file, every run: no record is trusted, as a card moved from
    another board holds another board's copies. The server's lines on the console are read before going on, and the
    size on the card is checked."""
    if not st.get("_ip"):
        ip = b.cmd('PRINT MM.INFO$(IP ADDRESS)').strip().split()[-1:] or ["0.0.0.0"]
        if not re.match(r"^\d+\.\d+\.\d+\.\d+$", ip[0]) or ip[0] == "0.0.0.0":
            raise IOError("upload = \"tftp\", but the station has no network address (%s)" % ip[0])
        st["_ip"] = ip[0]
    tftp_put(st["_ip"], path, data)
    said, t0 = "", time.time()
    while "transfer complete" not in said and "TFTP error" not in said.replace("Error", "error") and time.time() - t0 < 5:
        said += b.drain(0.2)
    if "TFTP error" in said.replace("Error", "error"):
        raise IOError("TFTP of %s: %s" % (path, " ".join(said.split())[-120:]))
    got = b.cmd('PRINT MM.INFO(FILESIZE "%s")' % path).strip()
    if got.split()[-1:] != [str(len(data))]:
        raise IOError("%s arrived as %s bytes, not %d" % (path, got, len(data)))
    return len(data)


def send(b, st, devname, text, binary=None):
    """A file put in the station's test folder, unless the copy there is the one sent before (same content here,
    same size there). text is sent with CR LF line ends; binary (bytes) at its exact length."""
    data = binary if binary is not None else text.replace("\n", "\r\n").encode("latin-1")
    path = devname if ":" in devname else "%s/%s" % (st["dir"], devname)
    if st.get("upload") == "tftp":
        return send_tftp(b, st, path, data)
    sha = hashlib.sha1(data).hexdigest()
    there = len(data) if binary is not None else -(-len(data) // 128) * 128
    if SENT.get(devname) == [sha, there]:
        try:
            if int(float(b.cmd('PRINT MM.INFO(FILESIZE "%s")' % path).strip() or 0)) == there:
                return 0
        except ValueError:
            pass
    if binary is None:
        b.xmodem_send(path, data)
    else:
        if "_fixlen.bas" not in SENT.get("_run", []):
            b.xmodem_send(st["dir"] + "/_fixlen.bas", FIXLEN.replace("\n", "\r\n").encode("latin-1"))
            SENT.setdefault("_run", []).append("_fixlen.bas")
        b.xmodem_send(path + ".pad", data)
        words = "%s.pad|%s|%d" % (path, path, len(data))        # (a CMM2's RUN takes the words as they stand)
        out = b.cmd('RUN "%s/_fixlen.bas", %s' % (st["dir"], words if st.get("family") == "cmm2" else '"%s"' % words), 120)
        if "#FIX %d" % len(data) not in out:
            raise IOError("%s did not arrive at its length: %s" % (devname, out.strip()[-120:]))
    SENT[devname] = [sha, there]
    return len(data)


def run_file(b, st, devname, timeout, args=None, answers=None):
    """RUN the file; the output, how it ended (ok / TIMEOUT / HUNG) and the seconds it took. When the program
    prints "#CT ASK name" the runner types answers[name]: a line and Enter, or, ending in a backslash, the
    characters alone (for INKEY$)."""
    b.drain(0.05)
    t0 = time.time()
    asked = set()

    def on_text(clean):
        for name in re.findall(r"#CT ASK (\w+)[ \t]*\n", clean):
            if name not in asked:
                asked.add(name)
                text = (answers or {}).get(name, "")
                time.sleep(0.15)                       # let the program reach its INPUT
                raw = text[:-1] if text.endswith("\\") else text + "\r"
                raw = re.sub(r"\\x([0-9A-Fa-f]{2})", lambda m: chr(int(m.group(1), 16)), raw)   # \x03 is Ctrl-C
                for ch in raw:
                    b.s.write(ch.encode("latin-1"))
                    time.sleep(0.01)

    # RUN's second argument: a string expression on the PicoMite, the words themselves on the CMM2
    quoted = ', "%s"' if st.get("family") != "cmm2" else ", %s"
    line = 'RUN "%s/%s"%s' % (st["dir"], devname, quoted % args if args else "")
    b.send_line(line)
    out, ok = b.wait_prompt(timeout, on_text if answers else None)
    if ok and "#CT" not in out and line[:40].lower() not in out.lower() and time.time() - t0 < 5:
        # a bare prompt with no echo of the command: the line was lost (seen straight after a module whose answers
        # the runner had typed). Sent once more.
        b.drain(0.3)
        b.send_line(line)
        out, ok = b.wait_prompt(timeout, on_text if answers else None)
    secs = time.time() - t0
    if ok:
        return out, "ok", secs
    if b.attention():
        return out, "TIMEOUT", secs
    return out, "HUNG", secs


PORT_OVERRIDE = None                                   # --port COMx: that port, whatever the profile says


def find_port(st, name="the station"):
    """The station's serial port, found without opening any: --port if given; else the USB device the profile names,
    by usb_serial (a USB-serial bridge's own serial number, or a native-USB PicoMite's, which is its chip's ID) or, for
    a bridge that has none (a CH340), usb_location (the hub socket it is plugged into: stable while the lead stays
    there); else the profile's port. Peter, 12 December 2026: "The profiles can't work tied to a port because they keep
    changing". A board named by USB that is not there stops the run with a list of what is: no port is tried by typing
    into it, since another session's board may be on it."""
    if PORT_OVERRIDE:
        return PORT_OVERRIDE
    ser, loc = str(st.get("usb_serial") or "").strip().upper(), str(st.get("usb_location") or "").strip()
    if not ser and not loc:
        if st.get("port"):
            return st["port"]
        raise IOError("%s: the profile names no usb_serial, usb_location or port" % name)
    from serial.tools import list_ports
    ports = sorted(list_ports.comports(), key=lambda p: p.device)
    if ser:
        hits = [p for p in ports if (p.serial_number or "").strip().upper() == ser]
    else:
        hits = [p for p in ports if (p.location or "").split(":")[0] == loc]
    if len(hits) == 1:
        return hits[0].device
    table = "\n".join("  %-6s %-9s serial=%-18s location=%-14s %s" % (
        p.device, "%04X:%04X" % (p.vid, p.pid) if p.vid is not None else "-", p.serial_number or "-",
        (p.location or "-").split(":")[0], p.description) for p in ports) or "  (no serial ports)"
    raise IOError("%s: %s the profile's %s (--port COMx to name one). The ports here:\n%s" % (
        name, "no port has" if not hits else "%d ports have" % len(hits),
        "usb_serial %s" % ser if ser else "usb_location %s" % loc, table))


def open_board(st, name="the station"):
    """The station's console, opened on the port find_port gives; looked up again whenever it is reopened."""
    return Board(find_port(st, name), st.get("baud", 115200), finder=lambda: find_port(st, name))


def check_chip(b, st, name):
    """MM.INFO(ID), the chip's own number, against the profile's chip_id: a board swapped behind the same bridge (as
    the PC3 behind COM59 was on 12 December 2026) is refused. A PicoMite gives the first 11 hex digits of its ID (its
    USB serial number has all 16), a CMM2 24: one must begin the other. Returns the board's ID ("" if it has none).
    A profile with any_board = true takes any board its device names, as a CMM2's MM.DEVICE$ is the board's kind (the
    Colour Maximite 2 G3s are the same board: Peter, 13 December 2026): one that is not chip_id's runs, with a note,
    and its ID is in the results. A PicoMite's MM.DEVICE$ names the firmware build, not the board, so not there."""
    got = b.cmd("PRINT MM.INFO(ID)").strip().upper()
    if not re.fullmatch(r"[0-9A-F]{8,32}", got):
        got = ""
    want = str(st.get("chip_id") or "").strip().upper()
    if want and not (got and (got.startswith(want) or want.startswith(got))):
        if st.get("any_board") and st.get("device"):
            print("  note: this board's MM.INFO(ID) is %s, not the profile's %s: another %s, run here as any_board "
                  "allows" % (got or "(none)", want, st["device"]))
            return got
        raise IOError("%s: the profile's chip_id is %s and this board's MM.INFO(ID) is %s: another board on the same "
                      "port?" % (name, want, got or "(none)"))
    if not want and got:
        print("  note: the profile has no chip_id; this board's MM.INFO(ID) is %s" % got)
    return got


def hard_reset(b, st, log):
    """The profile's reset command (a debug probe, an ST-Link), for a station that no longer answers Ctrl-C.
    True if it has a prompt again within a minute."""
    cmd = st.get("reset")
    if not cmd:
        return False
    import subprocess
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=90, cwd=st.get("reset_cwd") or None)
        log.write("--- RESET %s\n%s\n" % (cmd[0], (r.stdout + r.stderr)[-600:]))
    except Exception as ex:
        log.write("--- RESET failed: %s\n" % ex)
        return False
    b.reopen(30)                                       # (a USB console went away with the chip)
    b.wait_boot(30)                                    # nothing typed while it starts
    for _ in range(12):
        try:
            b.drain(0.2)
        except serial.SerialException:
            b.reopen(10)
            continue
        if b.attention():
            return True
        time.sleep(5)
    return False


def run(station, only=None, tiers=TIERS, keep=False, skip=(), build=None):
    st = tomllib.load(open(os.path.join(HERE, "stations", station + ".toml"), "rb"))
    if build:                                          # the station is running another build for now: checked
        st["build"] = build                            # against that build's surface, whatever MM.DEVICE$ says
        st.pop("device", None)
    st.setdefault("dir", "A:/ct")
    stamp = time.strftime("%Y%m%d_%H%M%S")
    outdir = os.path.join(HERE, "results", "%s_%s" % (station, stamp))
    os.makedirs(outdir, exist_ok=True)
    log = open(os.path.join(outdir, "console.log"), "w", encoding="utf-8")
    preamble = read_text(os.path.join(HERE, "preamble.bas")).replace("@CTDIR@", st["dir"])
    preamble = preamble.replace("@CTPINS@", ",".join(p2.upper() for p2 in st.get("pins", [])))
    preamble = preamble.replace("@CTFAMILY@", st["family"])
    globals()["FAMILY"] = st["family"]
    xf = load_xfail()
    b = open_board(st, station)
    cache = os.path.join(HERE, "results", station + "_sent.json")
    SENT.clear()
    if os.path.exists(cache):
        SENT.update(json.load(open(cache)))
    SENT.pop("_run", None)
    res = {"station": station, "started": stamp, "protocol": PROTOCOL, "modules": []}
    red = []
    t_start = time.time()
    try:
        if not b.attention():
            raise IOError("%s: no prompt on %s" % (station, b.port))
        res["version"] = b.cmd("PRINT MM.VER").strip()
        res["device"] = b.cmd("PRINT MM.DEVICE$").strip()
        res["port"] = b.port
        print("%s: %s, MM.VER %s, on %s" % (station, res["device"], res["version"], b.port))
        want = st.get("device")
        if want and want.lower() not in res["device"].lower():
            raise IOError("%s: the profile expects %r, the board says %r" % (station, want, res["device"]))
        res["chip_id"] = check_chip(b, st, station)
        if res["chip_id"] and SENT.get("_chip") != res["chip_id"]:   # the record is another board's card (or older
            if SENT:                                                 # than the board's ID in it): send everything
                print("  note: the record of files sent is not this board's: every file is sent again")
            SENT.clear()
        if res["chip_id"]:
            SENT["_chip"] = res["chip_id"]
        if "--no-restart" not in sys.argv:             # every run from the same state: the board as a reset leaves it
            if not b.restart():
                raise IOError("%s: no prompt after CPU RESTART" % station)
            print("  CPU RESTART: the board is as a reset leaves it")

        # the test folder, and the program in memory kept
        top = st["dir"]
        if st["family"] == "cmm2" and top.upper().startswith("A:"):
            # A: is the SD card on a CMM2. "Unused" is a card not yet read (MKDIR reads it); "Not present" stops here
            sd = b.cmd("PRINT MM.INFO(SDCARD)").strip()
            if sd.lower().startswith("not present"):
                raise IOError("%s: no SD card (MM.INFO(SDCARD) says %r): A:, the test folder's drive, is the card" % (station, sd))
        # a test folder on another drive than A: (an SD card's B:/ct, 19 December 2026): MKDIR and CHDIR work only on
        # the current drive ("Only valid on current drive"), so the drive is changed first, before each CHDIR too
        other_drive = len(top) > 1 and top[1] == ":" and top[0].upper() != "A"
        if other_drive:
            log.write(b.cmd('DRIVE "%s:"' % top[0].upper()) + "\n")
        mk = b.cmd('MKDIR "%s"' % top)
        log.write(mk + "\n")                           # an error here is "it is already there", if it is there
        if b.cmd('PRINT MM.INFO(EXISTS DIR "%s")' % top).strip() in ("", "0"):
            raise IOError("%s: the test folder %s cannot be made: %s" % (station, top, mk.strip()[:120] or "(no message)"))
        if other_drive:
            b.cmd('DRIVE "A:"')                        # (home, read below, is where a restart leaves the board)
        # RUN "file" replaces the program in memory. A test station keeps no program there that needs putting back
        # (Peter, 14 December 2026: the save and the LOAD at the end went; a CMM2 has no LOAD, which was "Syntax" at
        # the end of each run), so what was in memory is only noted in the results.
        res["program_before"] = b.cmd("PRINT MM.INFO(CURRENT)").strip()

        caps, info, surface = capabilities(b, st, log)
        caps.add(st["family"].upper())

        # the kernel: the one program compared with a golden file; what the preamble relies on
        ktext = read_text(os.path.join(HERE, "kernel", "k00.bas"))
        kwant = [l.rstrip() for l in read_text(os.path.join(HERE, "kernel", "k00.expected")).strip().split("\n")]
        send(b, st, "k00.bas", ktext)
        out, how, secs = run_file(b, st, "k00.bas", 30)
        log.write("=== kernel (%s, %.1fs)\n%s\n" % (how, secs, out))
        kgot = [l.rstrip() for l in out.split("\n") if l.startswith("K")]
        if how != "ok" or kgot != kwant:
            print("  KERNEL FAILED: the station's run stops here. Got:\n    " + "\n    ".join(kgot or [out[-300:]]))
            res["kernel"] = "FAIL"
            red.append("kernel")
            return finish(res, red, outdir, log, t_start)
        res["kernel"] = "ok"
        print("  kernel ok")

        # the probe: what cannot be read from the keyword lists
        send(b, st, "probe.bas", read_text(os.path.join(HERE, "probe.bas")))
        out, how, secs = run_file(b, st, "probe.bas", 30)
        log.write("=== probe (%s)\n%s\n" % (how, out))
        for line in out.split("\n"):
            m = re.match(r"#CT CAP (\w+)=(.*)$", line.strip())
            if m:
                info[m.group(1)] = m.group(2).strip()
                if m.group(2).strip() not in ("0", "", "no"):
                    caps.add(m.group(1).upper())
        # names for what the keyword lists and the device name show, so that a module's REQ can be short
        dev = res["device"].upper()
        for chip in ("RP2040", "RP2350"):
            if chip in dev:
                caps.add(chip)
        for cap, key in (("STRUCT", "CMD:TYPE"), ("FRAMEBUFFER", "CMD:FRAMEBUFFER"), ("LOADER", "CMD:USER"),
                         ("GUICONTROLS", "FUN:CTRLVAL("), ("THREADS", "CMD:THREAD"), ("LONGSTRING", "CMD:LONGSTRING")):
            if key in caps:
                caps.add(cap)
        res["info"], res["capabilities"] = info, sorted(c for c in caps if ":" not in c)
        json.dump(surface, open(os.path.join(outdir, "surface.json"), "w"), indent=1)
        print("  capabilities: " + " ".join(res["capabilities"]))
        print("  surface: %d commands, %d functions" % (len(surface["commands"]), len(surface["functions"])))
        res["notes"] = []
        exp = load_surface(st.get("build"))
        if exp is None:
            res["notes"].append("no surface file for build %s: run tools/gen_surface.py" % st.get("build"))
            print("  note: " + res["notes"][-1])
        else:
            diffs = []
            for mine, theirs, what in ((surface["commands"], exp["list_commands"], "command"), (surface["functions"], exp["list_functions"], "function")):
                a, b2 = {n.upper() for n in mine}, {n.upper() for n in theirs}
                diffs += ["%s %s is on the board and not in the source's list" % (what, n) for n in sorted(a - b2)]
                diffs += ["%s %s is in the source's list and not on the board" % (what, n) for n in sorted(b2 - a)]
            row = {"name": "surface", "tier": "static", "covers": [], "passed": 0 if diffs else 1, "skipped": 0, "xfailed": [], "fixed": [],
                   "failed": [{"n": str(i + 1), "label": d, "detail": d, "xfail": None} for i, d in enumerate(diffs)],
                   "problems": [], "class": "FAIL" if diffs else "PASS", "secs": 0}
            res["modules"].append(row)
            if diffs:
                red.append("surface")
            print("  surface    %s the board's keywords %s surface/%s/%s.json" % (row["class"], "differ from" if diffs else "are those of", exp["_version"], st["build"]))
            for d in diffs:
                print("      FAIL " + d)
        for what in ("commands", "functions"):         # the firmware's own count against the names it listed
            if surface.get("total_" + what) not in (None, len(surface[what])):
                res["notes"].append("LIST %s shows %d names and says 'Total of %d'" % (what.upper(), len(surface[what]), surface["total_" + what]))
                print("  note: " + res["notes"][-1])

        peer = None
        home = b.cmd("PRINT CWD$").strip()              # programs run from the test folder; put back at the end
        for m in modules(tiers) + (borrowed() if "borrowed" in tiers else []):
            if (only and m["name"] not in only) or m["name"] in skip:
                continue
            row = {"name": m["name"], "tier": m["tier"], "covers": m["head"]["COVERS"]}
            res["modules"].append(row)
            d = m["head"]["DIALECT"]
            missing = [r for r in m["head"]["REQ"] if r not in caps]
            only_builds = m.get("borrowed", {}).get("builds")
            if only_builds and st.get("build") not in only_builds:
                missing.append("build " + "/".join(only_builds))
            if FORCE and d not in ("any", st["family"]):       # --force: try a module on a firmware it was not written
                d = "any"                                      # for, to see whether it is really that firmware's own
            if d not in ("any", st["family"]) or missing:
                row["class"] = "NOT-APPLICABLE"
                row["note"] = "dialect %s" % d if d not in ("any", st["family"]) else "needs " + " ".join(missing)
                print("  %-10s n/a   (%s)" % (m["name"], row["note"]))
                continue
            if "borrowed" not in m and "@PEER" in m["text"] + " ".join(m["head"].get("PRE", [])) + str(m["head"].get("ARGS")):
                if peer is None:                       # the bench's end of the network tier (tools/peer.py)
                    sys.path.insert(0, os.path.join(HERE, "tools"))
                    import peer as peer_mod
                    pip = st.get("peer_ip") or peer_mod.local_ip(info.get("WIFI", "0.0.0.0"))
                    # a port of its own for each run on this PC at once: 47011, or the next ten up that is free
                    # (in tens: the modules use the port above the peer's as one where nothing listens)
                    pport, servers = int(st.get("peer_port", 47011)), None
                    for pport in range(pport, pport + 100, 10):
                        try:
                            servers = peer_mod.start("0.0.0.0", pport)
                            break
                        except OSError:
                            continue
                    if servers is None:
                        raise IOError("no free port for the network modules' peer from %d up" % int(st.get("peer_port", 47011)))
                    peer = (pip, pport, servers)
                    print("  the peer for the network modules is %s:%d" % (pip, pport))
                for k in ("text",):
                    m[k] = m[k].replace("@PEERIP@", peer[0]).replace("@PEERPORT@", str(peer[1]))
                if m["head"].get("ARGS"):
                    m["head"]["ARGS"] = m["head"]["ARGS"].replace("@PEERIP@", peer[0]).replace("@PEERPORT@", str(peer[1]))
            text = m["text"] if "borrowed" in m else m["text"].replace("@CTDIR@", st["dir"]).replace("@CTFAMILY@", st["family"]).rstrip("\n") + "\n" + preamble
            long = [i + 1 for i, l in enumerate(text.split("\n")) if len(l) > 255]
            if long and "borrowed" not in m:           # MMBasic refuses the whole program: say which line
                row.update(passed=0, skipped=0, failed=[], xfailed=[], fixed=[], secs=0, problems=["line %d is longer than 255 characters" % long[0]])
                row["class"] = "FAIL"
                red.append(m["name"])
                print("  %-10s FAIL  line %d is longer than 255 characters" % (m["name"], long[0]))
                continue
            try:
                # the test folder, before every module: the modules open their files by name, and a firmware that
                # crashed and restarted itself during the module before (the run going on from its prompt) is in A:/
                if other_drive:
                    b.cmd('DRIVE "%s:"' % top[0].upper())
                cd = b.cmd('CHDIR "%s"' % top)
                if cd.strip():
                    log.write("--- CHDIR %s\n%s\n" % (top, cd))
                send(b, st, m["name"] + ".bas", text)
                for aux in m["head"].get("AUX", []):   # a second file the module needs (a program it chains to)
                    aux = aux.replace("@CTFAMILY@", st["family"])
                    ap = os.path.join(HERE, m["tier"], aux)
                    if not aux.lower().endswith((".bas", ".txt")):      # an image: sent as it is, to its exact length
                        if not os.path.exists(ap):
                            raise IOError("%s is not built: python native/build.py" % aux)
                        send(b, st, os.path.basename(aux), None, open(ap, "rb").read())
                        continue
                    t2 = read_text(ap).replace("@CTDIR@", st["dir"])
                    plain = re.match(r"'\s*AUXILIARY\s+PLAIN\b", t2.lstrip(), re.I) or not aux.lower().endswith(".bas")
                    send(b, st, aux, t2 if plain else t2.rstrip("\n") + "\n" + preamble)
                for src, dst in m["head"].get("PUT", []):
                    src = src.replace("@CTFAMILY@", st["family"])
                    root, _, rel = src.partition(":")          # root:path in a firmware tree, or a file of the suite's
                    sp = os.path.join(SUITE["roots"][root], rel) if rel and root in SUITE["roots"] else os.path.join(HERE, m["tier"], src)
                    if not os.path.exists(sp):
                        raise IOError("%s is not there%s" % (sp, ": python native/build.py" if root not in SUITE["roots"] else ""))
                    dst = dst.replace("@CTDIR@", st["dir"])
                    if "/" in dst.split(":", 1)[-1].strip("/"):          # its folder, if it is not the drive's root
                        log.write(b.cmd('MKDIR "%s"' % dst.rsplit("/", 1)[0]) + "\n")
                    send(b, st, dst, None, open(sp, "rb").read())
                for c in m["head"].get("PRE", []):     # an error here shows in the log; the module's own checks judge
                    log.write("--- PRE %s\n%s\n" % (c, b.cmd(c.replace("@CTDIR@", st["dir"]), 60)))
                out, how, secs = run_file(b, st, m["name"] + ".bas", m["head"]["TIME"], m["head"].get("ARGS"), m["head"].get("ANSWER"))
                if how == "ok":
                    for c in m["head"].get("POST", []):
                        log.write("--- POST %s\n%s\n" % (c, b.cmd(c.replace("@CTDIR@", st["dir"]), 60)))
            except (IOError, TimeoutError) as ex:
                out, how, secs = str(ex), "HUNG", 0.0
                b.attention()
            if peer:                                   # a TFTP command of a module that crashed or ran out of time:
                peer_mod.end_of_module()               # the peer sends nothing more into the next module
            log.write("=== %s (%s, %.1fs)\n%s\n" % (m["name"], how, secs, out))
            log.flush()
            if st.get("tidy") and how == "ok":         # a small drive: nothing of the module is left on it
                for f in [m["name"] + ".bas"] + [os.path.basename(x) for x in m["head"].get("AUX", [])]:
                    b.cmd('KILL "%s/%s"' % (top, f), 20)
                    SENT.pop(f, None)
            p = parse_borrowed(out, m["borrowed"], st["family"]) if "borrowed" in m else parse_ct(out, m["head"].get("EXPECT"), m["head"].get("TALLY"))
            row.update(secs=round(secs, 1), passed=len(p["ok"]), skipped=len(p["skip"]), failed=[], xfailed=[], fixed=[])
            for n, rest in p["fail"]:
                label = rest.split(" | ")[0]
                why = is_xfail(xf, station, m["name"], label)
                (row["xfailed"] if why else row["failed"]).append({"n": n, "label": label, "detail": rest, "xfail": why})
            for n, rest in p["ok"]:
                if is_xfail(xf, station, m["name"], rest):
                    row["fixed"].append(rest)
            problems = []
            if how != "ok":
                problems.append(how)
            if not p["begin"]:
                problems.append("no BEGIN")
            elif p["end"] is None:
                problems.append("no END")
            else:
                c = p.get("console", 0)                    # the runner's own console checks are not in the module's END
                mine = lambda rows: len([x for x in rows if x[0].isdigit()])   # a1, c1: a program's, the runner's
                own = (mine(p["ok"]), mine(p["fail"]), mine(p["skip"]))
                if p["end"] != own:
                    problems.append("END's counts %s differ from the lines read %s" % (p["end"], own))
            if p["errors"]:
                problems.append("error: " + " / ".join(p["errors"])[:200])
            # a crash that the firmware restarted from, prompt and all, so that the run went on as if the module had
            # ended: a CMM2 from December 2026 says "Restarted after a crash"; a PicoMite prints its registers on two
            # lines that begin "*** FAULT" before its restart banner (a watchdog restart prints neither)
            crash = re.search(r"^.*Restarted after a crash.*$", out, re.M | re.I) or re.search(r"\*\*\* FAULT\b[^\n]*", out)
            if crash:
                problems.append("the firmware crashed and restarted: " + crash.group(0).strip()[:120])
            row["problems"] = problems
            bad = bool(row["failed"] or problems)
            row["class"] = "FAIL" if bad else ("XFAIL" if row["xfailed"] else "PASS")
            if bad:
                red.append(m["name"])
            print("  %-10s %-5s %3d ok %2d fail %2d xfail %2d skip  %5.1fs%s" % (
                m["name"], row["class"], row["passed"], len(row["failed"]), len(row["xfailed"]), row["skipped"], secs,
                "  " + "; ".join(problems) if problems else ""))
            for f in row["failed"]:
                print("      FAIL %s %s" % (f["n"], f["detail"]))
            for f in row["fixed"]:
                print("      fixed on %s: take it off its entry in xfail.toml: %s" % (station, f))
            if how == "HUNG":
                if not hard_reset(b, st, log):
                    print("  the station does not answer: the run stops here")
                    break
                print("  the station did not answer and was reset (%s): the run goes on" % st["reset"][0])
        if b.attention():
            if other_drive:
                b.cmd('DRIVE "%s:"' % (home[0].upper() if len(home) > 1 and home[1] == ":" else "A"))
            b.cmd('CHDIR "%s"' % home)
        return finish(res, red, outdir, log, t_start)
    finally:
        json.dump(SENT, open(cache, "w"))
        b.close()
        log.close()


def finish(res, red, outdir, log, t_start):
    res["seconds"] = round(time.time() - t_start, 1)
    res["red"] = red
    ms = res["modules"]
    tot = lambda k: sum(len(m.get(k, [])) if isinstance(m.get(k), list) else m.get(k, 0) for m in ms)
    res["totals"] = {"modules": len([m for m in ms if m["class"] != "NOT-APPLICABLE"]), "passed": tot("passed"),
                     "failed": tot("failed"), "xfailed": tot("xfailed"), "skipped": tot("skipped")}
    json.dump(res, open(os.path.join(outdir, "result.json"), "w"), indent=1)
    with open(os.path.join(outdir, "SUMMARY.md"), "w", encoding="utf-8") as f:
        f.write("# %s: %s\n\n%s, MM.VER %s%s. %s. %.0f s.\n\n" % (
            res["station"], "GREEN" if not red else "RED", res.get("device", "?"), res.get("version", "?"),
            ", MM.INFO(ID) %s" % res["chip_id"] if res.get("chip_id") else "", res["started"], res["seconds"]))
        f.write("| module | tier | class | ok | fail | xfail | skip | secs | note |\n|---|---|---|---|---|---|---|---|---|\n")
        for m in ms:
            f.write("| %s | %s | %s | %s | %s | %s | %s | %s | %s |\n" % (
                m["name"], m["tier"], m["class"], m.get("passed", ""), len(m.get("failed", [])), len(m.get("xfailed", [])),
                m.get("skipped", ""), m.get("secs", ""), "; ".join(m.get("problems", []) or [m.get("note", "")]).replace("|", "/")))
        for n in res.get("notes", []):
            f.write("\nNote: %s.\n" % n)
        for m in ms:
            for x in m.get("failed", []):
                f.write("\n- **%s** FAIL %s %s" % (m["name"], x["n"], x["detail"]))
            for x in m.get("xfailed", []):
                f.write("\n- %s xfail %s %s (%s)" % (m["name"], x["n"], x["detail"], x["xfail"]))
        f.write("\n")
    t = res["totals"]
    print("%s: %s  %d modules, %d ok, %d fail, %d xfail, %d skip, %.0f s  -> %s" % (
        res["station"], "GREEN" if not red else "RED (%s)" % ", ".join(red), t["modules"], t["passed"], t["failed"],
        t["xfailed"], t["skipped"], res["seconds"], outdir))
    return 0 if not red else 1


def main():
    a = [x for x in sys.argv[1:] if x not in ("--force", "--no-restart")]
    if not a:
        print(__doc__)
        return 2

    def opt(name, default=None):
        if name in a:
            i = a.index(name)
            v = a[i + 1]
            del a[i:i + 2]
            return v
        return default

    globals()["PORT_OVERRIDE"] = opt("--port")
    try:
        return command(a, opt)
    except (IOError, TimeoutError) as ex:              # a board not found, not answering, or not the one named
        print(str(ex))
        return 2


def command(a, opt):
    if a[0] == "list":
        for m in modules(TIERS):
            h = m["head"]
            print("%-5s %-10s req=%-22s %s  covers: %s" % (m["tier"], m["name"], ",".join(h["REQ"]) or "-", h["DIALECT"], " ".join(h["COVERS"])))
        return 0
    if a[0] == "card":                                 # the human check's picture, tone and key (human/SHEET.md)
        st = tomllib.load(open(os.path.join(HERE, "stations", a[1] + ".toml"), "rb"))
        st.setdefault("dir", "A:/ct")
        wait = opt("--wait", "60")
        b = open_board(st, a[1])
        try:
            if not b.attention():
                print("%s does not answer on %s" % (a[1], b.port))
                return 1
            check_chip(b, st, a[1])
            b.cmd('MKDIR "%s"' % st["dir"])            # (no program saved or put back: as run's)

            b.xmodem_send(st["dir"] + "/_card.bas", read_text(os.path.join(HERE, "human", "testcard.bas")).replace("\n", "\r\n").encode("latin-1"))
            tone = "tone " if "AUDIO" in [c.upper() for c in st.get("capabilities", [])] else ""
            print("%s: the test card is on its screen%s. Press a key on its keyboard (within %s s)." % (a[1], " and a tone plays" if tone else "", wait))
            b.send_line('RUN "%s/_card.bas", "%swait %s"' % (st["dir"], tone, wait))
            out, ok = b.wait_prompt(int(wait) + 30)
            key = re.search(r"#CT KEY (\w+)", out)
            print("%s: picture %s; tone %s; key %s" % (a[1], "shown (" + re.search(r"#CT CARD (\S+)", out).group(1) + ")" if "#CT CARD" in out else "NOT shown: " + out.strip()[-120:],
                                                      "played" if "#CT TONE" in out else "not played", "seen (code %s)" % key.group(1) if key and key.group(1) != "none" else "not seen"))
            return 0 if ok and "#CT CARD" in out else 1
        finally:
            b.close()
    if a[0] == "reset":                                # the profile's reset command, then a prompt
        st = tomllib.load(open(os.path.join(HERE, "stations", a[1] + ".toml"), "rb"))
        b = open_board(st, a[1])
        try:
            ok = hard_reset(b, st, sys.stdout)
            print("%s: %s" % (a[1], "reset, and it answers" if ok else "no prompt after the reset command"))
            return 0 if ok else 1
        finally:
            b.close()
    if a[0] == "static":
        return static()
    if a[0] == "ledger":
        return ledger(a[1])
    if a[0] == "cmd":
        st = tomllib.load(open(os.path.join(HERE, "stations", a[1] + ".toml"), "rb"))
        b = open_board(st, a[1])
        try:
            if not b.attention():
                print("%s does not answer on %s" % (a[1], b.port))
                return 1
            check_chip(b, st, a[1])
            for c in a[2:]:
                print("--- " + c)
                print(b.cmd(c, 30))
        finally:
            b.close()
        return 0
    if a[0] == "run":
        only = opt("--only")
        skip = opt("--skip")
        build = opt("--build")
        tiers = opt("--tier")
        keep = "--keep" in a
        return run(a[1], set(only.split(",")) if only else None, tuple(tiers.split(",")) if tiers else TIERS, keep,
                   set(skip.split(",")) if skip else (), build)
    print(__doc__)
    return 2


if __name__ == "__main__":
    sys.exit(main())
