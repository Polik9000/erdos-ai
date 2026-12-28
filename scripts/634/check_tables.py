#!/usr/bin/env python3
"""Erdős #634: exact arithmetic checks of published data plus a census.

1. Beeson–Roşu, arXiv:2607.23453v4, Table 4 (square-free tilings): check that
   the tile has a 120° angle (c^2 = a^2+ab+b^2), that the angles of T are
   the stated combinations of the tile's angles (alpha opposite a, beta opposite b),
   and that area(T)/area(tile) = N exactly (Heron, in integers).
   These are necessary conditions only; they do not check the tiling itself.
2. Census of N <= LIMIT. Constructions used: k^2, 2k^2, 3k^2, 6k^2, k^2+m^2
   (Soifer); the square-free examples 143, 330, 4830 (Beeson–Roşu), all
   times squares. Exclusion: primes p ≡ 3 (mod 4), p > 3 (Beeson–Roşu
   theorem). Every other N is only "neither constructed nor excluded in
   the sources used here". Other constructions exist that are not encoded here.
"""
import math
from fractions import Fraction

TABLE4 = [  # shape (as multiples (p,q) of alpha, beta for each angle of T), tile, T sides, N
    ([(2, 0), (0, 2), (1, 1)], (3, 5, 7), (39, 55, 49), 143),
    ([(1, 0), (0, 2), (2, 1)], (7, 8, 13), (91, 176, 195), 330),
    ([(1, 0), (2, 0), (0, 3)], (24, 11, 31), (961, 1426, 1155), 4830),
]


def heron16(a, b, c):
    return (a + b + c) * (-a + b + c) * (a - b + c) * (a + b - c)


def angle(opp, s1, s2):
    return math.acos((s1 * s1 + s2 * s2 - opp * opp) / (2 * s1 * s2))


def check_table4():
    ok_all = True
    for shape, (a, b, c), (X, Y, Z), N in TABLE4:
        r120 = c * c == a * a + a * b + b * b
        al, be = angle(a, b, c), angle(b, a, c)
        want = sorted(p * al + q * be for p, q in shape)
        got = sorted([angle(X, Y, Z), angle(Y, X, Z), angle(Z, X, Y)])
        angles_ok = all(abs(u - v) < 1e-9 for u, v in zip(want, got))
        ratio = Fraction(heron16(X, Y, Z), heron16(a, b, c))
        area_ok = ratio == N * N
        ok = r120 and angles_ok and area_ok
        ok_all &= ok
        print(f"tile {(a,b,c)} -> T {(X,Y,Z)}: 120deg={r120} angles={angles_ok} "
              f"area ratio^2={ratio} (N^2={N*N}) ok={ok}")
    return ok_all


def is_prime(n):
    return n > 1 and all(n % p for p in range(2, int(n ** 0.5) + 1))


def census(limit):
    base = set()
    for k in range(1, int(limit ** 0.5) + 2):
        for c in (1, 2, 3, 6):
            base.add(c * k * k)
        for m in range(1, k + 1):
            base.add(k * k + m * m)
    base |= {143, 330, 4830}
    possible = {b * s * s for b in base for s in range(1, int(limit ** 0.5) + 2) if b * s * s <= limit}
    excluded = {n for n in range(4, limit + 1) if is_prime(n) and n % 4 == 3}
    open_ = [n for n in range(2, limit + 1) if n not in possible and n not in excluded]
    return sorted(possible), sorted(excluded), open_


if __name__ == "__main__":
    print("Table 4 check:", "PASS" if check_table4() else "FAIL")
    LIMIT = 200
    pos, exc, opn = census(LIMIT)
    print(f"\nN <= {LIMIT}: constructed={len(pos)}, excluded={len(exc)}, neither={len(opn)}")
    print("excluded (prime, 3 mod 4, >3):", exc)
    print("neither constructed nor excluded here:", opn)
