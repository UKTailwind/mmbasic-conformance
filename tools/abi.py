"""abi.py: the loadable programs' services table, kept from changing under the programs already built.

  python tools/abi.py lock [picomite|cmm2]    write abi/<family>.lock from the header as it is now (at a release)
  python tools/abi.py check                   what `mmct.py static` runs

The table is `struct cmm2_services` (the PicoMite's loader/pmimg.h, the CMM2's Inc/cmm2img.h): a program built
against one firmware calls entry n of the next firmware's table, so an entry may never move, go, or change what it
takes and returns; the table may only grow at its end. The lock is the list of entries, in order, each with its
declaration. check fails if the header's list does not begin with the lock's, entry for entry.

It also compares the two firmwares' tables: an entry with the same name in both must have the same declaration, or a
program's source no longer builds for both.

A lock is rewritten on purpose, at a release, never to make a failure go away.
"""
import os, re, sys, tomllib

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CFG = tomllib.load(open(os.path.join(HERE, "suite.toml"), "rb"))
HEADER = {"picomite": "loader/pmimg.h", "cmm2": "Inc/cmm2img.h"}
VERSION = {"picomite": "PMIMG_API_VERSION", "cmm2": "CMM2IMG_API_VERSION"}


def entries(family):
    """The table's members in order: (name, declaration with its spaces normalised), and the API version."""
    text = open(os.path.join(CFG["roots"][family], HEADER[family]), encoding="latin-1").read()
    ver = int(re.search(r"#define\s+%s\s+(\d+)" % VERSION[family], text).group(1))
    text = re.sub(r"/\*.*?\*/", " ", text, flags=re.S)
    text = re.sub(r"//[^\n]*", " ", text)
    m = re.search(r"struct\s+cmm2_services\s*\{(.*?)\n\};", text, re.S)
    if not m:
        raise RuntimeError("no struct cmm2_services in " + HEADER[family])
    out = []
    for decl in m.group(1).split(";"):
        d = re.sub(r"\s+", " ", decl).strip()
        if not d:
            continue
        f = re.search(r"\(\s*\*\s*(\w+)\s*\)\s*\(", d)          # a function pointer: (*name)(
        name = f.group(1) if f else re.search(r"(\w+)\s*(\[[^\]]*\])?$", d).group(1)
        d = re.sub(r"\s*([(),*\[\]])\s*", r"\1", d)             # spacing is not the declaration
        out.append((name, d))
    return ver, out


def lock_path(family):
    return os.path.join(HERE, "abi", family + ".lock")


def write_lock(family):
    ver, ents = entries(family)
    os.makedirs(os.path.join(HERE, "abi"), exist_ok=True)
    with open(lock_path(family), "w", encoding="utf-8", newline="\n") as f:
        f.write("# %s: struct cmm2_services as locked, %d entries, API version %d. Rewritten only at a release.\n" % (HEADER[family], len(ents), ver))
        for i, (name, d) in enumerate(ents):
            f.write("%d\t%s\t%s\n" % (i, name, d))
    print("%s: %d entries locked at API version %d -> %s" % (family, len(ents), ver, lock_path(family)))


def read_lock(family):
    rows, ver = [], None
    for line in open(lock_path(family), encoding="utf-8"):
        if line.startswith("#"):
            ver = int(re.search(r"API version (\d+)", line).group(1))
            continue
        i, name, d = line.rstrip("\n").split("\t")
        rows.append((name, d))
    return ver, rows


def check():
    """A list of (label, ok, detail): for mmct.py static."""
    res, tables = [], {}
    for family in ("picomite", "cmm2"):
        if family not in CFG["roots"]:
            continue
        ver, ents = entries(family)
        tables[family] = dict(ents)
        if not os.path.exists(lock_path(family)):
            res.append(("%s: the services table has a lock" % family, False, "none: python tools/abi.py lock %s" % family))
            continue
        lver, lock = read_lock(family)
        bad = [("entry %d is %s, locked as %s" % (i, ents[i][0] if i < len(ents) else "<gone>", n))
               for i, (n, d) in enumerate(lock) if i >= len(ents) or ents[i][0] != n]
        changed = ["%s is now %s, locked as %s" % (n, ents[i][1], d)
                   for i, (n, d) in enumerate(lock) if i < len(ents) and ents[i][0] == n and ents[i][1] != d]
        res.append(("%s: no entry of the services table has moved or gone (%d locked, %d now)" % (family, len(lock), len(ents)),
                    not bad, "; ".join(bad[:3])))
        res.append(("%s: no entry's declaration has changed" % family, not changed, "; ".join(changed[:3])))
        grown = len(ents) - len(lock)
        res.append(("%s: the API version is raised when the table grows" % family, not (grown > 0 and ver == lver),
                    "%d entries added (%s) and the version is still %d" % (grown, ", ".join(n for n, d in ents[len(lock):]), ver)))
    if len(tables) == 2:
        both = sorted(set(tables["picomite"]) & set(tables["cmm2"]) - {"version", "size"})
        diff = ["%s: PicoMite %s, CMM2 %s" % (n, tables["picomite"][n], tables["cmm2"][n]) for n in both if tables["picomite"][n] != tables["cmm2"][n]]
        res.append(("the %d services both firmwares have are declared the same" % len(both), not diff, "; ".join(diff[:4]) + (" ... %d in all" % len(diff) if len(diff) > 4 else "")))
    return res


if __name__ == "__main__":
    a = sys.argv[1:]
    if a and a[0] == "lock":
        for fam in (a[1:] or ["picomite", "cmm2"]):
            write_lock(fam)
    else:
        bad = 0
        for label, ok, detail in check():
            print("%s %s%s" % ("ok   " if ok else "FAIL ", label, "" if ok else " | " + detail))
            bad += not ok
        sys.exit(1 if bad else 0)
