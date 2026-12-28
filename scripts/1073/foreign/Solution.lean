import Mathlib
import FactorialDivisors

/-!
Bridge from the foreign proof (nulltakt/papers @ 13956b84bc48, erdos-1073/FactorialDivisors.lean,
module `FactorialDivisors`, unchanged) to the Formal Conjectures statement of PR #10801.
Only this bridge is mine: the set in `A` equals the Finset in
`erdos1073_composite_factorial_plus_one_le_x_over_log_x`.
-/

abbrev Nat.Composite (n : ℕ) : Prop := 1 < n ∧ ¬n.Prime

open Nat Filter Asymptotics

namespace Erdos1073

/--
Let $A(x)$ count the number of composite $u < x$ such that $n!+1 \equiv 0 (\mod u)$ for some $n$.
-/
noncomputable def A (x : ℕ) : ℝ := {u | u.Composite ∧ ∃ n, n ! + 1 ≡ 0 [MOD u] ∧ u < x}.ncard

open scoped Classical in
theorem A_eq_card (x : ℕ) : A x = ((Finset.filter
    (fun u => 2 ≤ u ∧ ¬ Nat.Prime u ∧ ∃ n : ℕ, 1 ≤ n ∧ u ∣ (Nat.factorial n + 1))
    (Finset.range x)).card : ℝ) := by
  unfold A
  rw [← Set.ncard_coe_finset]
  congr 2
  ext u
  simp only [Set.mem_setOf_eq, Finset.coe_filter, Finset.mem_range]
  constructor
  · rintro ⟨⟨h1, hp⟩, n, hn, hux⟩
    have hd : u ∣ n ! + 1 := Nat.modEq_zero_iff_dvd.1 hn
    refine ⟨hux, by omega, hp, max n 1, le_max_right _ _, ?_⟩
    rcases Nat.eq_zero_or_pos n with rfl | hpos
    · simpa using hd
    · rwa [max_eq_left hpos]
  · rintro ⟨hux, h2, hp, n, -, hd⟩
    exact ⟨⟨h2, hp⟩, n, Nat.modEq_zero_iff_dvd.2 hd, hux⟩

theorem erdos_1073.variants.upper_x_div_log :
    ∃ C : ℝ, 0 < C ∧ ∀ᶠ x : ℕ in atTop, A x ≤ C * x / Real.log x := by
  obtain ⟨C, hC, X0, h⟩ := erdos1073_composite_factorial_plus_one_le_x_over_log_x
  refine ⟨C, hC, ?_⟩
  filter_upwards [eventually_ge_atTop X0] with x hx
  rw [A_eq_card]
  exact h x hx

end Erdos1073
