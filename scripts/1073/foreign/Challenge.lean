import Mathlib

-- Statement from google-deepmind/formal-conjectures PR #10801 (head 3f5176a, 2026-12-19),
-- FormalConjectures/ErdosProblems/1073.lean: definition `A` (unchanged since HEAD 017f9f77ee75)
-- and the new variant `erdos_1073.variants.upper_x_div_log`. `Nat.Composite` is copied from
-- FormalConjecturesForMathlib/Data/Nat/Prime/Composite.lean. Only the imports and the attribute
-- lines changed; the open main conjecture is left out.

abbrev Nat.Composite (n : ℕ) : Prop := 1 < n ∧ ¬n.Prime

open Nat Filter Asymptotics

namespace Erdos1073

/--
Let $A(x)$ count the number of composite $u < x$ such that $n!+1 \equiv 0 (\mod u)$ for some $n$.
-/
noncomputable def A (x : ℕ) : ℝ := {u | u.Composite ∧ ∃ n, n ! + 1 ≡ 0 [MOD u] ∧ u < x}.ncard

theorem erdos_1073.variants.upper_x_div_log :
    ∃ C : ℝ, 0 < C ∧ ∀ᶠ x : ℕ in atTop, A x ≤ C * x / Real.log x := by
  sorry

end Erdos1073
