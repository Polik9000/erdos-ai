"""Compare per-n values of lpfstats.c (smallfile: n G s K exc cstar big) with check_small.py
(n G s K exc cstar) and s(n) with the OEIS A401176 b-file.
c* is compared only where lpfstats computed it exactly (big = 0, i.e. c* <= 1.5).
Usage: python3 compare_small.py lpfstats_small.txt check_small_out.txt b401176.txt
"""
import sys
C = {}
for l in open(sys.argv[1]):
    n, G, s, K, exc, c, big = l.split()
    C[int(n)] = (int(G), int(s), int(K), int(exc), float(c), int(big))
bad = cnt = 0
for l in open(sys.argv[2]):
    n, G, s, K, exc, c = l.split()
    n, c = int(n), float(c)
    g = C[n]; cnt += 1
    ok = g[0] == int(G) and g[1] == int(s) and g[3] == int(exc) and (g[3] == 1 or g[2] == int(K))
    ok = ok and (c > 1.5 if g[5] else abs(c - g[4]) < 1e-7)
    if not ok:
        bad += 1
        if bad < 10:
            print('MISMATCH', n, g, (G, s, K, exc, c))
print('lpfstats vs check_small.py: compared n = 2..%d (%d values), mismatches %d' % (max(C), cnt, bad))
b = {}
for l in open(sys.argv[3]):
    if l.strip() and not l.startswith('#'):
        n, a = l.split(); b[int(n)] = int(a)
ns = [n for n in b if n >= 2]
badb = [n for n in ns if C[n][1] != b[n]]
print('s(n) vs A401176 b-file: n = 2..%d (%d terms), mismatches %d' % (max(ns), len(ns), len(badb)))
