#!/usr/bin/env bash
# Check the foreign Lean proof of the bound A(x) << x / log x (Erdős #1073) with lake comparator.
# Statement: formal-conjectures PR #10801 (commit 3f5176a17a51), variant
#   Erdos1073.erdos_1073.variants.upper_x_div_log : ∃ C > 0, ∀ᶠ x in atTop, A x ≤ C * x / log x,
# with A as on FC HEAD 017f9f77ee75 (Challenge.lean here).
# Proof: nulltakt/papers commit 13956b84bc48, erdos-1073/FactorialDivisors.lean (fetched at the
# pinned commit, sha256-checked, compiled unchanged as module FactorialDivisors), plus our bridge
# Solution.lean (set in A = Finset in erdos1073_composite_factorial_plus_one_le_x_over_log_x).
# Run on 2026-12-28 with Lean 4.35.0-rc2 and Mathlib 065356127b1d (the author used Lean/Mathlib v4.36.0).
set -euo pipefail
WORK=${WORK:-$HOME/lean}
REPO_DIR=$(cd "$(dirname "$0")/../../.." && pwd)
SRC="$WORK/foreign_src"; mkdir -p "$SRC"
D="$SRC/papers-13956b84bc48"
if [ ! -d "$D" ]; then git init -q "$D"; git -C "$D" fetch -q --depth=1 https://github.com/nulltakt/papers 13956b84bc48764f120dd39446f49937e7371d37; fi
P="$WORK/nt1073"; mkdir -p "$P/.lake"
cp "$REPO_DIR"/scripts/1073/foreign/* "$P/"; rm -f "$P/verify_foreign.sh"
git -C "$D" show 13956b84bc48764f120dd39446f49937e7371d37:erdos-1073/FactorialDivisors.lean > "$P/FactorialDivisors.lean"
echo "1b9bf3aec3b7fba410867e83361d9a8b51c84b7f04039c184cc4f250a53661fc  $P/FactorialDivisors.lean" | sha256sum -c -
cd "$P"; [ -d .lake/packages ] || cp -al "$WORK/challenge588/.lake/packages" .lake/packages
lake build Challenge FactorialDivisors Solution
lake env lean Ax.lean
DECLS="Quot Quot.mk Quot.lift Quot.ind Erdos1073.erdos_1073.variants.upper_x_div_log propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight String.ofList Char.ofNat List eagerReduce Nat String String.mk Char optParam autoParam semiOutParam outParam"
lake env leanexport Challenge -- $DECLS > "$WORK/challenge_nt1073.ndjson"
lake comparator --challenge-from-export="$WORK/challenge_nt1073.ndjson"
