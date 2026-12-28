#!/usr/bin/env bash
# Build and check the Lean proof of Formal Conjectures `Erdos1055.exists_p` (category textbook).
# Run on 2026-12-28 (Linux x86_64, 4 cores, 16 GB RAM). Logs: results/data/1055/.
#
# Needs: the Lean 4.35.0-rc2 toolchain on PATH (see scripts/588/rebuild.sh, step 1),
# bubblewrap (`bwrap`) for `lake comparator`, and Mathlib 065356127b1d
# (here: hard links of challenge588/.lake/packages from scripts/588/rebuild.sh).
# Challenge.lean is the Formal Conjectures statement (HEAD 017f9f77ee75), copied verbatim
# except for the import and the attribute line; Solution.lean holds the same definition and the proof.
set -euo pipefail
WORK=${WORK:-$HOME/lean}
REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
mkdir -p "$WORK/es1055/.lake"
cp "$REPO_DIR"/scripts/1055/lean/* "$WORK/es1055/"
cd "$WORK/es1055"
[ -d .lake/packages ] || cp -al "$WORK/challenge588/.lake/packages" .lake/packages
lake build Challenge Solution
lake env lean Ax1055.lean
# The comparator exports these declarations from the solution; the challenge export must name the same ones.
DECLS="Quot Quot.mk Quot.lift Quot.ind Erdos1055.exists_p propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight String.ofList Char.ofNat List eagerReduce Nat String String.mk Char optParam autoParam semiOutParam outParam"
lake env leanexport Challenge -- $DECLS > "$WORK/challenge1055.ndjson"
lake comparator --challenge-from-export="$WORK/challenge1055.ndjson"
