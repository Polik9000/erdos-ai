"""Compare the declarations of a Comparator Challenge.lean with their
originals in google-deepmind/formal-conjectures.

Usage: python3 compare_statement.py CHALLENGE FC_ROOT

Each declaration is taken from its keyword line up to the next blank line
(Lean declarations in these files are separated by blank lines); doc
comments are not part of the compared text. Whitespace runs are
normalised to one space before comparing.
"""
import re
import sys

DECLS = [
    ("notation ℝ²", r'scoped\[EuclideanGeometry\] notation "ℝ²"', "FormalConjecturesForMathlib/Geometry/2d.lean"),
    ("NonCollinearFor", r"def NonCollinearFor ", "FormalConjecturesForMathlib/Geometry/2d.lean"),
    ("linesWithPointsFor", r"noncomputable def linesWithPointsFor ", "FormalConjecturesForMathlib/Geometry/2d.lean"),
    ("numLinesWithPointsMax", r"noncomputable def numLinesWithPointsMax ", "FormalConjectures/ErdosProblems/588.lean"),
    ("erdos_588", r"theorem erdos_588 :", "FormalConjectures/ErdosProblems/588.lean"),
]


def grab(text, pattern):
    hits = [m.start() for m in re.finditer(pattern, text)]
    if len(hits) != 1:
        return None, len(hits)
    rest = text[hits[0]:]
    block = rest.split("\n\n", 1)[0]
    return " ".join(block.split()), 1


def main():
    challenge = open(sys.argv[1], encoding="utf-8").read()
    root = sys.argv[2].rstrip("/")
    ok = True
    for name, pat, fc_file in DECLS:
        fc = open(f"{root}/{fc_file}", encoding="utf-8").read()
        a, na = grab(challenge, pat)
        b, nb = grab(fc, pat)
        same = a is not None and b is not None and a == b
        ok &= same
        print(f"{'SAME' if same else 'DIFF'}  {name}  (challenge hits={na}, fc hits={nb})")
        if not same:
            print("  challenge:", a)
            print("  fc       :", b)
    # The variable context the defs are elaborated in.
    for label, text in (("challenge", challenge),):
        for line in text.splitlines():
            if line.startswith("variable "):
                print(f"  {label} {line}")
    print("ALL SAME" if ok else "MISMATCH")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
