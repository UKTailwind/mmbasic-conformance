"""gen_surface.py: the commands and functions of every build, from the source, with no board (the plan's tier 0).

  python tools/gen_surface.py [--only PICO,PC3] [--work DIR] [--cmm2]

For each of the PicoMite's builds (CMakeLists.txt's VALID_COMPILE_VARIANTS) it asks CMake to configure the build in
a scratch folder, takes the exact compile command of core/MMBasic.c from compile_commands.json, and runs it as a
preprocessor. What comes out is the command table and the token table as that build compiles them, in table order
(the order is the token values: a change of order is a change of the tokenised image format). The names LIST
FUNCTIONS adds (the MM. names, the folded families) are read the same way from Functions.c and Commands.c.

The CMM2 has one build and no conditional entry in Inc/allcommands.h, so its tables are read directly.

Writes surface/<version>/<BUILD>.json and .txt, MATRIX.md (the keywords that are not in every build, by build) and
surface/latest.txt. The runner compares a station's LIST COMMANDS / LIST FUNCTIONS with its build's file.

The trees and tools are named in suite.toml.
"""
import json, os, re, subprocess, sys, tempfile, tomllib

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CFG = tomllib.load(open(os.path.join(HERE, "suite.toml"), "rb"))
STUBS = {"SCHANGE$(", "TOPBOTTOM(", "EOFLOCLOF("}        # tokens LIST FUNCTIONS replaces with the names users type
ENTRY = re.compile(r'\{\s*\(\s*unsigned\s+char\s*\*\s*\)\s*"((?:[^"\\]|\\.)*)"')


def arg(name, default=None):
    a = sys.argv
    return a[a.index(name) + 1] if name in a else default


def variants(src):
    t = open(os.path.join(src, "CMakeLists.txt"), encoding="utf-8", errors="replace").read()
    return re.search(r"set\(VALID_COMPILE_VARIANTS(.*?)\)", t, re.S).group(1).split()


def version(src):
    t = open(os.path.join(src, "Version.h"), encoding="utf-8", errors="replace").read()
    return re.search(r'#define\s+VERSION\s+"([^"]+)"', t).group(1)


def preprocess(entry):
    """The file's own compile command, run as a preprocessor."""
    cmd = entry.get("command") or subprocess.list2cmdline(entry["arguments"])
    cmd = re.sub(r"\s-o\s+\S+", " ", cmd)
    cmd = re.sub(r"\s-M[DTFQ]+(\s+\S+)?", lambda m: " " if m.group(0).strip() in ("-MD", "-MMD") else " ", cmd)
    cmd = re.sub(r"\s-c\s", " -E -P ", cmd, count=1)
    r = subprocess.run(cmd, shell=False, cwd=entry["directory"], capture_output=True, text=True, errors="replace")
    if r.returncode:
        raise RuntimeError("preprocessing %s failed:\n%s" % (entry["file"], r.stderr[-600:]))
    return r.stdout


def table(text, name):
    m = re.search(r"\b%s\s*\[\s*\]\s*=\s*\{" % name, text)
    if not m:
        raise RuntimeError("no %s[] in the preprocessed source" % name)
    depth, i = 1, m.end()
    while depth:                                       # to the table's closing brace
        c = text[i]
        if c == '"':
            i = re.compile(r'"(?:[^"\\]|\\.)*"').match(text, i).end()
            continue
        depth += (c == "{") - (c == "}")
        i += 1
    return text[m.end():i - 1]


def unescape(s):
    return re.sub(r"\\(.)", r"\1", s)                # the C string's \\ and \" as the characters they are


def strings(body):
    return [unescape(s) for s in re.findall(r'"((?:[^"\\]|\\.)*)"', body)]


def listing(commands, tokens, overlaid, dummies):
    """The names LIST COMMANDS and LIST FUNCTIONS show (core/Commands.c), for comparing with a station."""
    lc = sorted({("." + n[1:]) if n.startswith("_") and n[1:2] != "(" else n for n in commands if n}, key=str.upper)
    lf = {n for n in tokens if n and n.upper() not in STUBS and n != "~("}
    lf |= set(overlaid) | {"=<", "=>", "MM.Info$("} | set(dummies)
    return lc, sorted(lf, key=str.upper)


def picomite(src, work, only):
    ninja = CFG["tools"].get("ninja")
    out = {}
    for v in variants(src):
        if only and v not in only:
            continue
        b = os.path.join(work, v)
        cmd = ["cmake", "-G", "Ninja", "-DCOMPILE=" + v, "-DCMAKE_BUILD_TYPE=Release", "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON",
               "-S", src, "-B", b]
        if ninja:
            cmd.insert(3, "-DCMAKE_MAKE_PROGRAM=" + ninja)
        r = subprocess.run(cmd, capture_output=True, text=True, errors="replace")
        if r.returncode:
            raise RuntimeError("cmake failed for %s:\n%s" % (v, (r.stdout + r.stderr)[-800:]))
        cc = json.load(open(os.path.join(b, "compile_commands.json")))
        find = lambda tail: next(e for e in cc if e["file"].replace("\\", "/").endswith(tail))
        mm = preprocess(find("core/MMBasic.c"))
        commands = [unescape(m) for m in ENTRY.findall(table(mm, "commandtbl"))]
        tokens = [unescape(m) for m in ENTRY.findall(table(mm, "tokentbl"))]
        overlaid = strings(table(preprocess(find("core/Functions.c")), "overlaid_functions"))
        overlaid = [n for n in overlaid if n != "MM.END"]          # the array's end marker, which is not a name
        dummies = strings(table(preprocess(find("core/Commands.c")), "dummy_funcs"))
        defs = sorted(set(d for d in re.findall(r"-D(\w+)", find("core/MMBasic.c").get("command", ""))
                          if not re.match(r"(PICO_|LIB_|CFG_|CYW43|MBEDTLS|LWIP|PARAM_|NDEBUG|_)", d)))
        lc, lf = listing(commands, tokens, overlaid, dummies)
        out[v] = {"build": v, "family": "picomite", "defines": defs, "commands": commands, "tokens": tokens,
                  "list_commands": lc, "list_functions": lf}
        print("%-14s %3d commands  %3d tokens  (%d and %d as listed)  %s" % (v, len(commands) - 1, len(tokens) - 1, len(lc), len(lf), " ".join(defs)))
    return out


def cmm2(src):
    """The CMM2's tables, read directly (no conditional entries), and the names its LIST COMMANDS and LIST FUNCTIONS
    show (Src/Commands.c): the tokeniser's other spellings added, the folded families' own tokens left out."""
    def c_strings(path, name):
        t = open(os.path.join(src, path), encoding="latin-1").read()
        m = re.search(r"\b%s\s*\[\s*\]\s*=\s*\{(.*?)\}\s*;" % name, t, re.S)
        return [unescape(x) for x in re.findall(r'"((?:[^"\\]|\\.)*)"', m.group(1))] if m else []
    t = open(os.path.join(src, "Inc", "allcommands.h"), encoding="latin-1").read()
    cmd = t[t.index("#ifdef INCLUDE_COMMAND_TABLE"):t.index("#ifdef INCLUDE_TOKEN_TABLE")]
    tok = t[t.index("#ifdef INCLUDE_TOKEN_TABLE"):]
    if re.search(r"^\s*#\s*if", cmd.split("\n", 1)[1], re.M) or re.search(r"^\s*#\s*if", tok.split("\n", 1)[1], re.M):
        print("warning: the CMM2's tables now have conditional entries: they need the preprocessor too")
    one = re.compile(r'^\s*\{\s*(?:\(unsigned char \*\))?\s*"((?:[^"\\]|\\.)*)"', re.M)
    commands, tokens = [unescape(x) for x in one.findall(cmd)], [unescape(x) for x in one.findall(tok)]
    extra = c_strings("Src/Commands.c", "extra")
    overlaid = [n for n in c_strings("Src/Functions.c", "overlaid_functions") if n != "MM.END"]
    folds = c_strings("Src/MMBasic.c", "FoldList")
    hidden = {"SCHANGE$(", "TOPBOTTOM(", "BITBYTEFLAG(", "EOFLOCLOF("}
    lc = sorted({c for c in commands if c and c.upper() != "BITBYTEFLAG("} | set(extra), key=str.upper)
    lf = sorted(({c for c in tokens if c and c.upper() not in hidden and c != "~("} | set(overlaid) | set(folds)), key=str.upper)
    print("%-14s %3d commands  %3d tokens  (%d and %d as listed)" % ("CMM2", len([c for c in commands if c]), len([c for c in tokens if c]), len(lc), len(lf)))
    return {"CMM2": {"build": "CMM2", "family": "cmm2", "defines": [], "commands": commands, "tokens": tokens,
                     "list_commands": lc, "list_functions": lf}}


def matrix(builds, path):
    """The keywords that are not in every build."""
    names = list(builds)
    with open(path, "w", encoding="utf-8") as f:
        f.write("# Keywords that are not in every build\n\nFrom the source, by gen_surface.py. A dot means the build "
                "does not have the keyword.\n")
        for what, title in (("list_commands", "Commands"), ("list_functions", "Functions and operators")):
            every = set.union(*(set(n.upper() for n in builds[b][what]) for b in names))
            shown = {n.upper(): n for b in names for n in builds[b][what]}
            vary = sorted(k for k in every if any(k not in set(n.upper() for n in builds[b][what]) for b in names))
            f.write("\n## %s\n\n%d names in all; %d are in every build; %d vary.\n\n" % (title, len(every), len(every) - len(vary), len(vary)))
            f.write("| keyword | " + " | ".join(names) + " |\n|---|" + "---|" * len(names) + "\n")
            for k in vary:
                f.write("| %s | %s |\n" % (shown[k].replace("|", "\\|"), " | ".join("x" if k in set(n.upper() for n in builds[b][what]) else "." for b in names)))


def main():
    only = set(arg("--only").split(",")) if arg("--only") else None
    work = arg("--work", os.path.join(tempfile.gettempdir(), "mmct_surface"))
    os.makedirs(work, exist_ok=True)
    pm = CFG["roots"]["picomite"]
    ver = version(pm)
    builds = {} if "--cmm2" in sys.argv else picomite(pm, work, only)      # --cmm2: the CMM2's file alone
    outdir = os.path.join(HERE, "surface", ver)
    os.makedirs(outdir, exist_ok=True)
    if not only and builds:
        matrix(builds, os.path.join(outdir, "MATRIX.md"))
    if CFG["roots"].get("cmm2") and not only:
        builds.update(cmm2(CFG["roots"]["cmm2"]))
    for name, b in builds.items():
        json.dump(b, open(os.path.join(outdir, name + ".json"), "w"), indent=1)
        with open(os.path.join(outdir, name + ".txt"), "w", encoding="utf-8") as f:    # one name a line: for git diff
            f.write("[commands, in table order]\n" + "\n".join(b["commands"]) + "\n[tokens, in table order]\n" + "\n".join(b["tokens"]) + "\n")
    open(os.path.join(HERE, "surface", "latest.txt"), "w").write(ver + "\n")
    print("written to " + outdir)


if __name__ == "__main__":
    main()
