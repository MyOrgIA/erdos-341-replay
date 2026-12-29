import Lake
open Lake DSL

package «erdos-341-replay» where
  leanOptions := #[
    ⟨`pp.unicode.fun, true⟩,
    ⟨`relaxedAutoImplicit, false⟩,
    ⟨`weak.linter.mathlibStandardSet, true⟩,
    ⟨`maxSynthPendingDepth, 3⟩
  ]

require mathlib from git
  "https://github.com/leanprover-community/mathlib4.git" @ "v4.33.0"

@[default_target]
lean_lib Erdos341Replay where
  srcDir := "src"
  globs := #[.one `FC341, .one `Erdos341Bridge,
              .submodules `ErdosProblems]
