"""Independent check of polarity_alpha.py (no CP-SAT).

For each record: rebuild ER_q from scratch, check C4-freeness (no two vertices share
two common neighbours), check that the stored set is a set of distinct points that is independent,
and for N <= 60 confirm alpha by a plain branch-and-bound maximum independent set.

Usage: python3 check_polarity.py polarity_alpha.json
"""
import json, sys

def build(q):
    pts = []
    for a in range(q):
        for b in range(q):
            for c in range(q):
                v = (a, b, c)
                if v != (0, 0, 0) and [t for t in v if t][0] == 1:
                    pts.append(v)
    idx = {p: i for i, p in enumerate(pts)}
    adj = [set() for _ in pts]
    for i, p in enumerate(pts):
        for j, r in enumerate(pts):
            if i != j and (p[0]*r[0] + p[1]*r[1] + p[2]*r[2]) % q == 0:
                adj[i].add(j)
    return pts, idx, adj

def c4_free(adj):
    n = len(adj)
    for i in range(n):
        for j in range(i + 1, n):
            if len(adj[i] & adj[j]) >= 2:
                return False
    return True

def mis(adj):
    n = len(adj); best = [0]
    def rec(cand, size):
        if size + len(cand) <= best[0]:
            return
        if not cand:
            best[0] = size; return
        v = min(cand)
        rec(cand - adj[v] - {v}, size + 1)   # take v
        rec(cand - {v}, size)                # skip v
    rec(frozenset(range(n)), 0)
    return best[0]

ok = True
for r in json.load(open(sys.argv[1])):
    pts, idx, adj = build(r["q"])
    S = [idx[tuple(p)] for p in r["independent_set"]]
    indep = len(set(S)) == len(S) == r["alpha"] and all(b not in adj[a] for a in S for b in S if a != b)
    c4 = c4_free(adj)
    line = f"q={r['q']} N={len(pts)} C4-free={c4} set independent, size {len(S)}={indep}"
    good = c4 and indep and len(pts) == r["N"]
    if len(pts) <= 60:
        m = mis(adj); line += f" brute-force alpha={m}"; good &= (m == r["alpha"])
    else:
        line += f" (optimality only from CP-SAT: status {r['status']}, bound {r['upper_bound']})"
    print(line, "OK" if good else "FAIL"); ok &= good
print("ALL OK" if ok else "SOME FAILED")
