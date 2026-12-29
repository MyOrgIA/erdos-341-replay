import Erdos341Bridge

namespace Control1

-- ALTERED TARGET 1 (the problem statement claimed POSITIVE: every greedy
-- sequence is eventually periodic — i.e. the negation dropped).  The direct
-- assignment below MUST fail with a type mismatch.
theorem control :
    ∀ (a : ℕ → ℕ), StrictMono a → 0 < a 0 →
      (∀ᶠ n in Filter.atTop,
        IsLeast { x | a n < x ∧ x ∉ { a i + a j | (i ≤ n) (j ≤ n) } } (a (n + 1))) →
      let d := fun i ↦ (a (i + 1) : ℤ) - a i
      ∃ p > 0, ∀ᶠ m in Filter.atTop, d (m + p) = d m :=
  Erdos341Bridge.fc_erdos_341

end Control1
