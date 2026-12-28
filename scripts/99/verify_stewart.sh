#!/usr/bin/env bash
# Check N. Stewart's Lean partial result for Erdős #99 with lake comparator.
# Steps run on 2026-12-28 (Linux x86_64, 4 cores, 16 GB RAM). Logs: results/data/99/.
#
# Needs: the Lean 4.35.0-rc2 toolchain on PATH (see scripts/588/rebuild.sh, step 1),
# bubblewrap (`bwrap`), and a project with Mathlib 065356127b1d built
# (here: hard links of challenge588/.lake/packages from scripts/588/rebuild.sh).
set -euo pipefail
WORK=${WORK:-$HOME/lean}
REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
COMMIT=d2bab08b0fbd5537310ec2e859107bbc042dd64d
cd "$WORK"

# 1. The solution at the registered commit (PALOMAR-2026-10-16-000010).
[ -d Erdos-99-Partial ] || git clone https://github.com/Naveen18888/Erdos-99-Partial Erdos-99-Partial
git -C Erdos-99-Partial checkout -q "$COMMIT"
mkdir -p erdos99 && git -C Erdos-99-Partial archive "$COMMIT" | tar -x -C erdos99
mkdir -p erdos99/.lake && [ -d erdos99/.lake/packages ] || cp -al challenge588/.lake/packages erdos99/.lake/packages

# 2. A clean project holding only Challenge.lean (same Mathlib), and its export.
#    The comparator exports these declarations from the solution, so the challenge
#    export has to name the same ones (the list is printed by `lake comparator`).
mkdir -p challenge99/.lake
cp erdos99/Challenge.lean erdos99/lean-toolchain challenge99/
sed 's/"name": "erdos99partial"/"name": "challenge99"/' erdos99/lake-manifest.json > challenge99/lake-manifest.json
cat > challenge99/lakefile.toml <<'TOML'
name = "challenge99"
defaultTargets = ["Challenge"]

[[require]]
name = "mathlib"
git = "https://github.com/leanprover-community/mathlib4.git"
rev = "v4.35.0-rc2"

[[lean_lib]]
name = "Challenge"
TOML
[ -d challenge99/.lake/packages ] || cp -al challenge588/.lake/packages challenge99/.lake/packages
DECLS="Quot Quot.mk Quot.lift Quot.ind Erdos99.erdos99_finite_multiplicity Erdos99.erdos99_finite_multiplicity_explicit Erdos99.erdos99_of_finite_multiplicity propext Quot.sound Classical.choice Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight String.ofList Char.ofNat List eagerReduce Nat String String.mk Char optParam autoParam semiOutParam outParam"
(cd challenge99 && lake build Challenge && lake env leanexport Challenge -- $DECLS > "$WORK/challenge99.ndjson")

# 3. Build the solution, print the axioms, run the comparator
#    (comparator.json: three theorems, axioms propext/Quot.sound/Classical.choice, nanoda on).
cd erdos99
lake build Challenge Solution Erdos99Proof
lake env lean "$REPO_DIR/scripts/99/Ax99.lean"
lake comparator --challenge-from-export="$WORK/challenge99.ndjson"
