#!/usr/bin/env python3
"""Check candidates straight from the definition (no multiplicativity).

1. For each n given on the command line: factor by trial division, list all
   divisors, keep d with gcd(d, n/d) = 1, check that the sum without n is n.
2. --scan N: sum unitary divisors of every m <= N with a divisor sieve that
   tests gcd(d, m/d) = 1 for each pair, and print every unitary perfect m.
"""
import argparse
from math import gcd


def factor(n):
    f, p = {}, 2
    while p * p <= n:
        while n % p == 0:
            f[p] = f.get(p, 0) + 1
            n //= p
        p += 1
    if n > 1:
        f[n] = f.get(n, 0) + 1
    return f


def divisors(n):
    ds = [1]
    for p, e in factor(n).items():
        ds = [d * p ** k for d in ds for k in range(e + 1)]
    return ds


def check(n):
    u = [d for d in divisors(n) if gcd(d, n // d) == 1]
    s = sum(u) - n
    return s == n, len(u), s


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("n", nargs="*", type=int)
    ap.add_argument("--scan", type=int, default=0)
    a = ap.parse_args()
    for n in a.n:
        ok, k, s = check(n)
        print(f"{n}: unitary divisors={k}, sum of proper ones={s}, unitary perfect={ok}")
    if a.scan:
        N = a.scan
        s = [0] * (N + 1)
        for d in range(1, N + 1):
            for m in range(d, N + 1, d):
                if gcd(d, m // d) == 1:
                    s[m] += d
        hits = [m for m in range(1, N + 1) if s[m] - m == m]
        print(f"scan m <= {N}: unitary perfect = {hits}")


if __name__ == "__main__":
    main()
