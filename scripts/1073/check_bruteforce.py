"""Independent brute-force check for Erdős #1073 (OEIS A256519).

For every composite u < X: let p = least prime factor of u.  If u | n!+1 then n < p
(p would divide n!), so it suffices to test n = 1 .. p-1, computing n! mod u directly.
This uses no facts about the structure of u beyond n < p(u), unlike factorial_divisors.c.
Prints the list of such u (one per line).  Usage: python3 check_bruteforce.py X
"""
import sys

def main():
    X = int(sys.argv[1])
    spf = list(range(X))
    i = 2
    while i * i < X:
        if spf[i] == i:
            for j in range(i * i, X, i):
                if spf[j] == j:
                    spf[j] = i
        i += 1
    for u in range(4, X):
        p = spf[u]
        if p == u:
            continue  # prime
        f = 1
        for n in range(1, p):
            f = f * n % u
            if f == u - 1:
                print(u)
                break

if __name__ == "__main__":
    main()
