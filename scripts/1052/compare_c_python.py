"""Compare the C search (upn_box_search.c) with the Python search (upn_box_search.py).

Both programs build the same search tree, so the node count for every a must be equal,
and so must the solutions. For each solution of the C log the script also rebuilds n and
checks sigma*(n) = 2n from the factorisation.

Usage: python3 compare_c_python.py C_LOG [PY_JSON]
"""
import json, re, sys

def sigma_star_ok(a, odd):
    n, s = 2 ** a, 2 ** a + 1
    for q in odd:
        n *= q; s *= q + 1
    return n, s == 2 * n

text = open(sys.argv[1]).read()
nodes = {int(a): int(c) for a, c in re.findall(r"NODES a=(\d+) (\d+)", text)}
sols = []
for a, odd in re.findall(r"SOL a=(\d+) odd=([\d,]+)", text):
    n, ok = sigma_star_ok(int(a), [int(x) for x in odd.split(",")])
    sols.append(n)
    print("solution", n, "sigma*(n)=2n:", ok)
    assert ok
print("C total nodes", sum(nodes.values()))
if len(sys.argv) > 2:
    d = json.load(open(sys.argv[2]))
    py = {int(k): v for k, v in d["nodes_per_a"].items()}
    same_nodes = py == nodes
    same_sols = sorted(sols) == sorted(int(x) for x in d["solutions"])
    print("Python total nodes", d["nodes"], "| per-a nodes identical:", same_nodes, "| solutions identical:", same_sols)
    assert same_nodes and same_sols
print("OK")
