/-
Erdős #99: axioms of N. Stewart's Lean partial result
(Naveen18888/Erdos-99-Partial @ d2bab08, Palomar PALOMAR-2026-10-16-000010,
Lean 4.35.0-rc2, Mathlib 0653561). Run from the root of that project after
`lake build Challenge Solution Erdos99Proof`:
    lake env lean /path/to/Ax99.lean
-/
import Solution

#check @Erdos99.erdos99_finite_multiplicity
#check @Erdos99.erdos99_finite_multiplicity_explicit
#check @Erdos99.erdos99_of_finite_multiplicity
#print axioms Erdos99.erdos99_finite_multiplicity
#print axioms Erdos99.erdos99_finite_multiplicity_explicit
#print axioms Erdos99.erdos99_of_finite_multiplicity
