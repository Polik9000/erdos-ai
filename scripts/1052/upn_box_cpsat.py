#!/usr/bin/env python3
"""Independent cross-check of upn_box_search.py with a different method.

Exact 0-1 model (no reachability lemma, no search order): one Boolean x_q per
prime power q <= B, at most one power per prime, and for every prime r
    sum_q (v_r(q+1) - v_r(q)) * x_q = [r == 2].
OR-Tools CP-SAT enumerates all solutions. Needs `pip install ortools`.
"""
import argparse
import sys
import time

from ortools.sat.python import cp_model


def spf_sieve(N):
    spf = list(range(N + 1))
    i = 2
    while i * i <= N:
        if spf[i] == i:
            for j in range(i * i, N + 1, i):
                if spf[j] == j:
                    spf[j] = i
        i += 1
    return spf


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--B", type=int, required=True)
    B = ap.parse_args().B
    t0 = time.time()
    spf = spf_sieve(B + 1)
    qs = []  # (q, p, e)
    for p in range(2, B + 1):
        if spf[p] == p:
            q, e = p, 1
            while q <= B:
                qs.append((q, p, e))
                q *= p
                e += 1
    m = cp_model.CpModel()
    x = [m.new_bool_var(f"x{q}") for q, _, _ in qs]
    terms = {}
    by_base = {}
    for i, (q, p, e) in enumerate(qs):
        terms.setdefault(p, []).append((i, -e))
        by_base.setdefault(p, []).append(i)
        n = q + 1
        while n > 1:
            r = spf[n]
            k = 0
            while n % r == 0:
                n //= r
                k += 1
            terms.setdefault(r, []).append((i, k))
    for r, t in terms.items():
        m.add(sum(c * x[i] for i, c in t) == (1 if r == 2 else 0))
    for idx in by_base.values():
        if len(idx) > 1:
            m.add(sum(x[i] for i in idx) <= 1)
    t1 = time.time()

    sols = []

    class CB(cp_model.CpSolverSolutionCallback):
        def on_solution_callback(self):
            n = 1
            for i, (q, _, _) in enumerate(qs):
                if self.value(x[i]):
                    n *= q
            sols.append(n)

    s = cp_model.CpSolver()
    s.parameters.enumerate_all_solutions = True
    s.parameters.num_workers = 1
    st = s.solve(m, CB())
    print(f"B={B} vars={len(qs)} constraints={len(terms)} build={t1-t0:.1f}s "
          f"solve={time.time()-t1:.1f}s status={s.status_name(st)}")
    for n in sorted(set(sols)):
        print(n)
    if st != cp_model.OPTIMAL:
        print("NOT COMPLETE: status is not OPTIMAL", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
