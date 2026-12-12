"""build.py: the test images for the native tier, made with the firmware tree's own SDK (tools/sdk/build.py).

  python native/build.py [picomite] [cmm2]      (both when none is named)

Each family's images are in out/<family>/ (a module names them as out/@CTFAMILY@/svctest.app):

  out/svctest.app    native/svctest.c, linked where the loader usually puts a program
  out/svcreloc.app   the same, linked where the loader cannot put it (0x30000000 for a PicoMite, 0x60000000 for a
                     CMM2): it must be moved, which is the test of the relocations
  out/bad_api.app    the same, marked as needing a services version one above the firmware's
  out/bad_crc.app    svctest.app with one byte of its image changed
  out/bad_magic.app  svctest.app with the first byte of its header changed
  out/bad_short.app  svctest.app without its last 64 bytes
  out/bad_long.app   svctest.app with 32 bytes added, as XMODEM's padding would

Each spoiled image must be refused by RUN with its documented message (native/loader.bas).
"""
import os, re, subprocess, sys, tomllib

HERE = os.path.dirname(os.path.abspath(__file__))
CFG = tomllib.load(open(os.path.join(os.path.dirname(HERE), "suite.toml"), "rb"))
OUT = os.path.join(HERE, "out")


def sdk(root, *args):
    r = subprocess.run([sys.executable, os.path.join(root, "tools", "sdk", "build.py"), *args], capture_output=True, text=True)
    if r.returncode:
        sys.exit("the SDK's build failed:\n" + (r.stdout + r.stderr)[-1500:])


CSUB_TYPES = {                                          # the argument list armcfgen leaves for the writer to add
    "cs_sqr": "INTEGER", "cs_fmath": "FLOAT, FLOAT, FLOAT", "cs_lmath": "INTEGER, INTEGER, INTEGER, INTEGER",
    "cs_upper": "STRING", "cs_conv": "INTEGER, FLOAT", "cs_array": "INTEGER, INTEGER, INTEGER",
    "cs_rodata": "STRING", "cs_trig": "FLOAT, FLOAT, FLOAT, FLOAT",
}


def csubs(root):
    """native/csub.bas from csub.bas.in: each native/csub/*.c made a CSUB block by the tree's armcfgen.py."""
    blocks = []
    for name, types in CSUB_TYPES.items():
        r = subprocess.run([sys.executable, os.path.join(root, "user-tools", "armcfgen.py"), os.path.join(HERE, "csub", name + ".c"),
                            "--compile", "-n", name, "-e", name, "-I", root], capture_output=True, text=True)
        m = re.search(r"^CSUB\b.*?^END CSUB", r.stdout, re.S | re.M | re.I)
        if r.returncode or not m:
            sys.exit("armcfgen failed for %s:\n%s" % (name, (r.stdout + r.stderr)[-800:]))
        lines = m.group(0).replace("\r", "").split("\n")
        lines[0] = "CSub %s %s" % (name, types)
        blocks.append("\n".join(lines))
    t = open(os.path.join(HERE, "csub.bas.in"), encoding="utf-8").read()
    open(os.path.join(HERE, "csub.bas"), "w", encoding="utf-8", newline="\n").write(t.replace("'@CSUBS@", "\n\n".join(blocks)))
    print("csub.bas          %d CSUB blocks" % len(blocks))


FAMILY = {                                              # where the services' version is, and a base nothing can load at
    "picomite": (os.path.join("loader", "pmimg.h"), "PMIMG_API_VERSION", "0x30000000"),
    "cmm2": (os.path.join("Inc", "cmm2img.h"), "CMM2IMG_API_VERSION", "0x60000000"),
}


def build(family):
    root = CFG["roots"][family]
    hdr, name, far = FAMILY[family]
    out = os.path.join(OUT, family)
    os.makedirs(out, exist_ok=True)
    src = os.path.join(HERE, "svctest.c")
    api = int(re.search(r"#define\s+%s\s+(\d+)" % name, open(os.path.join(root, hdr), encoding="latin-1").read()).group(1))
    app = os.path.join(out, "svctest.app")
    sdk(root, app, src)
    # linked outside the memory programs load into altogether: a PicoMite loads an image linked anywhere inside the
    # area the loader borrows at its link address and does not move it (misc/Loader.c)
    sdk(root, os.path.join(out, "svcreloc.app"), src, "--base", far, "--cflag=-DLINK_BASE=%su" % far)
    sdk(root, os.path.join(out, "bad_api.app"), src, "--api", str(api + 1))
    d = open(app, "rb").read()
    spoiled = {
        "bad_crc.app": d[:64 + 200] + bytes([d[64 + 200] ^ 0xFF]) + d[64 + 201:],
        "bad_magic.app": b"X" + d[1:],
        "bad_short.app": d[:-64],
        "bad_long.app": d + b"\x1a" * 32,
    }
    for name, data in spoiled.items():
        open(os.path.join(out, name), "wb").write(data)
    # the PicoMite SDK's own USER module example, which checks the services from inside a statement: the one source
    # for both families, built with each one's SDK
    sdk(root, os.path.join(out, "modtest.mod"), os.path.join(CFG["roots"]["picomite"], "tools", "sdk", "examples", "user", "modtest.c"), "--user")
    for f in sorted(os.listdir(out)):
        if f.endswith((".app", ".mod")):
            print("%-9s %-16s %6d bytes" % (family, f, os.path.getsize(os.path.join(out, f))))


def main():
    for family in [a for a in sys.argv[1:] if a in FAMILY] or list(FAMILY):
        build(family)
    csubs(CFG["roots"]["picomite"])


if __name__ == "__main__":
    main()
