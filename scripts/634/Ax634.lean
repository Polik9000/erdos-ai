/-
Erdős #634, prime case: axioms of the Lean proof of Beeson–Roşu
(mjbeeson/TriangleTilingPrimeLean @ 7880520, library TriangleTilingLaczkovich, Lean 4.30.0).
Run from the root of that project after `lake build TriangleTilingLaczkovich`:
    lake env lean /path/to/Ax634.lean
-/
import TriangleTilingLaczkovich

#check @TriangleTiling.Prime.prime634cor
#print Erdos634.Geometry.CongruentDissection
#print Erdos634.Geometry.Dissection
#print axioms TriangleTiling.Prime.prime634cor
