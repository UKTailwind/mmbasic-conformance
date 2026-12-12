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
                     TFTP same=N refused=N failed=N sum=S err=text
                     same: round trips that came back identical; refused: reads refused when first asked (asked
                     again half a second later); failed: rounds that did not finish; sum: the sum of the bytes last
                     written; err: the first error's text
    GET /fixture ... an HTTP request: answers the fixture (5000 bytes, byte i = (i * 7 + 3) & 255) and closes
  UDP: every datagram is remembered for UDPLAST and sent back to its sender.

  python tools/peer.py [port]      run it by hand, to try a station from its prompt
"""
import socket, socketserver, struct, sys, threading, time

FIXTURE = bytes((i * 7 + 3) & 255 for i in range(5000))
state = {"udp": b"NONE"}


def big(n):
    return bytes(33 + i % 90 for i in range(n))


class TftpError(Exception):
    pass


def _tftp_sock():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.settimeout(1.5)
    return s


def tftp_put(ip, name, data):
    """data to name on the station. A block is sent again after 1.5 s of silence: the server acknowledges a block
    it already has a second time, so that is safe. The request is sent once only: a second one while the first is
    being served is refused."""
    s = _tftp_sock()
    try:
        s.sendto(struct.pack(">H", 2) + name.encode() + b"\0octet\0", (ip, 69))
        try:
            d, to = s.recvfrom(600)
        except socket.timeout:
            raise TftpError("no answer to the write request")
        if d[:2] == b"\0\5":
            raise TftpError("write refused: " + d[4:].split(b"\0")[0].decode("latin-1"))
        blk = 1
        for i in range(0, len(data) + 1, 512):
            chunk = data[i:i + 512]
            for attempt in range(10):
                s.sendto(struct.pack(">HH", 3, blk & 0xFFFF) + chunk, to)
                try:
                    d, _ = s.recvfrom(600)
                except socket.timeout:
                    continue
                if d[:2] == b"\0\5":
                    raise TftpError("write: " + d[4:].split(b"\0")[0].decode("latin-1"))
                if d[:4] == struct.pack(">HH", 4, blk & 0xFFFF):
                    break
            else:
                raise TftpError("no ACK for block %d" % blk)
            blk += 1
    finally:
        s.close()


def tftp_get(ip, name):
    """name from the station. The request is sent once and an ACK is never sent again unasked (the server answers
    one for the wrong block with an error); a lost packet is put right by the server, which sends its last block
    again after 10 s, and that block is acknowledged again."""
    s = _tftp_sock()
    s.settimeout(13)
    out, want = b"", 1
    try:
        s.sendto(struct.pack(">H", 1) + name.encode() + b"\0octet\0", (ip, 69))
        while True:
            try:
                d, to = s.recvfrom(600)
            except socket.timeout:
                raise TftpError("nothing from the server for 13 s at block %d" % want)
            if d[:2] == b"\0\5":
                raise TftpError("read refused: " + d[4:].split(b"\0")[0].decode("latin-1"))
            blk = struct.unpack(">H", d[2:4])[0]
            if blk == want & 0xFFFF:
                out += d[4:]
                want += 1
            s.sendto(struct.pack(">HH", 4, (want - 1) & 0xFFFF), to)
            if blk == (want - 1) & 0xFFFF and len(d) - 4 < 512:
                break
        s.settimeout(0.3)                       # the last ACK may be lost: if the last block comes again soon,
        try:                                    # acknowledge it again (after that the server's own timer ends it)
            d, to = s.recvfrom(600)
            if d[:2] == b"\0\3":
                s.sendto(struct.pack(">HH", 4, (want - 1) & 0xFFFF), to)
        except socket.timeout:
            pass
        return out
    finally:
        s.close()


def tftp_rounds(ip, name, size, rounds):
    """The TFTP command's answer: see the top of the file."""
    same = refused = failed = total = 0
    err = ""
    for r in range(rounds):
        data = bytes((i * 7 + 3 + r * 31) & 255 for i in range(size))
        total = sum(data)
        try:
            tftp_put(ip, name, data)
            try:
                back = tftp_get(ip, name)       # at once: nothing between the write's last ACK and this request
            except TftpError as e:
                if "refused" not in str(e):
                    raise
                refused += 1
                err = err or str(e)
                time.sleep(0.5)
                back = tftp_get(ip, name)
            if back == data:
                same += 1
            else:
                err = err or "%d bytes came back, %d were sent" % (len(back), len(data))
        except (TftpError, OSError) as e:
            failed += 1
            err = err or str(e)
            if failed >= 2:                     # (enough: the station is waiting for the answer)
                break
            time.sleep(12)                      # (the server's timer ends an unfinished transfer after 10 s)
    return "TFTP same=%d refused=%d failed=%d sum=%d err=%s" % (same, refused, failed, total, err)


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
    allow_reuse_address = True
    daemon_threads = True


def start(ip, port):
    """The two servers, each in a thread of its own; returns them (shutdown() ends one)."""
    t = Threaded((ip, port), Tcp)
    u = socketserver.UDPServer((ip, port), Udp)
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
