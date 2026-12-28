"""Independent check of scripts/463_680/lpfstats.c for n <= N (direct definitions, trial division).

For each n in [2, N] prints: n G(n) s(n) K(n) exc(n) c*(n)
  G(n)  = max{ m-n : m composite, n < m < n + p(m) } (0 if none)            [#463]
  s(n)  = n - min_{m>n composite} (m - p(m))                                [#463, OEIS A401176]
  K(n)  = min{ k>=1 : p(n+k) > k^2+1 }, exc(n)=1 if no such k exists        [#680 (i)]
  c*(n) = max_{k>=1} log p(n+k)/sqrt(k)                                     [#680 (ii), C=0]
Usage: python3 check_small.py N
"""
import sys, math

def lpf(m):
    if m % 2 == 0:
        return 2
    d = 3
    while d * d <= m:
        if m % d == 0:
            return d
        d += 2
    return m

def main():
    N = int(sys.argv[1])
    top = N + 2 * int(math.isqrt(N)) + 2000
    P = [0, 1] + [lpf(m) for m in range(2, top + 1)]
    comp = lambda m: P[m] != m
    for n in range(2, N + 1):
        # G(n): any valid m satisfies m - n < p(m) <= sqrt(m)
        G = 0
        j = 1
        while j * j <= n + j:
            m = n + j
            if comp(m) and P[m] > j:
                G = j
            j += 1
        # s(n): m - p(m) >= m - sqrt(m) is increasing, so stop once m - sqrt(m) > best
        best = None
        m = n + 1
        while True:
            if comp(m):
                v = m - P[m]
                if best is None or v < best:
                    best = v
            if best is not None and m - math.isqrt(m) - 1 > best:
                break
            m += 1
        s = n - best
        # K(n)
        K, exc = 0, 0
        k = 1
        while True:
            if k * k + 1 >= n + k:
                exc = 1
                break
            if P[n + k] > k * k + 1:
                K = k
                break
            k += 1
        # c*(n): log(n+k)/sqrt(k) is decreasing, stop when it drops below the best value
        c = 0.0
        k = 1
        while True:
            v = math.log(P[n + k]) / math.sqrt(k)
            c = max(c, v)
            if math.log(n + k) / math.sqrt(k) <= c:
                break
            k += 1
        print(n, G, s, K, exc, "%.9f" % c)

if __name__ == "__main__":
    main()
