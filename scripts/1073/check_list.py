"""Check and classify the output of factorial_divisors.c (lines "u least_n all_n factorisation").

1. the factorisation multiplies to u;
2. direct computation of n! mod u for n = 1 .. p(u)-1 gives exactly the listed n (all_n);
3. class of u: p^2, squarefree p*q with n = p-1 (Wilson pair), squarefree p*q other, other.
Usage: python3 check_list.py FILE
"""
import sys
from collections import Counter

cls = Counter()
bad = 0
rows = 0
for line in open(sys.argv[1]):
    u, n, alln, f = line.split()
    u, n = int(u), int(n)
    alln = [int(x) for x in alln.split(',')]
    fac = [(int(a.split('^')[0]), int(a.split('^')[1])) for a in f.split('*')]
    prod = 1
    for q, e in fac:
        prod *= q ** e
    p = min(q for q, e in fac)
    r, hits = 1, []
    for m in range(1, p):
        r = r * m % u
        if r == u - 1:
            hits.append(m)
    rows += 1
    if prod != u or hits != alln or alln[0] != n:
        bad += 1
        print('BAD', line.strip())
    if len(fac) == 1 and fac[0][1] == 2:
        c = 'p^2'
    elif len(fac) == 2 and fac[0][1] == fac[1][1] == 1:
        c = 'pq, n = p-1 (Wilson pair)' if p - 1 in alln else 'pq, other n'
    else:
        c = 'other'
    cls[c] += 1
print('rows', rows, 'bad', bad)
for c, v in sorted(cls.items()):
    print(c, v)
