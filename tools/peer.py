"""peer.py: the other end of the network tier, run by mmct.py on the bench's PC while a net-tier module runs.

One port, TCP and UDP:
  TCP, a line at a time:
    ECHO text        answers text and CR LF
    DELAY ms text    the same, after ms milliseconds
    BIG n            answers n bytes, byte i being (i * 7 + 3) & 255... as printable text: chr(33 + i % 90)
    UDPLAST          answers the last datagram received (or NONE) and CR LF
    TFTP ip name size rounds
                     the peer as a TFTP client of the station at ip: rounds times, size bytes written to name and
                     read back at once (no pause after the write's last ACK). Answers one line:
                     TFTP same=N refused=N failed=N rounds=N resent=N busy=N secs=S slowest=S sum=S err=text
                     rounds: round trips finished (fewer than asked if lost packets used up the time); same: those
                     that came back identical; refused: reads refused when first asked (asked again half a second
                     later); failed: rounds that did not finish; resent: packets sent again or received twice, and
                     busy: times the server was found still in the transfer before (both are the Wi-Fi's lost
                     packets, made good as a real client makes them good); secs: the time all the rounds took,
                     slowest: the longest round's (a 10 KB round trip takes under a second on a good link);
                     sum: the sum of the bytes last written;
                     err: the first error's text
    GET /fixture ... an HTTP request: answers the fixture (5000 bytes, byte i = (i * 7 + 3) & 255) and closes
  UDP: every datagram is remembered for UDPLAST and sent back to its sender.

  python tools/peer.py [port]      run it by hand, to try a station from its prompt
"""
import os, socket, socketserver, struct, sys, threading, time

FIXTURE = bytes((i * 7 + 3) & 255 for i in range(5000))
state = {"udp": b"NONE"}


def big(n):
    return bytes(33 + i % 90 for i in range(n))


class TftpError(Exception):
    pass


TFTP_PORT = 69
SERVER_WAIT = 10.0          # the server's own time-out (lwIP's TFTP_TIMEOUT_MSECS): it resends, or gives up, after this
BUSY = b"one connection"    # the server's refusal while it is in a transfer: "Only one connection at a time is supported"
tftp_stats = {"resent": 0, "busy": 0}
module_ends = [0]           # counted by mmct.py (end_of_module); a TFTP command stops sending when it changes


def end_of_module():
    """mmct.py: a module has ended. A TFTP command still going stops before its next packet: its module crashed
    (the station restarted, and its TFTP server answers again) or ran out of time, and nobody waits for the answer.
    Without this the rounds left go on into the next module (seen 12 December 2026: a PC3 that crashed in the TFTP
    module was sent four more transfers during the web client module)."""
    module_ends[0] += 1


class Stopped(TftpError):
    pass


def _going(gen):
    """Before each packet: still the module that asked?"""
    if gen is not None and module_ends[0] != gen:
        raise Stopped("the module that asked has ended")


def _tftp_sock():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.settimeout(1.5)
    return s


def _err(d):
    return d[4:].split(b"\0")[0].decode("latin-1")


def _settle(prev, gen=None):
    """The server still in the read before (its last ACK was lost on the way): it sends that read's last block again
    after its time-out. Wait for it on that read's socket and acknowledge it again, which frees the server."""
    if not prev:
        time.sleep(SERVER_WAIT + 1)
        return
    sock, ack, to = prev
    sock.settimeout(SERVER_WAIT + 2)
    try:
        d, _ = sock.recvfrom(600)
        if d[:2] == b"\0\3":
            _going(gen)
            sock.sendto(ack, to)
            time.sleep(0.2)
    except (socket.timeout, OSError):
        pass


def tftp_put(ip, name, data, prev=None, gen=None):
    """data to name on the station, as a real client sends it: a lost packet costs time, not the transfer.
    The request is sent again after 1.5 s of silence (three times at most). If the server says it is busy, it is still
    in an earlier transfer whose last packet was lost: that is settled (prev: the read before, see _settle) or waited
    out, and the request made again. A block is sent again after 1.5 s of silence: the server acknowledges a block it
    already has a second time, so that is safe."""
    s = _tftp_sock()
    try:
        d = to = None
        for attempt in range(4):
            _going(gen)
            s.sendto(struct.pack(">H", 2) + name.encode() + b"\0octet\0", (ip, TFTP_PORT))
            try:
                d, to = s.recvfrom(600)
            except socket.timeout:
                d = None
                tftp_stats["resent"] += 1
                continue
            if d[:2] == b"\0\5" and BUSY in d.lower():
                tftp_stats["busy"] += 1
                d = None
                _settle(prev, gen)
                prev = None
                continue
            break
        if d is None:
            raise TftpError("no answer to the write request")
        if d[:2] == b"\0\5":
            raise TftpError("write refused: " + _err(d))
        blk = 1
        for i in range(0, len(data) + 1, 512):
            chunk = data[i:i + 512]
            for attempt in range(10):
                _going(gen)
                s.sendto(struct.pack(">HH", 3, blk & 0xFFFF) + chunk, to)
                try:
                    d, _ = s.recvfrom(600)
                except socket.timeout:
                    tftp_stats["resent"] += 1
                    continue
                if d[:2] == b"\0\5":
                    if BUSY in d.lower():       # the answer to a request of ours that was sent twice: not this block's
                        continue
                    raise TftpError("write: " + _err(d))
                if d[:4] == struct.pack(">HH", 4, blk & 0xFFFF):
                    break
            else:
                raise TftpError("no ACK for block %d" % blk)
            blk += 1
    finally:
        s.close()


def tftp_get(ip, name, gen=None):
    """name from the station; returns its bytes and the read's socket, last ACK and the server's address (for
    _settle, should that ACK have been lost). The request is sent again only after the server's own time-out has
    passed in silence: had the server had it, it would have sent its first block again by then. An ACK is never sent
    again unasked (the server answers one for the wrong block with an error); a lost packet is put right by the
    server, which sends its last block again after its time-out, and that block is acknowledged again. A refusal
    ("Only one connection") is raised as "read refused": straight after a write it is the fault the module looks for."""
    s = _tftp_sock()
    s.settimeout(SERVER_WAIT + 3)
    out, want = b"", 1
    try:
        d = to = None
        for attempt in range(3):
            _going(gen)
            s.sendto(struct.pack(">H", 1) + name.encode() + b"\0octet\0", (ip, TFTP_PORT))
            try:
                d, to = s.recvfrom(600)
                break
            except socket.timeout:
                d = None
                tftp_stats["resent"] += 1
        if d is None:
            raise TftpError("no answer to the read request")
        while True:
            if d[:2] == b"\0\5":
                raise TftpError("read refused: " + _err(d))
            blk = struct.unpack(">H", d[2:4])[0]
            if blk == want & 0xFFFF:
                out += d[4:]
                want += 1
            else:
                tftp_stats["resent"] += 1       # the server's resend of a block already had: its ACK was lost
            ack = struct.pack(">HH", 4, (want - 1) & 0xFFFF)
            _going(gen)
            s.sendto(ack, to)
            if blk == (want - 1) & 0xFFFF and len(d) - 4 < 512:
                return out, (s, ack, to)
            try:
                d, to = s.recvfrom(600)
            except socket.timeout:
                raise TftpError("nothing from the server for %d s at block %d" % (SERVER_WAIT + 3, want))
    except BaseException:
        s.close()
        raise


def tftp_rounds(ip, name, size, rounds, budget=55.0):
    """The TFTP command's answer: see the top of the file. No new round is begun once budget seconds have gone (the
    station waits about 95 s for the answer), so rounds may be fewer than asked when packets were lost."""
    same = refused = failed = done = total = 0
    err, prev, t0, slowest = "", None, time.time(), 0.0
    gen = module_ends[0]                        # the module that asked: see end_of_module
    tftp_stats["resent"] = tftp_stats["busy"] = 0
    for r in range(rounds):
        if time.time() - t0 > budget:
            break
        data = bytes((i * 7 + 3 + r * 31) & 255 for i in range(size))
        tr = time.time()
        try:
            tftp_put(ip, name, data, prev, gen)
            total = sum(data)
            if prev:
                prev[0].close()
                prev = None
            try:
                back, prev = tftp_get(ip, name, gen)    # at once: nothing between the write's last ACK and this request
            except Stopped:
                raise
            except TftpError as e:
                if "refused" not in str(e):
                    raise
                refused += 1
                err = err or str(e)
                time.sleep(0.5)
                back, prev = tftp_get(ip, name, gen)
            done += 1
            slowest = max(slowest, time.time() - tr)
            if back == data:
                same += 1
            else:
                err = err or "%d bytes came back, %d were sent" % (len(back), len(data))
        except Stopped as e:
            err = err or str(e)
            break
        except (TftpError, OSError) as e:
            failed += 1
            err = err or str(e)
            if failed >= 2:                     # (enough: the station is waiting for the answer)
                break
            time.sleep(SERVER_WAIT + 2)         # (the server's timer ends an unfinished transfer)
            if module_ends[0] != gen:
                break
    if prev:
        prev[0].close()
    return "TFTP same=%d refused=%d failed=%d rounds=%d resent=%d busy=%d secs=%.1f slowest=%.1f sum=%d err=%s" % (
        same, refused, failed, done, tftp_stats["resent"], tftp_stats["busy"], time.time() - t0, slowest, total, err)


class Tcp(socketserver.StreamRequestHandler):
    def handle(self):
        self.connection.settimeout(20)
        try:
            while True:
                line = self.rfile.readline()
                if not line:
                    return
                s = line.decode("latin-1").strip()
                if s.startswith("GET "):
                    while self.rfile.readline().strip():       # the rest of the request's headers
                        pass
                    body = FIXTURE if s.split()[1].startswith("/fixture") else b"not here\n"
                    code = b"200 OK" if body is FIXTURE else b"404 Not Found"
                    self.wfile.write(b"HTTP/1.0 " + code + b"\r\nContent-Type: application/octet-stream\r\nContent-Length: "
                                     + str(len(body)).encode() + b"\r\nConnection: close\r\n\r\n" + body)
                    return
                if s.startswith("TFTP "):
                    a = s.split()
                    self.wfile.write(tftp_rounds(a[1], a[2], int(a[3]), int(a[4])).encode("latin-1") + b"\r\n")
                elif s.startswith("DELAY "):                   # DELAY ms text: text and CR LF, after that long
                    ms, _, text = s[6:].partition(" ")
                    time.sleep(int(ms) / 1000)
                    self.wfile.write(text.encode("latin-1") + b"\r\n")
                elif s.startswith("ECHO "):
                    self.wfile.write(s[5:].encode("latin-1") + b"\r\n")
                elif s.startswith("BIG "):
                    self.wfile.write(big(int(s[4:])))
                elif s == "UDPLAST":
                    self.wfile.write(state["udp"] + b"\r\n")
                else:
                    self.wfile.write(b"?\r\n")
                self.wfile.flush()
        except (OSError, ValueError, IndexError):
            return


class Udp(socketserver.BaseRequestHandler):
    def handle(self):
        data, sock = self.request
        state["udp"] = data
        sock.sendto(data, self.client_address)


class Threaded(socketserver.ThreadingMixIn, socketserver.TCPServer):
    # not on Windows: there SO_REUSEADDR lets a second run take a port that the first still has, and each then gets
    # some of the other's connections
    allow_reuse_address = os.name != "nt"
    daemon_threads = True


def start(ip, port):
    """The two servers, each in a thread of its own; returns them (shutdown() ends one)."""
    t = Threaded((ip, port), Tcp)
    try:
        u = socketserver.UDPServer((ip, port), Udp)
    except OSError:
        t.server_close()
        raise
    for srv in (t, u):
        threading.Thread(target=srv.serve_forever, daemon=True).start()
    return t, u


def local_ip(near):
    """This PC's address on the network the station is on (the same first three numbers), or its first address."""
    ips = [a[4][0] for a in socket.getaddrinfo(socket.gethostname(), None, socket.AF_INET)]
    pre = ".".join(near.split(".")[:3]) + "."
    return next((i for i in ips if i.startswith(pre)), ips[0] if ips else "127.0.0.1")


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 47011
    start("0.0.0.0", port)
    print("peer on port %d (TCP and UDP): Ctrl-C to end" % port)
    threading.Event().wait()
