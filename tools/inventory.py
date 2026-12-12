"""inventory.py: every keyword and sub-keyword a firmware's source reads, for the coverage ledger.

  python tools/inventory.py picomite|cmm2

A port of the CMM2's tools/manual/inventory.py (which reads only the CMM2) that reads either tree:
- the command table and the token table: each keyword, its flags and its handler;
- for each handler, its sub-keywords: the literals it passes to checkstring(), in its own body and in the functions
  it calls (two calls deep). A helper shared by two handlers gives its literals to both, so the list is a superset.

No conditional compilation is evaluated here: this is every sub-keyword any build could have. Which table-level
keywords a build has is the surface's business (gen_surface.py).

Writes inventory/<family>.json.
"""
import json, os, re, sys, tomllib

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CFG = tomllib.load(open(os.path.join(HERE, "suite.toml"), "rb"))
FAMILY = {
    "picomite": {"table": "AllCommands.h", "dirs": ["", "core", "misc", "graphics", "io", "net", "input", "bluetooth", "video"],
                 "version": "Version.h"},
    "cmm2": {"table": "Inc/allcommands.h", "dirs": ["Src", "Src/net"], "version": "Inc/Version.h"},
}
STOP = {"getargs", "getint", "getinteger", "getnumber", "getstring", "getCstring", "getFstring", "evaluate", "error",
        "checkstring", "skipspace", "GetTempMemory", "GetMemory", "FreeMemory", "findvar", "makeargs", "getvalue",
        "MMPrintString", "PRet", "PInt", "PFlt", "strcpy", "strcat", "strlen", "memcpy", "memset", "sprintf",
        "getalpha", "checkend", "CheckAbort", "routinechecks", "IntToStr", "FloatToStr", "ExecuteProgram",
        "StandardError", "SoftReset", "SaveOptions", "cmd_option", "fun_info"}
STR = r'"((?:[^"\\]|\\.)*)"'
CHECK = re.compile(r'checkstring\s*\(\s*[^,]+,\s*(?:\(\s*(?:const\s+)?(?:unsigned\s+)?char\s*\*\s*\)\s*)?' + STR)
CALL = re.compile(r"\b([A-Za-z_]\w*)\s*\(")
ROW = re.compile(r'\{\s*(?:\(\s*unsigned\s+char\s*\*\s*\)\s*)?' + STR + r"\s*,\s*([^,]+),\s*(\d+)\s*,\s*(\w+)")


def read(path):
    return open(path, encoding="latin-1").read()


def uncomment(text):
    """The text with its comments blanked; strings and line numbers kept."""
    out, i, n = [], 0, len(text)
    while i < n:
        c = text[i]
        if c == '"' or c == "'":
            j = i + 1
            while j < n and text[j] != c and text[j] != "\n":
                j += 2 if text[j] == "\\" else 1
            out.append(text[i:j + 1])
            i = j + 1
        elif text.startswith("/*", i):
            j = text.find("*/", i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", text[i:j]))
            i = j
        elif text.startswith("//", i):
            j = text.find("\n", i)
            i = n if j < 0 else j
        else:
            out.append(c)
            i += 1
    return "".join(out)


def tables(root, fam):
    rows, which = [], None
    for n, line in enumerate(uncomment(read(os.path.join(root, fam["table"]))).split("\n"), 1):
        s = line.strip()
        if re.match(r"#\s*ifdef\s+INCLUDE_COMMAND_TABLE", s):
            which = "command"
        elif re.match(r"#\s*ifdef\s+INCLUDE_TOKEN_TABLE", s):
            which = "token"
        elif which:
            m = ROW.search(s)
            if m and m.group(1):
                rows.append({"table": which, "name": re.sub(r"\\(.)", r"\1", m.group(1)),
                             "flags": [f.strip() for f in m.group(2).split("|")], "handler": m.group(4), "line": n})
    seen, out = set(), []
    for r in rows:                                      # a keyword compiled under two conditions is one keyword here
        k = (r["table"], r["name"].upper())
        if k not in seen:
            seen.add(k)
            out.append(r)
    return out


def functions(root, fam):
    """Every top-level C function: name -> (file, first line, body lines)."""
    defs = {}
    head = re.compile(r"^[A-Za-z_][\w \t\*]*?\b(\w+)\s*\(([^;{}]*)\)\s*(\{.*)?$")
    for d in fam["dirs"]:
        p = os.path.join(root, d)
        if not os.path.isdir(p):
            continue
        for fn in sorted(os.listdir(p)):
            if not fn.endswith(".c"):
                continue
            rel = (d + "/" if d else "") + fn
            lines = uncomment(read(os.path.join(p, fn))).split("\n")
            i = 0
            while i < len(lines):
                m = head.match(lines[i])
                if m and m.group(1) not in ("if", "while", "for", "switch", "return") and not lines[i].startswith((" ", "\t")):
                    j = i if (m.group(3) or "").startswith("{") else i + 1
                    if j < len(lines) and "{" in lines[j]:
                        # to the closing brace in column 0: counting braces goes wrong where an #if and its #else
                        # each open a block that one brace closes
                        k, body = j, []
                        while k < len(lines):
                            body.append(lines[k])
                            if lines[k].startswith("}") or (k == j and lines[k].rstrip().endswith("}") and lines[k].count("{") == lines[k].count("}")):
                                break
                            k += 1
                        defs.setdefault(m.group(1), (rel, i + 1, body))
                        i = k
                i += 1
    return defs


def subkeywords(handler, defs, depth=2):
    found, seen = [], set()

    def walk(fname, level):
        if fname in seen or fname not in defs:
            return
        seen.add(fname)
        rel, start, body = defs[fname]
        for off, line in enumerate(body):
            for kw in CHECK.findall(line):
                found.append({"kw": kw, "func": fname, "file": rel, "line": start + off})
        if level < depth:
            for line in body:
                for callee in CALL.findall(re.sub(r'"(?:[^"\\]|\\.)*"', "", line)):
                    if callee not in STOP and callee != fname:
                        walk(callee, level + 1)

    walk(handler, 0)
    out, keys = [], set()
    for f in found:
        k = f["kw"].strip().upper()
        if k and k not in keys:
            keys.add(k)
            out.append(f)
    return out


def main():
    name = sys.argv[1] if len(sys.argv) > 1 else "picomite"
    fam, root = FAMILY[name], CFG["roots"][name]
    rows, defs = tables(root, fam), functions(root, fam)
    for r in rows:
        r["subkeywords"] = subkeywords(r["handler"], defs) if r["handler"] not in ("cmd_null", "op_invalid") else []
        d = defs.get(r["handler"])
        r["where"] = "%s:%d" % (d[0], d[1]) if d else None
    ver = re.search(r'#define\s+VERSION\s+"([^"]+)"', read(os.path.join(root, fam["version"]))).group(1)
    os.makedirs(os.path.join(HERE, "inventory"), exist_ok=True)
    out = os.path.join(HERE, "inventory", name + ".json")
    json.dump({"family": name, "version": ver, "keywords": rows}, open(out, "w", encoding="utf-8", newline="\n"), indent=1)
    nsub = sum(len(r["subkeywords"]) for r in rows)
    missing = [r["name"] for r in rows if not r["where"] and r["handler"] not in ("cmd_null", "op_invalid")]
    print("%s %s: %d command entries, %d token entries, %d sub-keywords" % (
        name, ver, sum(r["table"] == "command" for r in rows), sum(r["table"] == "token" for r in rows), nsub))
    if missing:
        print("handlers not found (%d): %s" % (len(missing), ", ".join(missing[:30])))
    print("written " + out)


if __name__ == "__main__":
    main()
