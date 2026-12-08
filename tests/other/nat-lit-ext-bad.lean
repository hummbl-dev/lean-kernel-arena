import Lean
open Lean Elab Command

-- Reject counterparts for extended kernel Nat-literal reduction, injected with
-- `debug.skipKernelTC`. Each proof term is `Eq.refl lhs` (well-typed for
-- `lhs = lhs`), while the claimed RHS encodes a concrete checker bug class:
--   1. `natModZeroBad`: claims `Nat.mod a 0 = 0` (wrong; Lean defines `Nat.mod a 0 = a`).
--   2. `natGcdBad`: claims `Nat.gcd (13*(2^64+1)) (21*(2^64+1)) = 1` (wrong; true gcd
--      is `2^64+1`, while a u64-truncating checker reduces `gcd(13, 21) = 1`).
--   3. `natBeqTruncBad`: claims `Nat.beq (2^64+1) 1 = true` (wrong; identical low 64 bits).

run_cmd liftTermElabM do
  let a := mkNatLit 12345678901234567890123456789
  let lhsMod := mkApp2 (mkConst ``Nat.mod) a (mkNatLit 0)
  let declMod : Declaration := .thmDecl {
    name := `natModZeroBad
    levelParams := []
    type := mkApp3 (mkConst ``Eq [1]) (mkConst ``Nat) lhsMod (mkNatLit 0)
    value := mkApp2 (mkConst ``Eq.refl [1]) (mkConst ``Nat) lhsMod
  }

  let lhsGcd := mkApp2 (mkConst ``Nat.gcd)
    (mkNatLit 239807672958224171021)
    (mkNatLit 387381625547900583957)
  let declGcd : Declaration := .thmDecl {
    name := `natGcdBad
    levelParams := []
    type := mkApp3 (mkConst ``Eq [1]) (mkConst ``Nat) lhsGcd (mkNatLit 1)
    value := mkApp2 (mkConst ``Eq.refl [1]) (mkConst ``Nat) lhsGcd
  }

  let lhsBeq := mkApp2 (mkConst ``Nat.beq)
    (mkNatLit 18446744073709551617)
    (mkNatLit 1)
  let declBeq : Declaration := .thmDecl {
    name := `natBeqTruncBad
    levelParams := []
    type := mkApp3 (mkConst ``Eq [1]) (mkConst ``Bool) lhsBeq (mkConst ``Bool.true)
    value := mkApp2 (mkConst ``Eq.refl [1]) (mkConst ``Bool) lhsBeq
  }

  withOptions (debug.skipKernelTC.set · true) do
    addDecl declMod
    addDecl declGcd
    addDecl declBeq
