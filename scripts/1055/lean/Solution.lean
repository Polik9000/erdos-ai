import Mathlib

namespace Erdos1055

def IsOfClass : ℕ+ → ℕ → Prop := fun r ↦
  PNat.caseStrongInductionOn (p := fun (_ : ℕ+) ↦ ℕ → Prop) r
    (fun p ↦ (p + 1).primeFactors ⊆ {2, 3})
    (fun n H p ↦
      (∀ (m : ℕ+) (hm : m ≤ n), ¬ H m hm p) ∧
      (∀ r ∈ (p + 1).primeFactors,
        ∃ (m : ℕ+) (hm : m ≤ n), H m hm r) ∧
      (∃ r ∈ (p + 1).primeFactors,
        ∀ (m : ℕ+) (hm : m ≤ n), H m hm r → m = n))

theorem isOfClass_one (p : ℕ) : IsOfClass 1 p ↔ (p + 1).primeFactors ⊆ {2, 3} := by
  unfold IsOfClass PNat.caseStrongInductionOn
  rw [PNat.strongInductionOn]
  exact Iff.rfl

theorem isOfClass_succ (n : ℕ+) (p : ℕ) : IsOfClass (n + 1) p ↔
    ((∀ m : ℕ+, m ≤ n → ¬ IsOfClass m p) ∧
      (∀ r ∈ (p + 1).primeFactors, ∃ (m : ℕ+) (_ : m ≤ n), IsOfClass m r) ∧
      (∃ r ∈ (p + 1).primeFactors, ∀ m : ℕ+, m ≤ n → IsOfClass m r → m = n)) := by
  obtain ⟨k, hk⟩ := n
  obtain _ | k := k
  · exact absurd hk (lt_irrefl 0)
  conv_lhs => unfold IsOfClass PNat.caseStrongInductionOn; rw [PNat.strongInductionOn]
  exact Iff.rfl


/-! ## Uniqueness of the class -/

theorem not_isOfClass_of_lt {a b : ℕ+} {p : ℕ} (hb : IsOfClass b p) (h : a < b) :
    ¬ IsOfClass a p := by
  have hb1 : b ≠ 1 := by
    rintro rfl
    exact absurd h (not_lt_of_ge (PNat.one_le a))
  obtain ⟨b', rfl⟩ := PNat.exists_eq_succ_of_ne_one hb1
  exact ((isOfClass_succ b' p).1 hb).1 a (PNat.lt_add_one_iff.1 h)

theorem isOfClass_unique {a b : ℕ+} {p : ℕ} (ha : IsOfClass a p) (hb : IsOfClass b p) :
    a = b := by
  rcases lt_trichotomy a b with h | h | h
  · exact absurd ha (not_isOfClass_of_lt hb h)
  · exact h
  · exact absurd hb (not_isOfClass_of_lt ha h)

/-! ## Every prime has a class -/

open Classical in
/-- The class of `q` (junk value `1` if `q` has no class). -/
noncomputable def clsOf (q : ℕ) : ℕ+ := if h : ∃ r, IsOfClass r q then h.choose else 1

theorem clsOf_spec {q : ℕ} (h : ∃ r, IsOfClass r q) : IsOfClass (clsOf q) q := by
  unfold clsOf
  rw [dif_pos h]
  exact h.choose_spec

theorem one_ne_succ (c : ℕ+) : (c + 1 : ℕ+) ≠ 1 := by
  intro e
  have := congrArg PNat.val e
  rw [PNat.add_coe, PNat.one_coe] at this
  exact c.ne_zero (by omega)

/-- If `p` is prime and `p + 1` is not `3`-smooth, every prime factor of `p + 1` is `< p`. -/
theorem primeFactor_lt {p q : ℕ} (hp : p.Prime) (hq : q ∈ (p + 1).primeFactors)
    (hs : ¬ (p + 1).primeFactors ⊆ {2, 3}) : q < p := by
  have hqd : q ∣ p + 1 := Nat.dvd_of_mem_primeFactors hq
  have hqp : q.Prime := Nat.prime_of_mem_primeFactors hq
  have hle : q ≤ p + 1 := Nat.le_of_dvd (by omega) hqd
  have hne : q ≠ p := by
    rintro rfl
    have : q ∣ 1 := (Nat.dvd_add_right (dvd_refl q)).1 hqd
    exact hqp.one_lt.ne' (Nat.dvd_one.1 this)
  have hne' : q ≠ p + 1 := by
    rintro rfl
    rcases hp.eq_two_or_odd with h2 | hodd
    · subst h2
      apply hs
      rw [show (2 + 1 : ℕ) = 3 from rfl, Nat.Prime.primeFactors Nat.prime_three]
      simp
    · have h2 : 2 ∣ p + 1 := by omega
      have := (hqp.eq_one_or_self_of_dvd 2 h2).resolve_left (by norm_num)
      have : p = 1 := by omega
      exact hp.one_lt.ne' this
  omega

theorem exists_class : ∀ p : ℕ, p.Prime → ∃ r, IsOfClass r p := by
  intro p
  induction p using Nat.strong_induction_on with
  | _ p ih =>
  intro hp
  by_cases hs : (p + 1).primeFactors ⊆ {2, 3}
  · exact ⟨1, (isOfClass_one p).2 hs⟩
  have hcls : ∀ q ∈ (p + 1).primeFactors, IsOfClass (clsOf q) q := fun q hq =>
    clsOf_spec (ih q (primeFactor_lt hp hq hs) (Nat.prime_of_mem_primeFactors hq))
  have hne : (p + 1).primeFactors.Nonempty :=
    Nat.nonempty_primeFactors.2 (by have := hp.one_lt; omega)
  set M := (p + 1).primeFactors.sup' hne clsOf with hM
  refine ⟨M + 1, (isOfClass_succ M p).2 ⟨?_, ?_, ?_⟩⟩
  · intro m hm hmp
    by_cases h1 : m = 1
    · subst h1
      exact hs ((isOfClass_one p).1 hmp)
    obtain ⟨m', rfl⟩ := PNat.exists_eq_succ_of_ne_one h1
    obtain ⟨_, h2, _⟩ := (isOfClass_succ m' p).1 hmp
    have hMm : M ≤ m' := Finset.sup'_le hne _ fun q hq => by
      obtain ⟨j, hj, hjq⟩ := h2 q hq
      rw [isOfClass_unique (hcls q hq) hjq]
      exact hj
    exact absurd (hm.trans hMm) (not_le.2 (PNat.lt_add_one_iff.2 le_rfl))
  · intro q hq
    exact ⟨clsOf q, Finset.le_sup' clsOf hq, hcls q hq⟩
  · obtain ⟨q, hq, hqM⟩ := Finset.exists_mem_eq_sup' hne clsOf
    refine ⟨q, hq, fun m _ hmq => ?_⟩
    rw [← isOfClass_unique (hcls q hq) hmq, ← hqM]

/-! ## Classes are unbounded (Dirichlet) -/

/-- A prime factor `q ∉ {2,3}` of `p + 1` has a strictly smaller class than `p`. -/
theorem class_lt {p q : ℕ} {c d : ℕ+} (hc : IsOfClass c p) (hq : q ∈ (p + 1).primeFactors)
    (h2 : q ≠ 2) (h3 : q ≠ 3) (hd : IsOfClass d q) : d < c := by
  by_cases h1 : c = 1
  · subst h1
    have := (isOfClass_one p).1 hc hq
    simp only [Finset.mem_insert, Finset.mem_singleton] at this
    tauto
  obtain ⟨c', rfl⟩ := PNat.exists_eq_succ_of_ne_one h1
  obtain ⟨_, h2', _⟩ := (isOfClass_succ c' p).1 hc
  obtain ⟨j, hj, hjq⟩ := h2' q hq
  rw [isOfClass_unique hd hjq]
  exact PNat.lt_add_one_iff.2 hj

theorem five_class_one : IsOfClass 1 5 := by
  rw [isOfClass_one]
  intro q hq
  have hqd : q ∣ 6 := Nat.dvd_of_mem_primeFactors hq
  have hqp : q.Prime := Nat.prime_of_mem_primeFactors hq
  have : q ≤ 6 := Nat.le_of_dvd (by norm_num) hqd
  interval_cases q <;> first | (simp; done) | (exfalso; omega) | (norm_num at hqp)

theorem exists_ge (R : ℕ+) : ∃ p, p.Prime ∧ 5 ≤ p ∧ ∃ c, R ≤ c ∧ IsOfClass c p := by
  induction R using PNat.recOn with
  | one => exact ⟨5, by norm_num, le_rfl, 1, le_rfl, five_class_one⟩
  | succ R ih =>
    obtain ⟨p, hp, h5, c, hRc, hc⟩ := ih
    obtain ⟨p', hp'gt, hp', hmod⟩ :=
      Nat.forall_exists_prime_gt_and_zmodEq p (q := p) (a := -1) (by omega)
        (isCoprime_one_left.neg_left)
    have hdvd : p ∣ p' + 1 := by
      have h := hmod.symm.dvd
      have h' : (p : ℤ) ∣ (p' + 1 : ℕ) := by push_cast; simpa using h
      exact Int.natCast_dvd_natCast.1 h'
    have hmem : p ∈ (p' + 1).primeFactors := Nat.mem_primeFactors.2 ⟨hp, hdvd, by omega⟩
    obtain ⟨c', hc'⟩ := exists_class p' hp'
    have hlt : c < c' := class_lt hc' hmem (by omega) (by omega) hc
    exact ⟨p', hp', by omega, c', PNat.add_one_le_iff.2 (lt_of_le_of_lt hRc hlt), hc'⟩

/-! ## The least prime of class `≥ r` has class exactly `r` -/

/-- Formal Conjectures `Erdos1055.exists_p` (category `textbook`). -/
theorem exists_p (r : ℕ+) : ∃ p, p.Prime ∧ IsOfClass r p := by
  classical
  have hex : ∃ p, p.Prime ∧ ∃ c, r ≤ c ∧ IsOfClass c p := by
    obtain ⟨p, hp, -, h⟩ := exists_ge r
    exact ⟨p, hp, h⟩
  obtain ⟨hp0, c0, hrc, hc0⟩ := Nat.find_spec hex
  refine ⟨Nat.find hex, hp0, ?_⟩
  rcases eq_or_lt_of_le hrc with h | h
  · subst h
    exact hc0
  exfalso
  have hc1 : c0 ≠ 1 := by
    rintro rfl
    exact absurd h (not_lt_of_ge (PNat.one_le r))
  obtain ⟨c', rfl⟩ := PNat.exists_eq_succ_of_ne_one hc1
  obtain ⟨_, h2, q, hq, h3⟩ := (isOfClass_succ c' _).1 hc0
  obtain ⟨j, hj, hjq⟩ := h2 q hq
  have hjc : j = c' := h3 j hj hjq
  have hs : ¬ (Nat.find hex + 1).primeFactors ⊆ {2, 3} := fun hs =>
    one_ne_succ c' (isOfClass_unique hc0 ((isOfClass_one _).2 hs))
  have hqlt := primeFactor_lt hp0 hq hs
  refine Nat.find_min hex hqlt ⟨Nat.prime_of_mem_primeFactors hq, j, ?_, hjq⟩
  rw [hjc]
  exact PNat.lt_add_one_iff.1 h

end Erdos1055
