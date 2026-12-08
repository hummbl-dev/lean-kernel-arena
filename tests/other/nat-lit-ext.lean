-- Extended kernel Nat-literal reduction tests (`reduce_nat` in type_checker.cpp).
-- Exercises total division/modulo by zero, multi-limb (> 2^64) arithmetic,
-- `Nat.gcd`, `Nat.pow` edge cases, bitwise ops, `Nat.succ` carry across u64::MAX,
-- and `is_nat_lit_ext` mixing the `Nat.zero` constructor with literal operands.
-- Numerals are large enough that unfolding to `Nat.succ` chains is impractical.

-- Division by zero (both `.lit 0` and `Nat.zero` constructor) + > 2^64 quotient
theorem natDivZero :
    Nat.div (nat_lit 12345678901234567890123456789) (nat_lit 0) = nat_lit 0 :=
  rfl

theorem natDivNatZero :
    Nat.div (nat_lit 12345678901234567890123456789) Nat.zero = nat_lit 0 :=
  rfl

theorem natDivBig :
    Nat.div (nat_lit 387381625547900583957) (nat_lit 18446744073709551617) = nat_lit 21 :=
  rfl

-- Modulo by zero (`Nat.mod a 0 = a`, NOT `0`) + > 2^64 remainder
theorem natModZero :
    Nat.mod (nat_lit 12345678901234567890123456789) (nat_lit 0) =
      nat_lit 12345678901234567890123456789 :=
  rfl

theorem natModNatZero :
    Nat.mod (nat_lit 12345678901234567890123456789) Nat.zero =
      nat_lit 12345678901234567890123456789 :=
  rfl

theorem natModBig :
    Nat.mod (nat_lit 387381625547900583999) (nat_lit 18446744073709551617) = nat_lit 42 :=
  rfl

-- `Nat.gcd` on multi-limb (> 2^64) multiples and zero boundaries
-- g = 2^64 + 1 = 18446744073709551617; 13*g = 239807672958224171021; 21*g = 387381625547900583957
theorem natGcdLarge :
    Nat.gcd (nat_lit 239807672958224171021) (nat_lit 387381625547900583957) =
      nat_lit 18446744073709551617 :=
  rfl

theorem natGcdZeroLeft :
    Nat.gcd (nat_lit 0) (nat_lit 18446744073709551617) = nat_lit 18446744073709551617 :=
  rfl

theorem natGcdZeroRight :
    Nat.gcd (nat_lit 18446744073709551617) Nat.zero = nat_lit 18446744073709551617 :=
  rfl

theorem natGcdZeroZero :
    Nat.gcd (nat_lit 0) (nat_lit 0) = nat_lit 0 :=
  rfl

-- `Nat.pow` boundary cases and multi-limb power
theorem natPowZeroZero :
    Nat.pow (nat_lit 0) (nat_lit 0) = nat_lit 1 :=
  rfl

set_option exponentiation.threshold 1000000 in
theorem natPowOneLarge :
    Nat.pow (nat_lit 1) (nat_lit 1000000) = nat_lit 1 :=
  rfl

set_option exponentiation.threshold 1000000 in
theorem natPowZeroLarge :
    Nat.pow (nat_lit 0) (nat_lit 1000000) = nat_lit 0 :=
  rfl

theorem natPowTwo100 :
    Nat.pow (nat_lit 2) (nat_lit 100) = nat_lit 1267650600228229401496703205376 :=
  rfl

-- Multi-limb (> u64::MAX) succ carry, mul, beq, and bitwise ops
theorem natSuccCarryU64 :
    Nat.succ (nat_lit 18446744073709551615) = nat_lit 18446744073709551616 :=
  rfl

theorem natMulBig :
    Nat.mul (nat_lit 18446744073709551617) (nat_lit 18446744073709551619) =
      nat_lit 340282366920938463537161583726606417923 :=
  rfl

theorem natBeqBigTrue :
    Nat.beq (nat_lit 18446744073709551617) (nat_lit 18446744073709551617) = true :=
  rfl

-- Same low 64 bits (1), distinct high bits (2^64 + 1 vs 1)
theorem natBeqBigFalse :
    Nat.beq (nat_lit 18446744073709551617) (nat_lit 1) = false :=
  rfl

theorem natLandBig :
    Nat.land (nat_lit 18446744073709551617) (nat_lit 18446744073709551616) =
      nat_lit 18446744073709551616 :=
  rfl

theorem natLorBig :
    Nat.lor (nat_lit 18446744073709551616) (nat_lit 42) =
      nat_lit 18446744073709551658 :=
  rfl

theorem natXorBig :
    Nat.xor (nat_lit 18446744073709551617) (nat_lit 1) =
      nat_lit 18446744073709551616 :=
  rfl

-- `is_nat_lit_ext`: `Nat.zero` constructor triggers native `reduce_nat` alongside `.lit`
theorem natAddZeroCtor :
    Nat.add Nat.zero (nat_lit 18446744073709551616) = nat_lit 18446744073709551616 :=
  rfl

theorem natMulZeroCtor :
    Nat.mul (nat_lit 18446744073709551616) Nat.zero = nat_lit 0 :=
  rfl

theorem natSubZeroCtor :
    Nat.sub Nat.zero (nat_lit 18446744073709551616) = nat_lit 0 :=
  rfl

theorem natBleZeroCtor :
    Nat.ble Nat.zero (nat_lit 18446744073709551616) = true :=
  rfl
