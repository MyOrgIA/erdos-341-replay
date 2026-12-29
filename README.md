# erdos-341-replay — Erdős Problem #341 in Lean 4.33.0

Machine-checked Lean 4 replay + bridge for **Erdős Problem #341**
(https://erdosproblemaday.com/problem/341, original at
https://www.erdosproblems.com/341): the greedy extension of the seed
{1,2,3,5,7,13,22,27,28,32,36,40,47,48,52,63,71,77,81,89,97} has differences
that are **not** eventually periodic — a counterexample to "the differences
are eventually periodic".

## What this package contains

- `src/ErdosProblems/Erdos341.lean`, `src/ErdosProblems/Erdos341/Proof.lean`,
  `src/ErdosProblems/Erdos341/Shield.lean` — the plby/lean-proofs
  formalization, **vendored verbatim** from commit `8822f7ddef30fadbd92e1c6ab4ed897af356af5e`
  (md5: hub `ffc1fee987ba6a2846da5bc956983b2c`, Proof
  `28221294f83f8f49dd8d1891536a99b4`, Shield `76819d4a44069f531d5fb0f3e336c409`).
  Upstream declares Lean v4.33.0 + mathlib v4.33.0, matching this package's
  toolchain exactly; no adaptation was needed.
- `src/FC341.lean` — documentation of the Formal Conjectures statement
  (word-for-word snapshot in `reference/FC341_snapshot.lean`; upstream `main`
  carries the theorem with `sorry` and points at the plby proof via its
  `formal_proof` attribute).
- `src/Erdos341Bridge.lean` — my contribution: `Erdos341Bridge.fc_erdos_341`,
  a kernel-checked translation proving **exactly the FC statement** from
  `Erdos341.not_erdos_341` (the plby main theorem).  The translation covers:
  the pointwise greedy rule ↔ `IsLeast` filter form (`a ∈ s ∧ a ∈ lowerBounds s`),
  and integer-gap periodicity ↔ natural-gap periodicity via cast injectivity.
- `controls/Control{1..4}.lean` — negative controls: four altered targets
  (negation dropped; positivity moved; ℕ instead of ℤ gaps; greedy rule at
  every n instead of eventually).  All four MUST fail to compile against
  `fc_erdos_341` with a type mismatch, proving the bridge is locked to the
  exact FC statement.
- `audit_341.lean` — axiom audit entry point.

## Reproduce

```
lake build
lean --run audit_341.lean   # or with LEAN_PATH per bridge_check.sh
```

Expected axioms for `Erdos341Bridge.fc_erdos_341`, `Erdos341.not_erdos_341`
and `Erdos341.erdos_341_negative`: `[propext, Classical.choice, Quot.sound]`
(no `sorryAx`).

## Provenance

Counterexample (informal): Zhiheng Li with GPT-5.6 Sol (Li26).
Formalization: plby/lean-proofs (Aristotle / Boris Alexeev), Apache 2.0.
Statement: google-deepmind/formal-conjectures, Apache 2.0.
Bridge + packaging: DerFredy, 2026-12-29.  See NOTICE.
