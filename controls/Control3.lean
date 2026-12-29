import Erdos341Bridge

namespace Control3

-- ALTERED TARGET 3 (the gap family taken over ℕ instead of ℤ — dropping the
-- `: ℤ` coercion; truncated-subtraction gaps, a different proposition).  The
-- direct assignment below MUST fail with a type mismatch.
theorem control :
    ¬ ∀ (a : ℕ → ℕ), StrictMono a → 0 < a 0 →
      (∀ᶠ n in Filter.atTop,
        IsLeast { x | a n < x ∧ x ∉ { a i + a j | (i ≤ n) (j ≤ n) } } (a (n + 1))) →
      let d := fun i ↦ a (i + 1) - a i
      ∃ p > 0, ∀ᶠ m in Filter.atTop, d (m + p) = d m :=
  Erdos341Bridge.fc_erdos_341

end Control3
