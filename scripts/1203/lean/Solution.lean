import Mathlib

/-!
# Erdős Problem 1203, variant `lower_bound`: `F(n) ≥ 1 - o(1)`

The statement is copied from Formal Conjectures
(`FormalConjectures/ErdosProblems/1203.lean`, `Erdos1203.erdos_1203.variants.lower_bound`).

Proof. Write `term n k = ω(n+k) · log log k / log k`, so that `F n = ⨆ k, term n k`.

* The supremum is a real supremum: `term n k ≤ n + 68 + 2 log (n+1)` for all `k`
  (`term_le`), using `ω m ≤ Y + log m / log Y` with `Y = √(log k)` (`omega_le`).
* For a primorial `P = y#` and any `n`, the choice `k = 2P - n % P ∈ (P, 2P]` makes `P ∣ n + k`,
  so `ω(n+k) ≥ π(y)`, and `log t / t` is antitone on `[e, ∞)`, which gives
  `term n k ≥ π(y) · log L / L` with `L = log (2P)` (`term_ge`).
* With `y = m⁴`, Chebyshev's bounds in Mathlib (`theta_ge`, `theta_le_pi_mul_log`) give
  `θ(y) ≥ y/2`, `L = log 2 + θ(y) ≤ π(y) (log y + 1)` and `log L ≥ log y - log 2`, hence
  `π(y) · log L / L ≥ (log y - log 2)/(log y + 1) ≥ 1 - ε` once `log m ≥ 1/ε` (`exists_good`).

So in fact `F n ≥ 1 - ε` for every `n`, not only eventually.
-/

open Filter Real
open scoped ArithmeticFunction.omega

namespace Erdos1203

/--
If $\omega(n)$ counts the number of distinct prime divisors of $n$ then let
$F(n)=\max_k \omega(n+k)\frac{\log\log k}{\log k}.$
-/
noncomputable def F (n : ℕ) : ℝ :=
  ⨆ k : ℕ, (ω (n + k) : ℝ) * (log (log (k : ℝ)) / log (k : ℝ))

noncomputable def term (n k : ℕ) : ℝ := (ω (n + k) : ℝ) * (log (log (k : ℝ)) / log (k : ℝ))

theorem omega_eq_card (m : ℕ) : ω m = m.primeFactors.card := by
  rw [ArithmeticFunction.cardDistinctFactors_apply, Nat.primeFactors, List.card_toFinset]

theorem omega_le_self (m : ℕ) : (ω m : ℝ) ≤ m := by
  rw [omega_eq_card]
  have : m.primeFactors ⊆ Finset.Icc 1 m := fun p hp =>
    Finset.mem_Icc.2 ⟨(Nat.prime_of_mem_primeFactors hp).one_lt.le, Nat.le_of_mem_primeFactors hp⟩
  have h := Finset.card_le_card this
  rw [Nat.card_Icc] at h
  exact_mod_cast (h.trans (by omega))

theorem ratio_le_one (k : ℕ) : log (log (k : ℝ)) / log (k : ℝ) ≤ 1 := by
  rcases (Real.log_natCast_nonneg k).eq_or_lt with h | h
  · rw [← h]; simp
  · rw [div_le_one h]
    linarith [Real.log_le_sub_one_of_pos h]

/-- `ω m ≤ Y + log m / log Y` for every real `Y > 1`. -/
theorem omega_le (m : ℕ) (hm : m ≠ 0) (Y : ℝ) (hY : 1 < Y) :
    (ω m : ℝ) ≤ Y + log m / log Y := by
  classical
  rw [omega_eq_card]
  set S := m.primeFactors
  have hsplit := Finset.card_filter_add_card_filter_not (s := S) (fun p : ℕ => (p : ℝ) ≤ Y)
  have h1 : ((S.filter fun p : ℕ => (p : ℝ) ≤ Y).card : ℝ) ≤ Y := by
    have hsub : (S.filter fun p : ℕ => (p : ℝ) ≤ Y) ⊆ Finset.Icc 1 ⌊Y⌋₊ := by
      intro p hp
      rw [Finset.mem_filter] at hp
      exact Finset.mem_Icc.2 ⟨(Nat.prime_of_mem_primeFactors hp.1).one_lt.le,
        Nat.le_floor hp.2⟩
    have := Finset.card_le_card hsub
    rw [Nat.card_Icc] at this
    calc ((S.filter fun p : ℕ => (p : ℝ) ≤ Y).card : ℝ) ≤ (⌊Y⌋₊ : ℝ) := by
          exact_mod_cast this.trans (by omega)
      _ ≤ Y := Nat.floor_le (by linarith)
  have hlogY : 0 < log Y := Real.log_pos hY
  have h2 : ((S.filter fun p : ℕ => ¬ (p : ℝ) ≤ Y).card : ℝ) * log Y ≤ log m := by
    set S2 := S.filter fun p : ℕ => ¬ (p : ℝ) ≤ Y
    have hS2 : S2 ⊆ S := Finset.filter_subset _ _
    have hpos : ∀ p ∈ S2, (0 : ℝ) < p := fun p hp => by
      have := (Nat.prime_of_mem_primeFactors (hS2 hp)).pos
      exact_mod_cast this
    have hsum : S2.card • log Y ≤ ∑ p ∈ S2, log (p : ℝ) := by
      apply Finset.card_nsmul_le_sum
      intro p hp
      have : Y < p := lt_of_not_ge (Finset.mem_filter.1 hp).2
      exact Real.log_le_log (by linarith) this.le
    have hprod : ∑ p ∈ S2, log (p : ℝ) = log (∏ p ∈ S2, (p : ℝ)) :=
      (Real.log_prod (fun p hp => (hpos p hp).ne')).symm
    have hdvd : ∏ p ∈ S2, p ∣ m :=
      (Finset.prod_dvd_prod_of_subset _ _ _ hS2).trans (Nat.prod_primeFactors_dvd m)
    have hle : (∏ p ∈ S2, (p : ℝ)) ≤ m := by
      have := Nat.le_of_dvd (Nat.pos_of_ne_zero hm) hdvd
      have h' : ((∏ p ∈ S2, p : ℕ) : ℝ) ≤ (m : ℝ) := by exact_mod_cast this
      simpa [Nat.cast_prod] using h'
    rw [nsmul_eq_mul] at hsum
    calc (S2.card : ℝ) * log Y ≤ ∑ p ∈ S2, log (p : ℝ) := hsum
      _ = log (∏ p ∈ S2, (p : ℝ)) := hprod
      _ ≤ log m := Real.log_le_log (Finset.prod_pos hpos) hle
  have h2' : ((S.filter fun p : ℕ => ¬ (p : ℝ) ≤ Y).card : ℝ) ≤ log m / log Y := by
    rw [le_div_iff₀ hlogY]; exact h2
  rw [← hsplit]
  push_cast
  linarith


theorem log_le_two_sqrt {L : ℝ} (hL : 0 < L) : log L ≤ 2 * √L := by
  have hs : 0 < √L := Real.sqrt_pos.2 hL
  have h1 : log L = 2 * log √L := by
    rw [← Real.log_rpow hs, show ((2 : ℝ)) = ((2 : ℕ) : ℝ) by norm_num, Real.rpow_natCast,
      Real.sq_sqrt hL.le]
  rw [h1]
  linarith [Real.log_le_sub_one_of_pos hs]

theorem four_le_log {k : ℕ} (hk : 64 ≤ k) : 4 ≤ log (k : ℝ) := by
  have h64 : log (64 : ℝ) = 6 * log 2 := by
    rw [show (64 : ℝ) = 2 ^ 6 by norm_num, Real.log_pow]; norm_num
  have : log (64 : ℝ) ≤ log k := Real.log_le_log (by norm_num) (by exact_mod_cast hk)
  linarith [Real.log_two_gt_d9]

theorem term_le (n k : ℕ) : term n k ≤ n + 68 + 2 * log (n + 1) := by
  have hlogn : 0 ≤ log ((n : ℝ) + 1) := Real.log_nonneg (by linarith [(Nat.cast_nonneg n : (0:ℝ) ≤ n)])
  have hω : (0 : ℝ) ≤ ω (n + k) := Nat.cast_nonneg _
  unfold term
  by_cases hk : k < 64
  · have hk63 : (k : ℝ) ≤ 63 := by exact_mod_cast (by omega : k ≤ 63)
    calc (ω (n + k) : ℝ) * (log (log (k : ℝ)) / log (k : ℝ)) ≤ (ω (n + k) : ℝ) * 1 :=
          mul_le_mul_of_nonneg_left (ratio_le_one k) hω
      _ ≤ ((n + k : ℕ) : ℝ) := by rw [mul_one]; exact omega_le_self _
      _ ≤ n + 68 + 2 * log (n + 1) := by push_cast; linarith
  replace hk : 64 ≤ k := by omega
  set L := log (k : ℝ) with hLdef
  have hL4 : 4 ≤ L := four_le_log hk
  have hLpos : 0 < L := by linarith
  have hsqrt : 2 ≤ √L := by
    rw [show (2 : ℝ) = √4 by rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
    exact Real.sqrt_le_sqrt hL4
  have hlogL : 0 < log L := Real.log_pos (by linarith)
  have hlogsqrt : log √L = log L / 2 := by
    rw [Real.log_sqrt hLpos.le]
  have hm : n + k ≠ 0 := by omega
  have hωle := omega_le (n + k) hm (√L) (by linarith)
  rw [hlogsqrt] at hωle
  -- log (n+k) ≤ log (n+1) + L
  have hkpos : (0:ℝ) < k := by exact_mod_cast (by omega : 0 < k)
  have hnkpos : (0:ℝ) < ((n + k : ℕ) : ℝ) := by exact_mod_cast (by omega : 0 < n + k)
  have hnk : log ((n + k : ℕ) : ℝ) ≤ log ((n : ℝ) + 1) + L := by
    rw [hLdef, ← Real.log_mul (by positivity) hkpos.ne']
    apply Real.log_le_log hnkpos
    push_cast
    have hk1 : (1 : ℝ) ≤ k := by exact_mod_cast (by omega : 1 ≤ k)
    nlinarith [(Nat.cast_nonneg n : (0:ℝ) ≤ n)]
  have hratio : 0 ≤ log L / L := div_nonneg hlogL.le hLpos.le
  have key1 : √L * (log L / L) ≤ 2 := by
    rw [mul_div_assoc', div_le_iff₀ hLpos]
    have := log_le_two_sqrt hLpos
    have hss : √L * √L = L := Real.mul_self_sqrt hLpos.le
    nlinarith [Real.sqrt_nonneg L]
  have key2 : log ((n + k : ℕ) : ℝ) / (log L / 2) * (log L / L) ≤ 2 * log ((n : ℝ) + 1) + 2 := by
    have e : log ((n + k : ℕ) : ℝ) / (log L / 2) * (log L / L) = 2 * log ((n + k : ℕ) : ℝ) / L := by
      field_simp
    rw [e, div_le_iff₀ hLpos]
    nlinarith
  calc (ω (n + k) : ℝ) * (log L / L)
      ≤ (√L + log ((n + k : ℕ) : ℝ) / (log L / 2)) * (log L / L) :=
        mul_le_mul_of_nonneg_right hωle hratio
    _ = √L * (log L / L) + log ((n + k : ℕ) : ℝ) / (log L / 2) * (log L / L) := by ring
    _ ≤ 2 + (2 * log ((n : ℝ) + 1) + 2) := add_le_add key1 key2
    _ ≤ n + 68 + 2 * log (n + 1) := by linarith [(Nat.cast_nonneg n : (0:ℝ) ≤ n)]

theorem bddAbove_term (n : ℕ) : BddAbove (Set.range (term n)) :=
  ⟨n + 68 + 2 * log (n + 1), by rintro _ ⟨k, rfl⟩; exact term_le n k⟩


theorem log_ge_e {x : ℝ} (hx : 16 ≤ x) : exp 1 ≤ log x := by
  have h16 : log (16 : ℝ) = 4 * log 2 := by
    rw [show (16 : ℝ) = 2 ^ 4 by norm_num, Real.log_pow]; norm_num
  have : log (16 : ℝ) ≤ log x := Real.log_le_log (by norm_num) hx
  linarith [Real.log_two_gt_d9, Real.exp_one_lt_d9]

/-- For every `n` there is `k ∈ (P, 2P]` with `P = y#` dividing `n + k`. -/
theorem term_ge (n y : ℕ) (hP : 16 ≤ primorial y) :
    ∃ k, (Nat.primeCounting y : ℝ) *
      (log (log (2 * primorial y : ℝ)) / log (2 * primorial y : ℝ)) ≤ term n k := by
  set P := primorial y with hPdef
  have hP0 : 0 < P := primorial_pos y
  refine ⟨2 * P - n % P, ?_⟩
  have hmod : n % P < P := Nat.mod_lt _ hP0
  have hdiv := Nat.div_add_mod n P
  set k := 2 * P - n % P with hk
  have hkP : P < k := by omega
  have hk2P : k ≤ 2 * P := by omega
  have hnk : n + k = P * (n / P + 2) := by rw [Nat.mul_add]; omega
  -- ω (n + k) ≥ π y
  have hω : (Nat.primeCounting y : ℝ) ≤ ω (n + k) := by
    rw [omega_eq_card, ← Nat.primesLE_card_eq_primeCounting, ← primeFactors_primorial]
    have hsub : (primorial y).primeFactors ⊆ (n + k).primeFactors :=
      Nat.primeFactors_mono (Dvd.intro _ hnk.symm) (by omega)
    exact_mod_cast Finset.card_le_card hsub
  -- the ratio at k is at least the ratio at 2P
  have hkR : (16 : ℝ) ≤ k := by
    have : 16 ≤ k := by omega
    exact_mod_cast this
  have h2PR : (k : ℝ) ≤ 2 * P := by exact_mod_cast hk2P
  have he1 : exp 1 ≤ log (k : ℝ) := log_ge_e hkR
  have he2 : exp 1 ≤ log (2 * P : ℝ) := log_ge_e (by linarith)
  have hlogle : log (k : ℝ) ≤ log (2 * P : ℝ) := Real.log_le_log (by linarith) h2PR
  have hanti := Real.log_div_self_antitoneOn (Set.mem_Ici.2 he1) (Set.mem_Ici.2 he2) hlogle
  have hpos2 : 0 ≤ log (log (2 * P : ℝ)) / log (2 * P : ℝ) := by
    apply div_nonneg
    · exact Real.log_nonneg (by linarith [Real.add_one_le_exp (1 : ℝ)])
    · linarith [Real.exp_pos 1]
  unfold term
  calc (Nat.primeCounting y : ℝ) * (log (log (2 * P : ℝ)) / log (2 * P : ℝ))
      ≤ (ω (n + k) : ℝ) * (log (log (2 * P : ℝ)) / log (2 * P : ℝ)) :=
        mul_le_mul_of_nonneg_right hω hpos2
    _ ≤ (ω (n + k) : ℝ) * (log (log (k : ℝ)) / log (k : ℝ)) :=
        mul_le_mul_of_nonneg_left hanti (Nat.cast_nonneg _)


/-- Chebyshev: for `y = m ^ 4` with `m ≥ 50` we have `θ(y) ≥ y / 2`. -/
theorem theta_half (m : ℕ) (hm : 50 ≤ m) :
    ((m ^ 4 : ℕ) : ℝ) / 2 ≤ Chebyshev.theta ((m ^ 4 : ℕ) : ℝ) := by
  have h := Chebyshev.theta_ge (m ^ 4)
  have hmR : (50 : ℝ) ≤ m := by exact_mod_cast hm
  have hm0 : (0 : ℝ) < m := by linarith
  have hsq : √((m ^ 4 : ℕ) : ℝ) = (m : ℝ) ^ 2 := by
    rw [show ((m ^ 4 : ℕ) : ℝ) = ((m : ℝ) ^ 2) ^ 2 by push_cast; ring]
    exact Real.sqrt_sq (by positivity)
  have hlog4 : log ((m ^ 4 : ℕ) : ℝ) = 4 * log m := by
    push_cast; rw [Real.log_pow]; norm_num
  have hlogm : log (m : ℝ) ≤ m := by linarith [Real.log_le_sub_one_of_pos hm0]
  have hlog1 : log (((m ^ 4 : ℕ) : ℝ) + 1) ≤ log 2 + 4 * log m := by
    rw [← hlog4, ← Real.log_mul (by norm_num) (by positivity)]
    apply Real.log_le_log (by positivity)
    have : (1 : ℝ) ≤ ((m ^ 4 : ℕ) : ℝ) := by
      have : 1 ≤ m ^ 4 := Nat.one_le_pow _ _ (by omega)
      exact_mod_cast this
    linarith
  rw [hsq, hlog4] at h
  have hl2 := Real.log_two_gt_d9
  have hl2' := Real.log_two_lt_d9
  have hlogm0 : 0 ≤ log (m : ℝ) := Real.log_nonneg (by linarith)
  have key : 2 * (m : ℝ) ^ 2 * (4 * log m) ≤ 8 * (m : ℝ) ^ 3 := by
    have : (m : ℝ) ^ 2 * log m ≤ (m : ℝ) ^ 2 * m := mul_le_mul_of_nonneg_left hlogm (by positivity)
    nlinarith
  have hpoly : 8 * (m : ℝ) ^ 3 + (1 + 4 * m) ≤ 0.19 * (m : ℝ) ^ 4 := by
    have h3 : (0 : ℝ) ≤ (m : ℝ) ^ 3 := by positivity
    nlinarith
  have : ((m ^ 4 : ℕ) : ℝ) = (m : ℝ) ^ 4 := by push_cast; ring
  rw [this] at h hlog1 ⊢
  have hm4 : (0 : ℝ) ≤ (m : ℝ) ^ 4 := by positivity
  have hmul : (m : ℝ) ^ 4 * 0.6931471803 ≤ (m : ℝ) ^ 4 * log 2 :=
    mul_le_mul_of_nonneg_left hl2.le hm4
  linarith

theorem exists_good (ε : ℝ) (hε : 0 < ε) : ∃ y : ℕ, 16 ≤ primorial y ∧
    1 - ε ≤ (Nat.primeCounting y : ℝ) *
      (log (log (2 * primorial y : ℝ)) / log (2 * primorial y : ℝ)) := by
  obtain ⟨m, hm50, hlogm⟩ : ∃ m : ℕ, 50 ≤ m ∧ 1 / ε ≤ log (m : ℝ) := by
    refine ⟨⌈exp (1 / ε)⌉₊ + 50, by omega, ?_⟩
    have h1 : exp (1 / ε) ≤ ((⌈exp (1 / ε)⌉₊ + 50 : ℕ) : ℝ) := by
      have := Nat.le_ceil (exp (1 / ε))
      push_cast
      linarith
    calc 1 / ε = log (exp (1 / ε)) := (Real.log_exp _).symm
      _ ≤ _ := Real.log_le_log (Real.exp_pos _) h1
  obtain ⟨y, hydef⟩ : ∃ y : ℕ, y = m ^ 4 := ⟨_, rfl⟩
  have hy16 : 16 ≤ y := by
    have : 50 ≤ m ^ 4 := le_trans hm50 (Nat.le_self_pow (by norm_num) m)
    omega
  have hP16 : 16 ≤ primorial y := le_trans hy16 le_primorial_self
  refine ⟨y, hP16, ?_⟩
  have hTP : Chebyshev.theta (y : ℝ) = log (primorial y : ℝ) := by
    rw [Chebyshev.theta_eq_log_primorial, Nat.floor_natCast]
  have hThalf : (y : ℝ) / 2 ≤ Chebyshev.theta (y : ℝ) := by
    rw [hydef]; exact theta_half m hm50
  have hTle : Chebyshev.theta (y : ℝ) ≤ (Nat.primeCounting y : ℝ) * log y :=
    Chebyshev.theta_le_pi_mul_log y
  obtain ⟨P, hPdef⟩ : ∃ P : ℕ, P = primorial y := ⟨_, rfl⟩
  rw [← hPdef] at hP16 hTP ⊢
  obtain ⟨T, hTdef⟩ : ∃ T : ℝ, T = Chebyshev.theta (y : ℝ) := ⟨_, rfl⟩
  rw [← hTdef] at hThalf hTle hTP
  have hPR : (16 : ℝ) ≤ P := by exact_mod_cast hP16
  have hP0 : (0 : ℝ) < P := by linarith
  have hL : log (2 * P : ℝ) = log 2 + T := by
    rw [hTP, Real.log_mul (by norm_num) hP0.ne']
  have hyR : (0 : ℝ) < y := by exact_mod_cast (by omega : 0 < y)
  have hTpos : 0 < T := by linarith
  have hlogy0 : 0 < log (y : ℝ) := Real.log_pos (by exact_mod_cast (by omega : 1 < y))
  have hπpos : (0 : ℝ) < Nat.primeCounting y := by
    by_contra hneg
    have : (Nat.primeCounting y : ℝ) = 0 := le_antisymm (not_lt.1 hneg) (Nat.cast_nonneg _)
    rw [this, zero_mul] at hTle
    linarith
  have hπ1 : (1 : ℝ) ≤ Nat.primeCounting y := by
    have : 0 < Nat.primeCounting y := by exact_mod_cast hπpos
    exact_mod_cast this
  obtain ⟨L, hLdef⟩ : ∃ L : ℝ, L = log (2 * P : ℝ) := ⟨_, rfl⟩
  rw [← hLdef] at hL ⊢
  have hl2 := Real.log_two_gt_d9
  have hl2' := Real.log_two_lt_d9
  have hLpos : 0 < L := by rw [hL]; linarith
  have hLle : L ≤ (Nat.primeCounting y : ℝ) * (log y + 1) := by rw [hL]; nlinarith
  have hlogL : log (y : ℝ) - log 2 ≤ log L := by
    rw [← Real.log_div hyR.ne' (by norm_num)]
    apply Real.log_le_log (by linarith)
    rw [hL]; linarith
  -- log y is large
  have hlogy : log (y : ℝ) = 4 * log (m : ℝ) := by
    rw [hydef]; push_cast; rw [Real.log_pow]; norm_num
  have hεlogy : 4 ≤ ε * log (y : ℝ) := by
    rw [hlogy]
    have : ε * (1 / ε) = 1 := by field_simp
    nlinarith
  rw [mul_div_assoc', le_div_iff₀ hLpos]
  rcases le_or_gt ε 1 with hε1 | hε1
  · -- (1 - ε) L ≤ (1 - ε) π (log y + 1) ≤ π (log y - log 2) ≤ π log L
    have h1 : (1 - ε) * L ≤ (1 - ε) * ((Nat.primeCounting y : ℝ) * (log y + 1)) :=
      mul_le_mul_of_nonneg_left hLle (by linarith)
    have h2 : (Nat.primeCounting y : ℝ) * (log y - log 2) ≤ (Nat.primeCounting y : ℝ) * log L :=
      mul_le_mul_of_nonneg_left hlogL hπpos.le
    nlinarith
  · have hlogL0 : 0 ≤ log L := by
      have : log 2 ≤ log (y : ℝ) :=
        Real.log_le_log (by norm_num) (by exact_mod_cast (by omega : 2 ≤ y))
      linarith
    have : 0 ≤ (Nat.primeCounting y : ℝ) * log L := mul_nonneg hπpos.le hlogL0
    nlinarith


/--
It is easy to prove that $F(n)\geq 1-o(1)$.
-/
theorem erdos_1203.variants.lower_bound :
    ∀ ε > 0, ∀ᶠ n in atTop, F n ≥ 1 - ε := by
  intro ε hε
  obtain ⟨y, hP, hgood⟩ := exists_good ε hε
  refine Filter.Eventually.of_forall (fun n => ?_)
  obtain ⟨k, hk⟩ := term_ge n y hP
  have hle : term n k ≤ F n := le_ciSup (bddAbove_term n) k
  linarith

end Erdos1203
