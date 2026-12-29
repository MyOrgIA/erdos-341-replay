import Erdos341Bridge

namespace Control2

-- ALTERED TARGET 2 (positivity hypothesis moved from `0 < a 0` to `0 < a 5` —
-- a different proposition).  The direct assignment below MUST fail with a
-- type mismatch.
theorem control :
    ¬ ∀ (a : ℕ → ℕ), StrictMono a → 0 < a 5 →
      (∀ᶠ n in Filter.atTop,
        IsLeast { x | a n < x ∧ x ∉ { a i + a j | (i ≤ n) (j ≤ n) } } (a (n + 1))) →
      let d := fun i ↦ (a (i + 1) : ℤ) - a i
      ∃ p > 0, ∀ᶠ m in Filter.atTop, d (m + p) = d m :=
  Erdos341Bridge.fc_erdos_341

end Control2
