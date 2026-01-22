import Lake
open Lake DSL

package «lean4-sample» where
  version := v!"0.1.0"

lean_lib «Lean4Sample» where
  -- add library configuration options here

@[default_target]
lean_exe «lean4-sample» where
  root := `Main
