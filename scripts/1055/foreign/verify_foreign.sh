#!/usr/bin/env bash
# Check two foreign Lean proofs of Formal Conjectures `Erdos1055.exists_p` with lake comparator,
# against the same Challenge.lean as our own proof (scripts/1055/lean/Challenge.lean, FC HEAD 017f9f77ee75).
#  1. google-deepmind/formal-conjectures PR #11225 (rolottr, 2026-12-22), commit aaebb0a1254,
#     FormalConjectures/ErdosProblems/1055.lean: lines from `namespace Erdos1055` to `end ExistsP`,
#     with the `@[category ...]` lines removed (they need FormalConjecturesUtil).
#  2. earakely-scale/erdos commit c7849beac8a7 (linked from FC PR #8909), ErdosSwarm/Erdos1055.lean,
#     unchanged except its first import (FC module -> Defs1055 with the same definition IsOfClass).
# The foreign files are fetched at the pinned commits and checked by sha256; they are not stored here.
# Run on 2026-12-28 with Lean 4.35.0-rc2 and Mathlib 065356127b1d (see scripts/1055/verify_lean.sh).
set -euo pipefail
WORK=${WORK:-$HOME/lean}
REPO_DIR=$(cd "$(dirname "$0")/../../.." && pwd)
SRC="$WORK/foreign_src"; mkdir -p "$SRC"
fetch() { # repo sha path out sha256
  local d="$SRC/$(basename "$1")-$2"
  if [ ! -d "$d" ]; then git init -q "$d"; git -C "$d" fetch -q --depth=1 "https://github.com/$1" "$2"; fi
  git -C "$d" show "$2:$3" > "$4"
  echo "$5  $4" | sha256sum -c -
}
fetch google-deepmind/formal-conjectures aaebb0a125402f28d8c71ea25c2a1f044d1403bb \
  FormalConjectures/ErdosProblems/1055.lean "$SRC/pr11225_1055.lean" \
  3cfbeb7c8eae81e8fc696dbbe3e02aca34e517698ed40497a1edec66e5840e71
fetch earakely-scale/erdos c7849beac8a737b4cce6b8f426031ebc5bc84353 \
  ErdosSwarm/Erdos1055.lean "$SRC/earakely_Erdos1055.lean" \
  7b6b150f27615aaa4bf4b2a5a871a4ca2ec3331084107210211e1504910d928c
DECLS="Quot Quot.mk Quot.lift Quot.ind Erdos1055.exists_p propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight String.ofList Char.ofNat List eagerReduce Nat String String.mk Char optParam autoParam semiOutParam outParam"

# 1. PR #11225
P="$WORK/fc11225"; mkdir -p "$P/.lake"
cp "$REPO_DIR"/scripts/1055/foreign/pr11225/* "$P/"; cp "$REPO_DIR"/scripts/1055/lean/Challenge.lean "$P/"
python3 - "$SRC/pr11225_1055.lean" "$P/Solution.lean" <<'PY'
import sys
src = open(sys.argv[1]).read().split("\n")
a = next(i for i, l in enumerate(src) if l.startswith("namespace Erdos1055"))
b = next(i for i, l in enumerate(src) if l.startswith("end ExistsP"))
hdr = "\n".join(src[:next(i for i, l in enumerate(src) if l.startswith("-/")) + 1])  # Apache-2.0 notice
body = [l for l in src[a:b + 1] if not l.startswith("@[category")]
out = [hdr, "", "import Mathlib", "",
       "-- From google-deepmind/formal-conjectures PR #11225 (commit aaebb0a1254), lines %d-%d," % (a + 1, b + 1),
       "-- with the '@[category ...]' attribute lines removed.", ""] + body + ["", "end Erdos1055", ""]
open(sys.argv[2], "w").write("\n".join(out))
PY
cd "$P"; [ -d .lake/packages ] || cp -al "$WORK/challenge588/.lake/packages" .lake/packages
lake build Challenge Solution
lake env lean Ax.lean
lake env leanexport Challenge -- $DECLS > "$WORK/challenge_fc11225.ndjson"
lake comparator --challenge-from-export="$WORK/challenge_fc11225.ndjson"

# 2. earakely-scale/erdos
P="$WORK/ea1055"; mkdir -p "$P/.lake"
cp "$REPO_DIR"/scripts/1055/foreign/earakely/* "$P/"; cp "$REPO_DIR"/scripts/1055/lean/Challenge.lean "$P/"
{ echo "-- From earakely-scale/erdos commit c7849beac8a7, ErdosSwarm/Erdos1055.lean; first import replaced."
  sed '1s/.*/import Defs1055/' "$SRC/earakely_Erdos1055.lean"; } > "$P/Erdos1055EA.lean"
cd "$P"; [ -d .lake/packages ] || cp -al "$WORK/challenge588/.lake/packages" .lake/packages
lake build Challenge Defs1055 Erdos1055EA Solution
lake env lean Ax.lean
lake env leanexport Challenge -- $DECLS > "$WORK/challenge_ea1055.ndjson"
lake comparator --challenge-from-export="$WORK/challenge_ea1055.ndjson"
