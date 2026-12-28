"""Erdős #159: independence number of the Erdős–Rényi polarity graph ER_q.

ER_q: the vertices are the points of PG(2,q) (q prime). x ~ y iff x.y = 0 (mod q), x != y.
The graph is C4-free (two distinct points lie on one common line), N = q^2+q+1.
A C4-free family with alpha = N^(1/2+o(1)) would give R(C4,K_n) >= n^(2-o(1)).
The script computes alpha(ER_q) exactly with CP-SAT and prints log alpha / log N.

Usage: python3 polarity_alpha.py OUT_JSON q1 q2 ...
"""
import itertools, json, math, sys, time
from ortools.sat.python import cp_model

def points(q):
    pts = []
    for x in itertools.product(range(q), repeat=3):
        if x == (0, 0, 0):
            continue
        # normalise: first nonzero coordinate = 1
        f = next(c for c in x if c)
        if f == 1:
            pts.append(x)
    assert len(pts) == q * q + q + 1
    return pts

def edges(q, pts):
    E = []
    for i, j in itertools.combinations(range(len(pts)), 2):
        if sum(a * b for a, b in zip(pts[i], pts[j])) % q == 0:
            E.append((i, j))
    return E

def alpha(n, E, tlimit):
    m = cp_model.CpModel()
    x = [m.NewBoolVar(f"x{i}") for i in range(n)]
    for i, j in E:
        m.AddBoolOr([x[i].Not(), x[j].Not()])
    m.Maximize(sum(x))
    s = cp_model.CpSolver()
    s.parameters.max_time_in_seconds = tlimit
    s.parameters.num_workers = 4
    st = s.Solve(m)
    sol = [i for i in range(n) if s.Value(x[i])]
    return s.StatusName(st), len(sol), int(s.BestObjectiveBound()), sol

if __name__ == "__main__":
    out, qs = sys.argv[1], [int(a) for a in sys.argv[2:]]
    res = []
    for q in qs:
        pts = points(q); E = edges(q, pts); N = len(pts)
        t = time.time(); st, a, ub, sol = alpha(N, E, 1800)
        r = dict(q=q, N=N, edges=len(E), status=st, alpha=a, upper_bound=ub,
                 exponent=math.log(a) / math.log(N), seconds=round(time.time() - t, 1),
                 independent_set=[list(pts[i]) for i in sol])
        res.append(r)
        print(q, N, len(E), st, a, ub, round(r["exponent"], 4), r["seconds"], flush=True)
        json.dump(res, open(out, "w"), indent=1)
