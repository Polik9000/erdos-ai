"""Index the Palomar registry by Erdős problem number.

Usage:
  python3 palomar_erdos_index.py ENTRIES_DIR OUT_TSV
  python3 palomar_erdos_index.py ENTRIES_DIR --show N [N ...]

ENTRIES_DIR holds the entry JSON files (the latest version of each entry)
downloaded from https://data.palomar-registry.org/entries/<ID>-v<k>.json;
the list of entries comes from browse/2026.json and browse/<day>/<page>.json.

An entry is linked to problem N when one of these occurs anywhere in it:
  - erdosproblems.com/N (with or without www, forum paths included),
  - ErdosProblems/N.lean (a Formal Conjectures path),
  - a Lean name ErdosN. or erdos_N (theorem names, namespaces),
  - "Erdős Problem N", "Erdos problem #N", "Erdős #N", "problem N of erdosproblems".
Each link records how it was found ("url", "fc", "lean", "text") and in
which JSON field, so that a human can tell a formalization of N from a
passing mention. The match is deliberately broad; read the entry before
calling it a solution.
"""
import json
import os
import re
import sys

PATTERNS = [
    ("url", re.compile(r"erdosproblems\.com/(?:forum/thread/|latex/|tags/[^/\s]+/)?(\d{1,4})(?![\d])")),
    ("fc", re.compile(r"ErdosProblems/(\d{1,4})\.lean")),
    ("lean", re.compile(r"\bErdos(\d{1,4})(?=[.\s_A-Z]|$)")),
    ("lean", re.compile(r"\berdos_(\d{1,4})(?![\d])")),
    ("text", re.compile(r"Erd(?:ő|o|ö)s(?:'s)?\s+(?:[Pp]roblems?\s*(?:no\.?\s*)?#?|#)(\d{1,4})(?![\d])")),
    ("text", re.compile(r"[Pp]roblem\s*#?(\d{1,4})\s+(?:of|on|at)\s+(?:the\s+)?(?:www\.)?erdosproblems")),
]


def strings(x, path=""):
    if isinstance(x, dict):
        for k, v in x.items():
            yield from strings(v, f"{path}.{k}")
    elif isinstance(x, list):
        for v in x:
            yield from strings(v, f"{path}[]")
    elif isinstance(x, str):
        yield path, x


def links(entry):
    found = {}
    for path, s in strings(entry):
        if path.startswith(".preservation") or path.startswith(".challenge_render"):
            continue
        for kind, pat in PATTERNS:
            for m in pat.finditer(s):
                n = int(m.group(1))
                if 1 <= n <= 1300:
                    found.setdefault(n, set()).add(f"{kind}:{path}")
    return found


def load(d):
    for f in sorted(os.listdir(d)):
        if f.endswith(".json"):
            with open(os.path.join(d, f), encoding="utf-8") as fh:
                yield json.load(fh)


def main():
    d = sys.argv[1]
    if sys.argv[2] == "--show":
        want = {int(a) for a in sys.argv[3:]}
        for e in load(d):
            for n, how in sorted(links(e).items()):
                if n in want:
                    print(f"#{n}\t{e['id']}\t{e.get('title', '')}\n\t{sorted(how)}\n\ttheorems={e.get('formalization', {}).get('theorem_names')}")
        return
    rows = []
    for e in load(d):
        for n, how in links(e).items():
            kinds = sorted({h.split(":")[0] for h in how})
            fields = sorted({h.split(":", 1)[1] for h in how})
            rows.append((n, e["id"], ",".join(kinds), ";".join(fields), e.get("title", "").replace("\t", " ")))
    rows.sort()
    with open(sys.argv[2], "w", encoding="utf-8") as o:
        o.write("problem\tentry\tkinds\tfields\ttitle\n")
        for r in rows:
            o.write("\t".join(map(str, r)) + "\n")
    print(f"{len(rows)} links, {len({r[0] for r in rows})} problems, {len({r[1] for r in rows})} entries")


if __name__ == "__main__":
    main()
