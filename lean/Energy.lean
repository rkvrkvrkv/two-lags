/-
  Finite arithmetic in the energy-eight argument of Two-Lags.tex.
  Lean 4.19.0. Only the core library Init is imported.
-/
import Init

namespace EnergyEight

/-- Greatest simultaneous divisor found by scanning n,n−1,…,1. -/
def gcdThrough (a b : Nat) : Nat → Nat
  | 0 => 0
  | n+1 => if a % (n+1) = 0 ∧ b % (n+1) = 0 then n+1 else gcdThrough a b n

/-- Only used for 1 ≤ a < b. Any common divisor then lies in [1,a]. -/
def gcd (a b : Nat) := gcdThrough a b a

/-- A second characterization via literal factors and multiplication. -/
abbrev NoDivisor (a b : Nat) : Prop :=
  ∀ d : Fin 14, 2 ≤ d.val →
  (∀ i : Fin 14, a ≠ d.val * i.val) ∨ (∀ j : Fin 14, b ≠ d.val * j.val)

set_option maxHeartbeats 4000000 in
set_option maxRecDepth 8192 in
private theorem gcdCrosscheck : ∀ a b : Fin 14, 1 ≤ a.val → a.val < b.val →
    (gcd a.val b.val = 1 ↔ NoDivisor a.val b.val) := by decide

private theorem factorBounds {a d i : Nat} (ha : 1 ≤ a)
    (hi : a = d * i) : d ≤ a ∧ i ≤ a := by
  have hd : 0 < d := by
    cases d with
    | zero => exact False.elim ((Nat.ne_of_gt ha) (hi.trans (Nat.zero_mul i)))
    | succ k => exact Nat.succ_pos k
  have hp : 0 < i := by
    cases i with
    | zero => exact False.elim ((Nat.ne_of_gt ha) (hi.trans (Nat.mul_zero d)))
    | succ k => exact Nat.succ_pos k
  exact ⟨hi.symm ▸ Nat.le_mul_of_pos_right d hp, hi.symm ▸ Nat.le_mul_of_pos_left i hd⟩

/-- On the required domain, the local gcd test is exactly coprimality
    with respect to the ordinary, unbounded divisibility relation on Nat. -/
theorem gcdSpec {a b : Nat} (ha : 1 ≤ a) (hab : a < b) (hb : b ≤ 13) :
    gcd a b = 1 ↔ ∀ d : Nat, d ∣ a → d ∣ b → d ≤ 1 := by
  have ha' := Nat.le_trans (Nat.le_of_lt hab) hb
  have hb' := Nat.le_trans ha (Nat.le_of_lt hab)
  have hc : gcd a b = 1 ↔ NoDivisor a b :=
    gcdCrosscheck ⟨a,Nat.lt_succ_of_le ha'⟩ ⟨b,Nat.lt_succ_of_le hb⟩ ha hab
  constructor
  · intro hg d hda hdb
    obtain ⟨i,hi⟩ := hda
    obtain ⟨j,hj⟩ := hdb
    have da := factorBounds ha hi
    have db := factorBounds hb' hj
    apply Nat.le_of_not_lt
    intro hd
    have cases' := hc.mp hg ⟨d,Nat.lt_succ_of_le (Nat.le_trans da.1 ha')⟩ hd
    cases cases' with
    | inl h => exact h ⟨i,Nat.lt_succ_of_le (Nat.le_trans da.2 ha')⟩ hi
    | inr h => exact h ⟨j,Nat.lt_succ_of_le (Nat.le_trans db.2 hb)⟩ hj
  · intro cop
    apply hc.mpr
    intro d hd
    by_cases h : ∀ i : Fin 14, a ≠ d.val * i.val
    · exact Or.inl h
    · right
      intro j hj
      apply h
      intro i hi
      exact Nat.not_le_of_lt hd (cop d.val ⟨i.val,hi⟩ ⟨j.val,hj⟩)

/-- All four triples (a,b,nonnegative square root) in the table. -/
abbrev Table (a b c : Nat) : Prop :=
  (a = 4 ∧ b = 11 ∧ c = 13) ∨ (a = 5 ∧ b = 11 ∧ c = 14) ∨
  (a = 3 ∧ b = 13 ∧ c = 14) ∨ (a = 8 ∧ b = 13 ∧ c = 19)

/-- Even if both a and b are as large as 13, the root is at most 26. -/
theorem rootBound {a b c : Nat} (ha : a ≤ 13) (hb : b ≤ 13)
    (hc : 3 * a^2 + b^2 = c^2) : c ≤ 26 := by
  have up : c^2 ≤ 3 * 13^2 + 13^2 :=
    hc ▸ Nat.add_le_add (Nat.mul_le_mul_left 3 (Nat.pow_le_pow_left ha 2))
                         (Nat.pow_le_pow_left hb 2)
  apply Nat.le_of_not_lt
  intro big
  have lo : 27^2 ≤ c^2 := Nat.pow_le_pow_left (Nat.succ_le_of_lt big) 2
  exact (by decide : ¬ 27^2 ≤ 3 * 13^2 + 13^2) (Nat.le_trans lo up)

set_option maxHeartbeats 4000000 in
set_option maxRecDepth 8192 in
private theorem finiteCases :
    ∀ a b : Fin 14, 1 ≤ a.val → a.val < b.val → gcd a.val b.val = 1 →
    ∀ c : Fin 27, 3 * a.val^2 + b.val^2 = c.val^2 → Table a.val b.val c.val :=
  by decide

/-- The nonnegative square root is quantified over all natural numbers. -/
theorem allTriples (a b c : Nat) (ha : 1 ≤ a) (hab : a < b)
    (hb : b ≤ 13) (hg : gcd a b = 1) (hc : 3 * a^2 + b^2 = c^2) :
    Table a b c := by
  have ha' := Nat.le_trans (Nat.le_of_lt hab) hb
  have hr := rootBound ha' hb hc
  exact finiteCases ⟨a,Nat.lt_succ_of_le ha'⟩ ⟨b,Nat.lt_succ_of_le hb⟩
    ha hab hg ⟨c,Nat.lt_succ_of_le hr⟩ hc

/-- The four pairs, for any natural square root. -/
theorem allPairs : ∀ a b : Nat, 1 ≤ a → a < b → b ≤ 13 → gcd a b = 1 →
    (∃ c : Nat, 3 * a^2 + b^2 = c^2) →
    (a = 4 ∧ b = 11) ∨ (a = 5 ∧ b = 11) ∨
    (a = 3 ∧ b = 13) ∨ (a = 8 ∧ b = 13) := by
  intro a b ha hab hb hg ex
  obtain ⟨c,hc⟩ := ex
  rcases allTriples a b c ha hab hb hg hc with h | h | h | h
  · exact Or.inl ⟨h.1,h.2.1⟩
  · exact Or.inr (Or.inl ⟨h.1,h.2.1⟩)
  · exact Or.inr (Or.inr (Or.inl ⟨h.1,h.2.1⟩))
  · exact Or.inr (Or.inr (Or.inr ⟨h.1,h.2.1⟩))

/-- The integer recurrence for T at a given t. -/
def T (t : Int) : Nat → Int
  | 0 => 2
  | 1 => t
  | n+2 => t * T t (n+1) - T t n

/-- The recurrence obtained by differentiating T with respect to t. -/
def dT (t : Int) : Nat → Int
  | 0 => 0
  | 1 => 1
  | n+2 => T t (n+1) + t * dT t (n+1) - dT t n

def R (a b : Nat) (t : Int) : Int := 8 - 3 * T t a - T t b
def dR (a b : Nat) (t : Int) : Int := -3 * dT t a - dT t b

/-- Trial division by every candidate from 2 through p−1. -/
abbrev PrimeCheck (p : Nat) : Prop :=
  2 ≤ p ∧ ∀ x : Fin p, 2 ≤ x.val → p % x.val ≠ 0

/-- One complete row of the arithmetic table. The last two tests include
    every residue, checking nonsquareness and absence of a quadratic root. -/
abbrev Row (a b c p t disc deriv : Nat) : Prop :=
  1 ≤ a ∧ a < b ∧ b ≤ 13 ∧ gcd a b = 1 ∧ 3 * a^2 + b^2 = c^2 ∧
  PrimeCheck p ∧ t < p ∧
  ((t : Int)^2 - 4) % (p : Int) = (disc : Int) ∧
  R a b (t : Int) % (p : Int) = 0 ∧
  dR a b (t : Int) % (p : Int) = (deriv : Int) ∧ 0 < deriv ∧ deriv < p ∧
  (∀ x : Fin p, x.val^2 % p ≠ disc) ∧
  (∀ x : Fin p, (x.val^2 + 1) % p ≠ (t * x.val) % p)

theorem row1 : Row 4 11 13 5 1 2 3 := by decide
theorem row2 : Row 5 11 14 13 7 6 9 := by decide
theorem row3 : Row 3 13 14 13 10 5 6 := by decide
theorem row4 : Row 8 13 19 5 1 2 3 := by decide

/-- Link the unbounded-root classification to explicit residue witnesses. -/
theorem certificate (a b c : Nat) (ha : 1 ≤ a) (hab : a < b)
    (hb : b ≤ 13) (hg : gcd a b = 1) (hc : 3 * a^2 + b^2 = c^2) :
    ∃ p t disc deriv : Nat, Row a b c p t disc deriv := by
  rcases allTriples a b c ha hab hb hg hc with
    ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩ | ⟨rfl,rfl,rfl⟩
  · exact ⟨5,1,2,3,row1⟩
  · exact ⟨13,7,6,9,row2⟩
  · exact ⟨13,10,5,6,row3⟩
  · exact ⟨5,1,2,3,row4⟩

/-- The whole finite result, stated with ordinary divisibility on Nat. -/
theorem classifiedWithWitness (a b c : Nat)
    (ha : 1 ≤ a) (hab : a < b) (hb : b ≤ 13)
    (cop : ∀ d : Nat, d ∣ a → d ∣ b → d ≤ 1) (hc : 3 * a^2 + b^2 = c^2) :
    Table a b c ∧ ∃ p t disc deriv : Nat, Row a b c p t disc deriv := by
  have hg := (gcdSpec ha hab hb).mpr cop
  exact ⟨allTriples a b c ha hab hb hg hc, certificate a b c ha hab hb hg hc⟩

#print axioms gcdSpec
#print axioms rootBound
#print axioms finiteCases
#print axioms allTriples
#print axioms allPairs
#print axioms row1
#print axioms row2
#print axioms row3
#print axioms row4
#print axioms certificate
#print axioms classifiedWithWitness

end EnergyEight
