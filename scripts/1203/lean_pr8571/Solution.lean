import Mathlib
import Lemmas1203

/-! The lower bound for the endpoint version `endpointF` of Formal Conjectures PR #8571.
`endpointF n` unfolds to `⨆ k, term n k`, so the proof is the same as for the current `F`. -/

open Filter Real
open scoped ArithmeticFunction.omega

namespace Erdos1203

/-- The logarithmic weight $\log\log t/\log t$. -/
noncomputable def logWeight (t : ℕ) : ℝ := log (log (t : ℝ)) / log (t : ℝ)

/-- The formulation on erdosproblems.com uses $\omega(n+k)$ at the endpoint $k$. -/
noncomputable def endpointF (n : ℕ) : ℝ :=
  ⨆ k : ℕ, (ω (n + k) : ℝ) * logWeight k

theorem erdos_1203.variants.lower_bound :
    ∀ ε > 0, ∀ᶠ n in atTop, endpointF n ≥ 1 - ε := by
  intro ε hε
  obtain ⟨y, hP, hgood⟩ := exists_good ε hε
  refine Filter.Eventually.of_forall (fun n => ?_)
  obtain ⟨k, hk⟩ := term_ge n y hP
  have hle : term n k ≤ endpointF n := le_ciSup (bddAbove_term n) k
  linarith

end Erdos1203
