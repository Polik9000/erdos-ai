#!/usr/bin/env bash
# Rebuild and check the Lean proof of Erdős #588 (and #101 as its k = 4 case).
#
# These are the steps run on 2026-12-28 (Linux x86_64, 4 cores, 15 GB RAM).
# Logs: results/data/588/ and results/data/101/.
#
# Needs: git, curl, python3 with the `zstandard` module (or the zstd tool),
# bubblewrap (`bwrap`) for the sandboxed comparator, ~25 GB free disk.
set -euo pipefail

WORK=${WORK:-$HOME/lean}
REPO_DIR=$(cd "$(dirname "$0")/../.." && pwd)
COMMIT=aebd8ab627eee5789942ed4939baf9f8d441126b
FC_COMMIT=e028240a61822d970c933f4656f51da025cf200b
TC=lean-4.35.0-rc2-linux
mkdir -p "$WORK"
cd "$WORK"

# 1. Toolchain pinned by the project's lean-toolchain (no elan needed).
#    sha256 of the archive on 2026-12-28:
#    b67d0e0ba959fc74e186f1b44aebca32d6ecb6a28f8e9a029fc4e9f73398a049
if [ ! -x "$TC/bin/lean" ]; then
  curl -sSLo lean.tar.zst "https://releases.lean-lang.org/lean4/v4.35.0-rc2/$TC.tar.zst"
  if command -v zstd >/dev/null; then tar --zstd -xf lean.tar.zst
  else python3 -c "import zstandard,tarfile;tarfile.open(fileobj=zstandard.ZstdDecompressor().stream_reader(open('lean.tar.zst','rb')),mode='r|').extractall('.',filter='tar')"
  fi
fi
export PATH="$WORK/$TC/bin:$PATH"

# 2. The proof at the registered commit.
[ -d erdos588 ] || git clone https://github.com/tokengr1nder/erdos588 erdos588
git -C erdos588 fetch --depth 1 origin "$COMMIT"
git -C erdos588 checkout -q "$COMMIT"

# 3. A clean project holding only Challenge.lean, so that the challenge
#    export never shares a build with the solution's code.
mkdir -p challenge588
cp erdos588/Challenge.lean erdos588/lean-toolchain challenge588/
sed 's/"name": "erdos588"/"name": "challenge588"/' erdos588/lake-manifest.json > challenge588/lake-manifest.json
cat > challenge588/lakefile.toml <<'EOF'
name = "challenge588"
defaultTargets = ["Challenge"]

[[require]]
name = "mathlib"
scope = "leanprover-community"
rev = "065356127b1dc0016f66b7283ce0ce2c4055aa55"

[[lean_lib]]
name = "Challenge"
globs = ["Challenge"]
EOF
(cd challenge588 && lake exe cache get && lake build Challenge && lake env leanexport Challenge > "$WORK/challenge588.ndjson")

# 4. Statement check: Challenge.lean against Formal Conjectures.
mkdir -p fc && (cd fc && { [ -d .git ] || git init -q; } \
  && { git remote get-url origin >/dev/null 2>&1 || git remote add origin https://github.com/google-deepmind/formal-conjectures; } \
  && git fetch -q --depth 1 origin "$FC_COMMIT" \
  && git checkout -q FETCH_HEAD -- FormalConjectures/ErdosProblems/588.lean FormalConjectures/ErdosProblems/101.lean FormalConjecturesForMathlib/Geometry/2d.lean)
python3 -I "$REPO_DIR/scripts/588/compare_statement.py" erdos588/Challenge.lean fc

# 5. Build the proof, print its axioms, derive #101.
cd erdos588
lake exe cache get
lake build Submission Challenge Erdos588
lake env lean "$REPO_DIR/scripts/588/Ax588.lean"
lake env lean "$REPO_DIR/scripts/101/Erdos101FromFC.lean"

# 6. Comparator (built into Lake since v4.35.0), in its bwrap sandbox,
#    against the clean challenge export. comparator.json in the project
#    names Erdos588.erdos_588, the three standard axioms and nanoda.
lake comparator --challenge-from-export="$WORK/challenge588.ndjson"
