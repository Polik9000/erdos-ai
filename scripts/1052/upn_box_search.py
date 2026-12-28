#!/usr/bin/env python3
"""Find all unitary perfect numbers n whose prime-power components are all <= B.

Write n = 2^a * prod p^e. sigma*(n) = prod (q+1) over components q, so n is
unitary perfect iff, for every prime r,
    v_r( prod_q (q+1) ) = v_r(2n).                                    (*)
n is even (no odd UPN, Subbarao-Warren 1966), so a >= 1.

Lemma (reachability). Every odd prime p | n is reachable from the seed 2^a+1
via the relation "r divides q+1 for a component q already reached".
Proof: let C be the set of odd components whose primes are NOT reachable.
No reachable component q (and not 2^a) has q+1 divisible by a prime of C, so
for r in C, (*) gives v_r(prod_{q in C}(q+1)) = v_r(n). Hence
prod_{q in C} q divides prod_{q in C} (q+1), and the quotient is an integer
in (1, 2) if C is nonempty, because
    prod_{q in C}(1+1/q) <= prod_{odd q}(1+1/q) = 2/(1+2^-a) < 2.
Contradiction, so C is empty.

So a depth-first search that starts at the seed and fixes the exponent of one
"pending" prime at a time (a prime that divides some q+1 already chosen) is
complete. Pruning used (all of it exact):
  * the 2-adic part of (*): sum over odd q of v_2(q+1) = a+1, and every odd
    component contributes >= 1, so (used v_2) + (#pending) <= a+1;
  * the exponent of a fixed prime r must equal its total demand
    sum_q v_r(q+1); the demand only grows, so demand > exponent => prune;
  * a pending prime r with demand d needs r^d <= B.
"""
import argparse
import json
import math
import random
import sys
import time
from functools import lru_cache

SMALL_PRIMES = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41]


def is_prime(n):
    if n < 2:
        return False
    for p in SMALL_PRIMES:
        if n % p == 0:
            return n == p
    d, s = n - 1, 0
    while d % 2 == 0:
        d //= 2
        s += 1
    for a in SMALL_PRIMES:  # deterministic for n < 3.3e24
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = x * x % n
            if x == n - 1:
                break
        else:
            return False
    return True


def pollard_brent(n):
    if n % 2 == 0:
        return 2
    while True:
        y, c, m = random.randrange(1, n), random.randrange(1, n), 128
        g, r, q = 1, 1, 1
        while g == 1:
            x = y
            for _ in range(r):
                y = (y * y + c) % n
            k = 0
            while k < r and g == 1:
                ys = y
                for _ in range(min(m, r - k)):
                    y = (y * y + c) % n
                    q = q * abs(x - y) % n
                g = math.gcd(q, n)
                k += m
            r *= 2
        if g == n:
            g = 1
            while g == 1:
                ys = (ys * ys + c) % n
                g = math.gcd(abs(x - ys), n)
        if g != n:
            return g


@lru_cache(maxsize=None)
def factor(n):
    """Return a tuple of (prime, exponent), sorted."""
    out = {}
    for p in SMALL_PRIMES:
        while n % p == 0:
            out[p] = out.get(p, 0) + 1
            n //= p
    stack = [n] if n > 1 else []
    while stack:
        m = stack.pop()
        if is_prime(m):
            out[m] = out.get(m, 0) + 1
        else:
            d = pollard_brent(m)
            stack += [d, m // d]
    return tuple(sorted(out.items()))


def search(B, a, stats):
    sols = []
    seed = factor(2 ** a + 1)
    demand = {}
    for p, k in seed:
        demand[p] = demand.get(p, 0) + k
    fixed = {}
    budget = a + 1

    def dfs(v2used):
        stats["nodes"] += 1
        pending = [r for r in demand if r not in fixed]
        if v2used + len(pending) > budget:
            return
        if not pending:
            if v2used == budget and all(demand[r] == e for r, e in fixed.items()):
                sols.append(dict(fixed))
            return
        r = max(pending)
        e = max(demand[r], 1)
        q = r ** e
        while q <= B:
            f = factor(q + 1)
            ok = True
            v2 = 0
            added = []
            for s, k in f:
                if s == 2:
                    v2 = k
                    continue
                demand[s] = demand.get(s, 0) + k
                added.append((s, k))
            fixed[r] = e
            for s, k in added:
                if s in fixed:
                    if demand[s] > fixed[s]:
                        ok = False
                elif s ** demand[s] > B:
                    ok = False
            if demand[r] > e:  # cannot happen (r does not divide r^e+1)
                ok = False
            if ok:
                dfs(v2used + v2)
            del fixed[r]
            for s, k in added:
                demand[s] -= k
                if demand[s] == 0:
                    del demand[s]
            e += 1
            q *= r

    dfs(0)
    out = []
    for fx in sols:
        n = 2 ** a
        for p, e in fx.items():
            n *= p ** e
        out.append({"n": n, "a": a, "odd": sorted(fx.items())})
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--B", type=int, required=True, help="bound on every prime-power component")
    ap.add_argument("--json", help="write results here")
    args = ap.parse_args()
    B = args.B
    t0 = time.time()
    stats = {"nodes": 0}
    found = []
    per_a = {}
    a = 1
    while 2 ** a <= B:
        n0 = stats["nodes"]
        found += search(B, a, stats)
        per_a[a] = stats["nodes"] - n0
        a += 1
    found.sort(key=lambda x: x["n"])
    dt = time.time() - t0
    print(f"B={B}  a=1..{a-1}  nodes={stats['nodes']}  time={dt:.1f}s")
    for x in found:
        print(x["n"], "a=", x["a"], "odd components:", [p ** e for p, e in x["odd"]])
    if args.json:
        with open(args.json, "w") as fh:
            json.dump({"B": B, "nodes": stats["nodes"], "nodes_per_a": per_a,
                       "seconds": round(dt, 1),
                       "solutions": [str(x["n"]) for x in found]}, fh, indent=1)


if __name__ == "__main__":
    sys.setrecursionlimit(10000)
    main()
