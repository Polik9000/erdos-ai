#!/usr/bin/env python3
"""Erdős #99: numerical search for small-diameter unit-separated n-point sets.

Heuristic only. SLSQP from many starts minimises t subject to
1 <= |xi-xj|^2 <= t. For the best set found per n it counts unit equilateral
triangles (pairwise distances within TOL of 1). It does not prove optimality,
so a set without unit triangles here is NOT a verified counterexample.
Needs numpy and scipy.
"""
import argparse
import itertools
import json
import time

import numpy as np
from scipy.optimize import minimize

TOL = 1e-6


def lattice_start(n, rng):
    pts = []
    r = int(np.sqrt(n)) + 3
    for i in range(-r, r + 1):
        for j in range(-r, r + 1):
            pts.append((i + j / 2, j * np.sqrt(3) / 2))
    pts = np.array(pts)
    c = rng.normal(scale=0.5, size=2)
    d = np.linalg.norm(pts - c, axis=1)
    X = pts[np.argsort(d)[:n]] * 1.02
    return X + rng.normal(scale=0.08, size=X.shape)


def random_start(n, rng):
    R = 0.55 * np.sqrt(n) + 0.5
    ang = rng.uniform(0, 2 * np.pi, n)
    rad = R * np.sqrt(rng.uniform(0, 1, n))
    return np.c_[rad * np.cos(ang), rad * np.sin(ang)]


def solve(n, X0):
    I, J = np.triu_indices(n, 1)
    m = len(I)

    def unpack(z):
        return z[:-1].reshape(n, 2), z[-1]

    def sq(X):
        d = X[I] - X[J]
        return (d * d).sum(1), d

    def cons(z):
        X, t = unpack(z)
        s, _ = sq(X)
        return np.r_[s - 1.0, t - s]

    def cons_jac(z):
        X, _ = unpack(z)
        _, d = sq(X)
        Jm = np.zeros((2 * m, 2 * n + 1))
        r = np.arange(m)
        for k in range(2):
            Jm[r, 2 * I + k] = 2 * d[:, k]
            Jm[r, 2 * J + k] = -2 * d[:, k]
        Jm[m:, :-1] = -Jm[:m, :-1]
        Jm[m:, -1] = 1.0
        return Jm

    s0, _ = sq(X0)
    X0 = X0 / np.sqrt(max(s0.min(), 1e-9))
    z0 = np.r_[X0.ravel(), sq(X0)[0].max()]
    res = minimize(lambda z: z[-1], z0, jac=lambda z: np.r_[np.zeros(2 * n), 1.0],
                   constraints=[{"type": "ineq", "fun": cons, "jac": cons_jac}],
                   method="SLSQP", options={"maxiter": 600, "ftol": 1e-13})
    X, _ = unpack(res.x)
    s, _ = sq(X)
    if s.min() < 1 - 1e-9:
        return None
    return X, float(np.sqrt(s.max()))


def unit_triangles(X):
    n = len(X)
    D = np.linalg.norm(X[:, None] - X[None], axis=2)
    U = np.abs(D - 1) < TOL
    return sum(1 for a, b, c in itertools.combinations(range(n), 3) if U[a, b] and U[b, c] and U[a, c])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--nmin", type=int, default=4)
    ap.add_argument("--nmax", type=int, default=30)
    ap.add_argument("--starts", type=int, default=60)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--json")
    a = ap.parse_args()
    rng = np.random.default_rng(a.seed)
    out = {}
    for n in range(a.nmin, a.nmax + 1):
        t0 = time.time()
        best = None
        for k in range(a.starts):
            X0 = lattice_start(n, rng) if k % 2 == 0 else random_start(n, rng)
            r = solve(n, X0)
            if r and (best is None or r[1] < best[1] - 1e-12):
                best = r
        X, D = best
        ut = unit_triangles(X)
        out[n] = {"D": D, "unit_triangles": ut, "points": X.round(10).tolist()}
        print(f"n={n:3d}  D_best={D:.9f}  unit triangles={ut:3d}  ({time.time()-t0:.0f}s)", flush=True)
    if a.json:
        json.dump(out, open(a.json, "w"))


if __name__ == "__main__":
    main()
