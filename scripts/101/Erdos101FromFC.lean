/-
Erdős #101 from the Lean proof of Erdős #588 (case k = 4).

Check against a build of tokengr1nder/Erdos588 at commit
aebd8ab627eee5789942ed4939baf9f8d441126b (Lean 4.35.0-rc2), from that
project's root:

    lake env lean /path/to/Erdos101FromFC.lean

The definition `numLinesWithFourPointMax` and the statement `erdos_101`
are copied verbatim from google-deepmind/formal-conjectures,
FormalConjectures/ErdosProblems/101.lean at commit
e028240a61822d970c933f4656f51da025cf200b (attributes removed). The
helper definitions `linesWithPointsFor`, `NonCollinearFor` and the
notation `ℝ²` come from `Submission.E101.Official`, which the
comparator checked against the Formal Conjectures statement of #588.
-/
import Submission.E101.Official

open EuclideanGeometry Filter Asymptotics

namespace Erdos101Check

/-- Verbatim from Formal Conjectures (Erdos101.numLinesWithFourPointMax). -/
noncomputable def numLinesWithFourPointMax (n : ℕ) : ℕ :=
  sSup {((linesWithPointsFor 4 S).ncard)| (S : Set ℝ²)
    (_ : S.ncard = n) (_ : S.Finite) (_ : NonCollinearFor 5 S)}

/-- Verbatim statement of Formal Conjectures' `Erdos101.erdos_101`. -/
theorem erdos_101 :
    (fun n => (numLinesWithFourPointMax n : ℝ)) =o[atTop] (fun n => (n : ℝ)^2) :=
  Erdos588.erdos_588 4 le_rfl

end Erdos101Check

#print axioms Erdos101Check.erdos_101
