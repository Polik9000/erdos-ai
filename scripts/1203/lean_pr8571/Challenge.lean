import Mathlib

-- Statement from google-deepmind/formal-conjectures PR #8571 (open, head 9732bf0, 2026-11-28),
-- FormalConjectures/ErdosProblems/1203.lean: the definitions logWeight, endpointF and the variant
-- erdos_1203.variants.lower_bound, copied verbatim except for the import and the attribute line.

open Filter Real
open scoped ArithmeticFunction.omega

namespace Erdos1203

/-- The logarithmic weight $\log\log t/\log t$. -/
noncomputable def logWeight (t : ℕ) : ℝ := log (log (t : ℝ)) / log (t : ℝ)

/-- The formulation on erdosproblems.com uses $\omega(n+k)$ at the endpoint $k$. -/
noncomputable def endpointF (n : ℕ) : ℝ :=
  ⨆ k : ℕ, (ω (n + k) : ℝ) * logWeight k

/-- For every $\varepsilon>0$, the weighted endpoint supremum is eventually at least
$1-\varepsilon$. -/
theorem erdos_1203.variants.lower_bound :
    ∀ ε > 0, ∀ᶠ n in atTop, endpointF n ≥ 1 - ε := by
  sorry

end Erdos1203
