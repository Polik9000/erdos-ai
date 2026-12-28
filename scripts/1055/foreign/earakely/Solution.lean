import Mathlib
import Defs1055
import Erdos1055EA

-- Statement of Erdos1055.exists_p from Formal Conjectures, proved by the foreign theorem.
theorem Erdos1055.exists_p (r : ℕ+) : ∃ p, p.Prime ∧ Erdos1055.IsOfClass r p :=
  ErdosSwarm.Erdos1055.exists_prime_of_class r
