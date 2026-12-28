"""Independent spot check of single values from lpfstats.c for large n (trial division by primes).

For each n given on the command line prints G(n), s(n), K(n) (or 'exc') and c*(n), using the same
definitions as check_small.py:
  G(n)  = max{ j : n+j composite, p(n+j) > j } (0 if none)        (#463)
  s(n)  = n - min_{m>n composite} (m - p(m))                       (#463, A401176)
  K(n)  = min{ k >= 1 : p(n+k) > k^2+1 }                           (#680 (i))
  c*(n) = max_{k>=1} log p(n+k) / sqrt(k)                          (#680 (ii))
Usage: python3 spot_check.py n1 n2 ...
"""
import sys, math

def primes_upto(N):
    s = bytearray([1]) * (N + 1); s[0] = s[1] = 0
    for i in range(2, math.isqrt(N) + 1):
        if s[i]:
            s[i*i::i] = bytearray(len(s[i*i::i]))
    return [i for i in range(N + 1) if s[i]]

PR = []
def lpf(m):
    for p in PR:
        if p * p > m:
            return m
        if m % p == 0:
            return p
    raise ValueError("prime list too short")

def main():
    ns = [int(a) for a in sys.argv[1:]]
    global PR
    PR = primes_upto(math.isqrt(max(ns) + 10**6) + 10)
    for n in ns:
        cache = {}
        P = lambda m: cache.setdefault(m, lpf(m))
        G, j = 0, 1
        while j * j <= n + j:
            if P(n + j) != n + j and P(n + j) > j:
                G = j
            j += 1
        best, m = None, n + 1
        while True:
            if P(m) != m:
                v = m - P(m)
                best = v if best is None or v < best else best
            if best is not None and m - math.isqrt(m) - 1 > best:
                break
            m += 1
        K, k = None, 1
        while k * k + 1 < n + k:
            if P(n + k) > k * k + 1:
                K = k
                break
            k += 1
        c, k = 0.0, 1
        while True:
            c = max(c, math.log(P(n + k)) / math.sqrt(k))
            if math.log(n + k) / math.sqrt(k) <= c:
                break
            k += 1
        print(n, "G=%d" % G, "s=%d" % (n - best), "K=%s" % (K if K is not None else "exc"), "c*=%.4f" % c,
              "G/sqrt(n)=%.4f s/sqrt(n)=%.4f" % (G / math.sqrt(n), (n - best) / math.sqrt(n)))

if __name__ == "__main__":
    main()
