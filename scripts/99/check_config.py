#!/usr/bin/env python3
"""Independent re-check of configurations saved by min_diam_search.py.

Pure Python (math, no numpy). For each n: minimum distance, diameter, number of
unit triangles at two tolerances, and the distance of the closest triple to a
unit equilateral triangle (max |d-1| over its three sides).
"""
import itertools
import json
import math
import sys


def main(paths):
    data = {}
    for p in paths:
        data.update(json.load(open(p)))
    for key in sorted(data, key=int):
        P = data[key]["points"]
        n = len(P)
        dist = {(i, j): math.dist(P[i], P[j]) for i, j in itertools.combinations(range(n), 2)}
        dmin, dmax = min(dist.values()), max(dist.values())
        s = 1 / dmin  # rescale so the minimum distance is exactly 1
        dd = {k: v * s for k, v in dist.items()}

        def dev(a, b, c):
            return max(abs(dd[(a, b)] - 1), abs(dd[(b, c)] - 1), abs(dd[(a, c)] - 1))

        devs = [dev(*t) for t in itertools.combinations(range(n), 3)]
        u6 = sum(x < 1e-6 for x in devs)
        u4 = sum(x < 1e-4 for x in devs)
        print(f"n={n:3d} min={dmin:.12f} diam/min={dmax*s:.9f} "
              f"unit_tri(1e-6)={u6:3d} unit_tri(1e-4)={u4:3d} closest={min(devs):.2e}")


if __name__ == "__main__":
    main(sys.argv[1:])
