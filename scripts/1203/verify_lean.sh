#!/usr/bin/env bash
# Build and check the Lean proof of Formal Conjectures `Erdos1203.erdos_1203.variants.lower_bound` (category research solved).
# Run on 2026-12-28 (Linux x86_64, 4 cores, 16 GB RAM). Logs: results/data/1203/.
#
# Needs: the Lean 4.35.0-rc2 toolchain on PATH (see scripts/588/rebuild.sh, step 1),
# bubblewrap (`bwrap`) for `lake comparator`, and Mathlib 065356127b1d
# (here: hard links of challenge588/.lake/packages from scripts/588/rebuild.sh).
# Challenge.lean is the Formal Conjectures statement (HEAD 017f9f77ee75), copied verbatim
# except for the import and the attribute line; Solution.lean holds the same definition and the proof.
set -euo pipefail
WORK=${WORK:-$HOME/lean}
REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
mkdir -p "$WORK/es1203/.lake"
cp "$REPO_DIR"/scripts/1203/lean/* "$WORK/es1203/"
cd "$WORK/es1203"
[ -d .lake/packages ] || cp -al "$WORK/challenge588/.lake/packages" .lake/packages
lake build Challenge Solution
lake env lean Ax1203.lean
# The comparator exports these declarations from the solution; the challenge export must name the same ones.
DECLS="Quot Quot.mk Quot.lift Quot.ind Erdos1203.erdos_1203.variants.lower_bound propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight String.ofList Char.ofNat List eagerReduce Nat String String.mk Char optParam autoParam semiOutParam outParam"
lake env leanexport Challenge -- $DECLS > "$WORK/challenge1203.ndjson"
lake comparator --challenge-from-export="$WORK/challenge1203.ndjson"

# Second check: the same proof against the endpoint statement of the open FC PR #8571
# (head 9732bf0), which renames the current F to endpointF and adds an interval version.
mkdir -p "$WORK/es1203b/.lake"
cp "$REPO_DIR"/scripts/1203/lean_pr8571/* "$WORK/es1203b/"
cd "$WORK/es1203b"
[ -d .lake/packages ] || cp -al "$WORK/challenge588/.lake/packages" .lake/packages
lake build Challenge Lemmas1203 Solution
lake env lean Ax.lean
lake env leanexport Challenge -- $DECLS > "$WORK/challenge1203b.ndjson"
lake comparator --challenge-from-export="$WORK/challenge1203b.ndjson"
