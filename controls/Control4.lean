import Erdos341Bridge

namespace Control4

-- ALTERED TARGET 4 (the greedy rule required at EVERY n instead of
-- filter-eventually — a stronger hypothesis, hence a different, weaker claim
-- inside the negation).  The direct assignment below MUST fail with a type
-- mismatch.
theorem control :
    ¬ ∀ (a : ℕ → ℕ), StrictMono a → 0 < a 0 →
      (∀ n,
        IsLeast { x | a n < x ∧ x ∉ { a i + a j | (i ≤ n) (j ≤ n) } } (a (n + 1))) →
      let d := fun i ↦ (a (i + 1) : ℤ) - a i
      ∃ p > 0, ∀ᶠ m in Filter.atTop, d (m + p) = d m :=
  Erdos341Bridge.fc_erdos_341

end Control4
