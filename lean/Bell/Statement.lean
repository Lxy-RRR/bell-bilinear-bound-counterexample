module

public import Mathlib.Analysis.CStarAlgebra.Matrix
public import Mathlib.LinearAlgebra.Matrix.Kronecker
public import Mathlib.LinearAlgebra.Matrix.Notation

/-!
# Shengjun Wu, arXiv:2611.24604v2, Conjecture 1 (page 11)

Section II.A fixes finite complex Hilbert spaces. All matrix norms below
are the induced Euclidean operator norms. The two local dimensions and
the two setting counts vary independently. Theorem 1, Eq. (6), fixes T.
-/

@[expose] public section
noncomputable section
open scoped Matrix.Norms.L2Operator Kronecker

namespace Bell

abbrev Op (d : ℕ) := Matrix (Fin d) (Fin d) ℂ
abbrev Coeff (n m : ℕ) := Matrix (Fin n) (Fin m) ℝ
abbrev Signs (n : ℕ) := Fin n → Bool

variable {n m a b d : ℕ}

def sign (t : Bool) : ℝ := if t then 1 else -1

def value (M : Coeff n m) (s : Signs n) (t : Signs m) : ℝ :=
  ∑ x, ∑ y, sign (s x) * M x y * sign (t y)

/-- Exact maximum over all pairs of deterministic local sign assignments. -/
def betaC (M : Coeff n m) : ℝ :=
  Finset.univ.sup' Finset.univ_nonempty
    (fun p : Signs n × Signs m => value M p.1 p.2)

def Sharp (X : Op d) : Prop := X.IsHermitian ∧ X * X = 1

/-- The product basis has index type Fin a × Fin b. -/
def bellOp (M : Coeff n m) (A : Fin n → Op a) (B : Fin m → Op b) :
    Matrix (Fin a × Fin b) (Fin a × Fin b) ℂ :=
  ∑ x, ∑ y, (M x y : ℂ) • (A x ⊗ₖ B y)

/-- Only the input state is optimized. The measurements remain fixed. -/
def betaQ (M : Coeff n m) (A : Fin n → Op a) (B : Fin m → Op b) : ℝ :=
  ‖bellOp M A B‖

def score (X Y : Op d) : ℝ := ‖X * Y - Y * X‖ / 4

/-- Ordered pairs on both sides, including both orientations of each rectangle. -/
def penalty (M : Coeff n m) (A : Fin n → Op a) (B : Fin m → Op b) : ℝ :=
  4 * ∑ x, ∑ x', ∑ y, ∑ y',
    if x ≠ x' ∧ y ≠ y' then
      |M x y * M x' y'| * score (A x) (A x') * score (B y) (B y')
    else 0

def Conjecture1 : Prop :=
  ∀ (n m a b : ℕ), 0 < n → 0 < m → 0 < a → 0 < b →
    ∀ (M : Coeff n m) (A : Fin n → Op a) (B : Fin m → Op b),
      (∀ x, Sharp (A x)) → (∀ y, Sharp (B y)) →
      betaQ M A B ^ 2 ≤ betaC M ^ 2 + penalty M A B

end Bell
