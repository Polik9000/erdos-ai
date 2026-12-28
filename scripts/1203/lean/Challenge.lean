import Mathlib

-- Statement copied from Formal Conjectures (google-deepmind/formal-conjectures @ 017f9f77ee75),
-- FormalConjectures/ErdosProblems/1203.lean; only the imports and the attribute lines changed,
-- and the open main conjecture erdos_1203 is left out.

open Filter Real
open scoped ArithmeticFunction.omega

namespace Erdos1203

/--
If $\omega(n)$ counts the number of distinct prime divisors of $n$ then let
$F(n)=\max_k \omega(n+k)\frac{\log\log k}{\log k}.$
-/
noncomputable def F (n : ℕ) : ℝ :=
  ⨆ k : ℕ, (ω (n + k) : ℝ) * (log (log (k : ℝ)) / log (k : ℝ))

/--
It is easy to prove that $F(n)\geq 1-o(1)$.
-/
theorem erdos_1203.variants.lower_bound :
    ∀ ε > 0, ∀ᶠ n in atTop, F n ≥ 1 - ε := by
  sorry

end Erdos1203
