"""Independent check of scripts/693/gaps693.c (Erdős #693) by direct definition.

For each x in [n, n^k] test every d with n < d < 2n for d | x (no sieve, no segments),
then take the maximal difference of consecutive elements.  Prints "k n maxgap pos count"
in the same format as gaps693.c.  Usage: python3 check_gaps.py k n1 n2
"""
import sys

def one(k, n):
    A = [x for x in range(n, n ** k + 1) if any(x % d == 0 for d in range(n + 1, 2 * n))]
    gap, pos = 0, 0
    for a, b in zip(A, A[1:]):
        if b - a > gap:
            gap, pos = b - a, a
    return gap, pos, len(A)

if __name__ == "__main__":
    k, n1, n2 = map(int, sys.argv[1:4])
    for n in range(n1, n2 + 1):
        g, p, c = one(k, n)
        print(k, n, g, p, c)
