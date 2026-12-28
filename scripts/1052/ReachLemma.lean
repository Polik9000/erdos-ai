/-
Erdős #1052: the reachability lemma behind scripts/1052/upn_box_search.py.

Write a unitary perfect number as n = 2^a * ∏_{q ∈ S} q, where S is the set
of its odd prime-power components. Since σ* is multiplicative and
σ*(q) = q + 1 on prime powers, σ*(n) = 2n reads

    (2^a + 1) * ∏_{q ∈ S} (q + 1) = 2^(a+1) * ∏_{q ∈ S} q.

The search starts from the primes of 2^a + 1 and, for every component q it
fixes, follows the primes of q + 1. Let C be the components whose prime it
never reaches. Then no prime of a component in C divides 2^a + 1, nor r + 1
for a component r outside C (otherwise that prime would be reached). The
theorem below says that such a C must be empty, so the search meets every
odd prime of n.

Check (Lean 4.35.0-rc2, Mathlib 065356127b1dc0016f66b7283ce0ce2c4055aa55),
from the root of a project with that Mathlib:

    lake env lean /path/to/ReachLemma.lean
-/
import Mathlib.Algebra.BigOperators.Associated
import Mathlib.Algebra.Order.BigOperators.GroupWithZero.Finset
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith

open Finset

namespace Erdos1052Reach

/-- The unreached part `C` of the components of a unitary perfect number is empty. -/
theorem unreached_empty (S C : Finset ℕ) (a : ℕ) (hCS : C ⊆ S)
    (heq : (2 ^ a + 1) * ∏ q ∈ S, (q + 1) = 2 ^ (a + 1) * ∏ q ∈ S, q)
    (hclosed : ∀ p : ℕ, p.Prime → (∃ q ∈ C, p ∣ q) →
      ¬ p ∣ 2 ^ a + 1 ∧ ∀ r ∈ S \ C, ¬ p ∣ r + 1) :
    C = ∅ := by
  by_contra hne
  have hC : C.Nonempty := Finset.nonempty_iff_ne_empty.mpr hne
  set X := ∏ q ∈ C, q with hX
  set Y := ∏ q ∈ C, (q + 1) with hY
  set P0 := ∏ r ∈ S \ C, r with hP0
  set P1 := ∏ r ∈ S \ C, (r + 1) with hP1
  have hsplit0 : ∏ q ∈ S, q = P0 * X := (Finset.prod_sdiff hCS).symm
  have hsplit1 : ∏ q ∈ S, (q + 1) = P1 * Y := (Finset.prod_sdiff hCS).symm
  rw [hsplit0, hsplit1] at heq
  -- X is coprime to Z := (2^a + 1) * P1.
  have hcop : Nat.Coprime X ((2 ^ a + 1) * P1) := by
    apply Nat.coprime_of_dvd
    intro p hp hpX hpZ
    have hpX' : ∃ q ∈ C, p ∣ q := (Prime.dvd_finsetProd_iff hp.prime _).mp hpX
    obtain ⟨h1, h2⟩ := hclosed p hp hpX'
    rcases (Nat.Prime.dvd_mul hp).mp hpZ with h | h
    · exact h1 h
    · obtain ⟨r, hr, hpr⟩ := (Prime.dvd_finsetProd_iff hp.prime _).mp h
      exact h2 r hr hpr
  -- Hence X ∣ Y.
  have hXY : X ∣ Y := by
    have : X ∣ ((2 ^ a + 1) * P1) * Y := ⟨2 ^ (a + 1) * P0, by rw [mul_assoc, heq]; ring⟩
    exact hcop.dvd_of_dvd_mul_left this
  have hYpos : 0 < Y := Finset.prod_pos (fun q _ => Nat.succ_pos q)
  have hP1pos : 0 < P1 := Finset.prod_pos (fun q _ => Nat.succ_pos q)
  have hXpos : 0 < X := Nat.pos_of_dvd_of_pos hXY hYpos
  have hqpos : ∀ q ∈ C, 0 < q := by
    intro q hq
    rcases Nat.eq_zero_or_pos q with h0 | h0
    · exfalso
      have : X = 0 := Finset.prod_eq_zero hq h0
      omega
    · exact h0
  have hXltY : X < Y :=
    Finset.prod_lt_prod_of_nonempty₀ hqpos (fun q _ => Nat.lt_succ_self q) hC
  -- So Y ≥ 2X.
  have h2X : 2 * X ≤ Y := by
    obtain ⟨m, hm⟩ := hXY
    have hm0 : m ≠ 0 := by
      rintro rfl
      rw [mul_zero] at hm
      omega
    have hm1 : m ≠ 1 := by
      rintro rfl
      rw [mul_one] at hm
      omega
    have hm2 : 2 ≤ m := by omega
    calc 2 * X ≤ m * X := Nat.mul_le_mul_right X hm2
      _ = Y := by rw [hm, mul_comm]
  have hP01 : P0 ≤ P1 :=
    Finset.prod_le_prod₀ (fun r _ => Nat.zero_le r) (fun r _ => Nat.le_succ r)
  -- Contradiction with the equation.
  have hpow : 2 ^ (a + 1) = 2 * 2 ^ a := by ring
  rw [hpow] at heq
  have h1 : (2 ^ a + 1) * (P1 * Y) ≥ (2 ^ a + 1) * (P0 * (2 * X)) :=
    Nat.mul_le_mul_left _ (Nat.mul_le_mul hP01 h2X)
  rcases Nat.eq_zero_or_pos P0 with h0 | h0
  · rw [h0] at heq
    have : 0 < (2 ^ a + 1) * (P1 * Y) := by positivity
    simp at heq
    omega
  · have hgt : (2 ^ a + 1) * (P0 * (2 * X)) > 2 * 2 ^ a * (P0 * X) := by
      have : 0 < P0 * X := Nat.mul_pos h0 hXpos
      nlinarith
    omega

end Erdos1052Reach

#print axioms Erdos1052Reach.unreached_empty
