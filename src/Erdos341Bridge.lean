/-
Copyright 2026 — bridge file authored for the erdos-341-replay project (DerFredy).
Bridge code is Apache 2.0; the vendored formalization is Apache 2.0 by its authors;
the FC statement is Apache 2.0 by the Formal Conjectures authors. See NOTICE.
-/
import ErdosProblems.Erdos341
import FC341

/-!
# Erdős Problem 341 — bridge from the plby formalization to the FC statement

This file proves the Formal Conjectures MAIN statement of Erdős Problem 341
(restated word-for-word; see `FC341.lean` and `reference/FC341_snapshot.lean`)
from `Erdos341.not_erdos_341`, the main theorem of

* plby/lean-proofs (commit `8822f7ddef30fadbd92e1c6ab4ed897af356af5e`,
  `src/latest/ErdosProblems/Erdos341.lean` + `Erdos341/{Shield,Proof}.lean`,
  Apache 2.0; informal authors Zhiheng Li + GPT-5.6 Sol per the source claim;
  formal authors Aristotle / Boris Alexeev), vendored verbatim under `src/`.

The bridge is a statement-level translation, fully checked by the kernel:

* the plby counterexample exhibits a concrete sequence `a` (the greedy
  extension of the 21-element seed) with the greedy rule stated as
  "non-sum at `a (n+1)` plus every strict between-value is a sum", for all
  `n ≥ k`, and aperiodicity as `¬ ∃ N p, 0 < p ∧ ∀ n ≥ N, gap (n+p) = gap n`
  with natural-valued gaps;
* the FC statement negates the universal claim over ALL sequences with the
  greedy rule phrased filter-eventually as `IsLeast {x | a n < x ∧ x ∉ sums} (a (n+1))`
  and periodicity over integer-valued gaps;
* `IsLeast` unfolds to membership (strictMono gives `a n < a (n+1)`; the
  non-sum half gives set membership) plus minimality (a smaller set member
  would be a strict between-value, hence a sum by the second half of the
  plby rule — contradiction);
* equality of integer casts of gaps transfers to equality of natural gaps by
  `exact_mod_cast` (subtrahends are ≤ minuends because `a` is strictly
  increasing), so the FC periodicity conclusion contradicts the plby
  aperiodicity hypothesis directly.

Every FC hypothesis is discharged from a plby hypothesis; nothing is lost.
All mathematical credit stays with Z. Li (+ GPT-5.6 Sol, proof), plby/lean-proofs
(formalization) and the Formal Conjectures authors (statement).
-/

open Filter

namespace Erdos341Bridge

/-- Filter-eventual form of the plby greedy rule: from some index on, `a (n+1)`
is the `IsLeast` element of the set of strict upper bounds of `a n` that avoid
the pairwise sums of the first `n+1` terms. -/
theorem isLeast_greedy_eventually
    (a : ℕ → ℕ) (hmono : StrictMono a)
    (hgreedy : ∃ k : ℕ, ∀ n : ℕ, k ≤ n →
      (¬ ∃ i ≤ n, ∃ j ≤ n, a i + a j = a (n + 1)) ∧
        ∀ t : ℕ, a n < t → t < a (n + 1) → ∃ i ≤ n, ∃ j ≤ n, a i + a j = t) :
    ∀ᶠ n in atTop,
      IsLeast { x | a n < x ∧ x ∉ { y | ∃ i ≤ n, ∃ j ≤ n, a i + a j = y } }
        (a (n + 1)) := by
  obtain ⟨k, hk⟩ := hgreedy
  filter_upwards [eventually_ge_atTop k] with n hn
  have hns : ¬ ∃ i ≤ n, ∃ j ≤ n, a i + a j = a (n + 1) := (hk n hn).1
  have hlt : ∀ t : ℕ, a n < t → t < a (n + 1) →
      ∃ i ≤ n, ∃ j ≤ n, a i + a j = t := (hk n hn).2
  refine ⟨⟨hmono (Nat.lt_succ_self n), hns⟩, ?_⟩
  intro y hy
  obtain ⟨hyn, hy2⟩ := hy
  rcases lt_or_ge y (a (n + 1)) with hya | hya
  · exfalso
    exact hy2 (hlt y hyn hya)
  · exact hya

/-- The FC main statement of Erdős Problem 341 (word-for-word upstream, see
`FC341.lean`): NOT every strictly-increasing positive greedy-rule sequence has
eventually periodic differences.  Proved from the plby counterexample. -/
theorem fc_erdos_341 :
    ¬ ∀ (a : ℕ → ℕ), StrictMono a → 0 < a 0 →
      (∀ᶠ n in atTop,
        IsLeast { x | a n < x ∧ x ∉ { a i + a j | (i ≤ n) (j ≤ n) } } (a (n + 1))) →
      let d := fun i ↦ (a (i + 1) : ℤ) - a i
      ∃ p > 0, ∀ᶠ m in atTop, d (m + p) = d m := by
  intro h
  obtain ⟨a, hmono, hpos, hgreedy, haper⟩ := Erdos341.not_erdos_341
  have hev : ∀ᶠ n in atTop,
      IsLeast { x | a n < x ∧ x ∉ { a i + a j | (i ≤ n) (j ≤ n) } } (a (n + 1)) := by
    refine isLeast_greedy_eventually a hmono ?_
    exact hgreedy
  obtain ⟨p, hp, hper⟩ := h a hmono (hpos 0) hev
  obtain ⟨M, hM⟩ := eventually_atTop.mp hper
  exact haper ⟨M, p, hp, fun m hm => by
    refine Int.ofNat_inj.mp ?_
    have s1 : a (m + p) ≤ a (m + p + 1) := le_of_lt (hmono (Nat.lt_succ_self (m + p)))
    have s2 : a m ≤ a (m + 1) := le_of_lt (hmono (Nat.lt_succ_self m))
    rw [Nat.cast_sub s1, Nat.cast_sub s2]
    have h0 := hM m hm
    push_cast at h0
    exact h0⟩

-- Build-time axiom gate: the build FAILS if `sorryAx` ever enters the list.
/-- info: 'Erdos341Bridge.fc_erdos_341' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Erdos341Bridge.fc_erdos_341

end Erdos341Bridge
