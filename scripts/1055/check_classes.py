"""Independent check of scripts/1055/es_classes.c (Erdős #1055).

Different method: smallest-prime-factor sieve up to N, full factorisation of p+s,
class by recursion with memoisation (no segmenting, no nibble packing).
Prints the same checkpoint lines as the C program (x=10^3..N, counts of classes 1..15)
and the least prime of each class; the caller diffs these against the C output.
Usage: python3 check_classes.py N sign
"""
import sys
from array import array

def main():
    N = int(sys.argv[1]); s = int(sys.argv[2])
    L = N + 2
    spf = array("I", range(L + 1))
    i = 2
    while i * i <= L:
        if spf[i] == i:
            for j in range(i * i, L + 1, i):
                if spf[j] == j:
                    spf[j] = i
        i += 1
    cls = {}

    def pf(m):
        out = set()
        while m > 1:
            q = spf[m]; out.add(q)
            while m % q == 0:
                m //= q
        return out

    def klass(p):
        if p in cls:
            return cls[p]
        f = pf(p + s)
        if f <= {2, 3}:
            c = 1
        else:
            c = 1 + max(klass(q) for q in f)
        cls[p] = c
        return c

    cnt = [0] * 16; least = [0] * 16
    chk = [10 ** k for k in range(3, 20) if 10 ** k <= N]
    ci = 0
    for p in range(2, N + 1):
        if spf[p] != p:
            continue
        while ci < len(chk) and p > chk[ci]:
            print("x=%d %s" % (chk[ci], " ".join(str(c) for c in cnt[1:16]))); ci += 1
        c = klass(p); cnt[c] += 1
        if not least[c]:
            least[c] = p
    while ci < len(chk):
        print("x=%d %s" % (chk[ci], " ".join(str(c) for c in cnt[1:16]))); ci += 1
    print("N=%d sign=%d" % (N, s))
    for r in range(1, 16):
        if cnt[r]:
            print("class %d: count %d least %d" % (r, cnt[r], least[r]))

if __name__ == "__main__":
    sys.setrecursionlimit(10000)
    main()
