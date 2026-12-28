import Mathlib

-- Statement copied from Formal Conjectures (google-deepmind/formal-conjectures @ 017f9f77ee75),
-- FormalConjectures/ErdosProblems/1055.lean; only the import and the attribute line changed.

namespace Erdos1055

/-- A prime $p$ is in class $1$ if the only prime divisors of $p+1$ are
$2$ or $3$. In general, a prime $p$ is in class $r$ if every prime factor
of $p+1$ is in some class $\leq r-1$, with equality for at least one prime factor.

The classes partition the primes, so `IsOfClass r p` says that $p$ is in class
*exactly* $r$: the first conjunct of the successor case rules out every class
$\leq r - 1$ for $p$ itself. Without it `IsOfClass 2` would also hold of every
prime of class $1$, because at $r = 2$ the "with equality" clause quantifies over
the single value $m = 1$ and so says nothing. -/
def IsOfClass : ℕ+ → ℕ → Prop := fun r ↦
  PNat.caseStrongInductionOn (p := fun (_ : ℕ+) ↦ ℕ → Prop) r
    (fun p ↦ (p + 1).primeFactors ⊆ {2, 3})
    (fun n H p ↦
      (∀ (m : ℕ+) (hm : m ≤ n), ¬ H m hm p) ∧
      (∀ r ∈ (p + 1).primeFactors,
        ∃ (m : ℕ+) (hm : m ≤ n), H m hm r) ∧
      (∃ r ∈ (p + 1).primeFactors,
        ∀ (m : ℕ+) (hm : m ≤ n), H m hm r → m = n))

/-- A prime $p$ is in class $1$ if the only prime divisors of $p+1$ are
$2$ or $3$. In general, a prime $p$ is in class $r$ if every prime factor
of $p+1$ is in some class $\leq r-1$, with equality for at least one prime factor.
Show that for each $r$ there exists a prime $p$ of class $r$. -/
theorem exists_p (r : ℕ+) : ∃ p, p.Prime ∧ IsOfClass r p := by
  sorry

end Erdos1055
