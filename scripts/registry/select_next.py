"""Candidates for NEXT.md: open, formalized, unworked problems.

Filters (all must hold):
  - data/problems.yaml: status.state == 'open', formalized.state == 'yes',
    formal_status.state == 'unformalized' (no Lean proof), no forum posts / proof claims,
    no prize;
  - no link to the problem number in the Palomar index (TSV from palomar_erdos_index.py);
  - Formal Conjectures file ErdosProblems/<n>.lean exists and has '@[category research open'
    and no '@[category research solved' with a formal proof;
  - not in EXCLUDE (problems already done here).

Usage: python3 select_next.py PROBLEMS_YAML PALOMAR_TSV FC_ERDOS_DIR
Prints one TSV row per candidate: number, tags, oeis.
"""
import csv, os, re, sys
import yaml

EXCLUDE = {588, 1052, 634, 99, 101, 159}

def main(ypath, tsv, fcdir):
    probs = yaml.safe_load(open(ypath, encoding="utf-8"))
    linked = {int(r["problem"]) for r in csv.DictReader(open(tsv, encoding="utf-8"), delimiter="\t")}
    out = []
    for p in probs:
        n = int(p["number"])
        if n in EXCLUDE or n in linked:
            continue
        if (p.get("status") or {}).get("state") != "open":
            continue
        if (p.get("formalized") or {}).get("state") != "yes":
            continue
        if (p.get("formal_status") or {}).get("state") != "unformalized":
            continue
        f = p.get("forum") or {}
        if f.get("posts") or f.get("proof_claims"):
            continue
        if p.get("prize") not in (None, "no"):
            continue
        fc = os.path.join(fcdir, f"{n}.lean")
        if not os.path.exists(fc):
            continue
        src = open(fc, encoding="utf-8").read()
        if "@[category research open" not in src:
            continue
        if re.search(r"formal_proof using", src):
            continue
        out.append((n, ",".join(p.get("tags") or []), ",".join(p.get("oeis") or [])))
    for row in sorted(out):
        print(*row, sep="\t")
    print(f"# {len(out)} candidates", file=sys.stderr)

if __name__ == "__main__":
    main(*sys.argv[1:4])
