module

public import Bell.Statement
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

/-!
# A three-setting qutrit counterexample

The third observable commutes with both CHSH observables and acts as +1
on the two coordinates used by the witness. Its correlation contributes
to the two Bell values while leaving every nonzero penalty term unchanged.
-/

@[expose] public section
noncomputable section
open scoped Matrix.Norms.L2Operator Kronecker Matrix
open Matrix

namespace Bell.Example

def M : Coeff 3 3 := !![1, 1, 0; 1, -1, 0; 0, 0, 1]
def Z : Op 3 := !![1, 0, 0; 0, -1, 0; 0, 0, 1]
def X : Op 3 := !![0, 1, 0; 1, 0, 0; 0, 0, 1]
def D : Op 3 := !![1, 0, 0; 0, 1, 0; 0, 0, -1]
def obs : Fin 3 → Op 3 := ![Z, X, D]

set_option maxHeartbeats 1000000 in
theorem sharp_obs (i : Fin 3) : Sharp (obs i) := by
  fin_cases i <;> constructor <;> apply Matrix.ext <;> intro j k <;>
    fin_cases j <;> fin_cases k <;>
    norm_num [obs, Z, X, D, Matrix.conjTranspose_apply, Matrix.mul_apply,
      Fin.sum_univ_succ, Matrix.one_apply]

/-- Both outcomes are attained, even under a convention excluding constant observables. -/
theorem both_signs (i : Fin 3) :
    ∃ p q : Fin 3 → ℂ, p ≠ 0 ∧ q ≠ 0 ∧ obs i *ᵥ p = p ∧ obs i *ᵥ q = -q := by
  fin_cases i
  · refine ⟨![1, 0, 0], ![0, 1, 0], ?_, ?_, ?_, ?_⟩
    · intro h
      simpa using congrFun h 0
    · intro h
      simpa using congrFun h 1
    all_goals
      funext j
      fin_cases j <;> norm_num [obs, Z, Matrix.mulVec, dotProduct, Fin.sum_univ_succ]
  · refine ⟨![0, 0, 1], ![1, -1, 0], ?_, ?_, ?_, ?_⟩
    · intro h
      simpa using congrFun h 2
    · intro h
      simpa using congrFun h 0
    all_goals
      funext j
      fin_cases j <;> norm_num [obs, X, Matrix.mulVec, dotProduct, Fin.sum_univ_succ]
  · refine ⟨![1, 0, 0], ![0, 0, 1], ?_, ?_, ?_, ?_⟩
    · intro h
      simpa using congrFun h 0
    · intro h
      simpa using congrFun h 2
    all_goals
      funext j
      fin_cases j <;> norm_num [obs, D, Matrix.mulVec, dotProduct, Fin.sum_univ_succ]

private lemma chsh_le (a b c d : Bool) :
    sign a * sign c + sign a * sign d +
      (sign b * sign c - sign b * sign d) ≤ 2 := by
  cases a <;> cases b <;> cases c <;> cases d <;> norm_num [sign]

private lemma product_le (a b : Bool) : sign a * sign b ≤ 1 := by
  cases a <;> cases b <;> norm_num [sign]

theorem classical : betaC M = 3 := by
  unfold betaC
  apply le_antisymm
  · apply Finset.sup'_le
    rintro ⟨s,t⟩ _
    change value M s t ≤ 3
    have h := chsh_le (s 0) (s 1) (t 0) (t 1)
    have g := product_le (s 2) (t 2)
    norm_num [value, M, Fin.sum_univ_succ]
    linarith
  · apply (Finset.le_sup'_iff _).mpr
    refine ⟨(fun _ => true, fun _ => true), Finset.mem_univ _, ?_⟩
    norm_num [value, M, sign, Fin.sum_univ_succ]

private lemma zd : Z * D = D * Z := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [Z, D, Matrix.mul_apply, Fin.sum_univ_succ]

private lemma xd : X * D = D * X := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [X, D, Matrix.mul_apply, Fin.sum_univ_succ]

private def K : Op 3 := Z * X - X * Z
private def kdiag : Fin 3 → ℂ := ![4, 4, 0]

private lemma K_form : K = !![0, 2, 0; -2, 0, 0; 0, 0, 0] := by
  ext i j
  fin_cases i <;> fin_cases j <;> norm_num [K, Z, X, Matrix.mul_apply, Fin.sum_univ_succ]

private lemma gram : Kᴴ * K = Matrix.diagonal kdiag := by
  rw [K_form]
  ext i j
  fin_cases i <;> fin_cases j <;>
    norm_num [map_ofNat, kdiag, Matrix.diagonal_apply, Matrix.mul_apply, Fin.sum_univ_succ]

private lemma norm_diag : ‖kdiag‖ = 4 := by
  apply le_antisymm
  · apply (pi_norm_le_iff_of_nonneg (by norm_num : (0 : ℝ) ≤ 4)).mpr
    intro i
    fin_cases i <;> norm_num [kdiag]
  · have h := norm_le_pi_norm kdiag 0
    norm_num [kdiag] at h ⊢
    exact h

theorem norm_comm : ‖Z * X - X * Z‖ = 2 := by
  change ‖K‖ = 2
  have h := Matrix.l2_opNorm_conjTranspose_mul_self K
  rw [gram, Matrix.l2_opNorm_diagonal, norm_diag] at h
  nlinarith [norm_nonneg K]

private lemma score_swap (U V : Op 3) : score U V = score V U := by
  simp only [score, norm_sub_rev (U * V) (V * U)]

private lemma scores : score Z X = 1 / 2 ∧ score X Z = 1 / 2 ∧
    score Z D = 0 ∧ score D Z = 0 ∧ score X D = 0 ∧ score D X = 0 := by
  rw [score_swap X Z, score_swap D Z, score_swap D X]
  norm_num [score, zd, xd, norm_comm]

set_option maxHeartbeats 1200000 in
theorem penalty_eq : penalty M obs obs = 4 := by
  obtain ⟨h1,h2,h3,h4,h5,h6⟩ := scores
  norm_num [penalty, M, obs, Fin.sum_univ_succ, h1,h2,h3,h4,h5,h6]

abbrev Index := Fin 3 × Fin 3

/-- The unnormalized test vector, indexed by the two local coordinates. -/
def v (ij : Index) : ℂ :=
  (!![2, 1, 0; 1, -2, 0; 0, 0, 0] : Op 3) ij.1 ij.2

def w (ij : Index) : ℂ :=
  (!![8, 3, 0; 3, -8, 0; 0, 0, 0] : Op 3) ij.1 ij.2

private lemma bell_form : bellOp M obs obs =
    (Z ⊗ₖ Z + Z ⊗ₖ X) + (X ⊗ₖ Z - X ⊗ₖ X) + D ⊗ₖ D := by
  norm_num [bellOp, M, obs, Fin.sum_univ_succ, sub_eq_add_neg]
  abel

set_option maxHeartbeats 1800000 in
theorem action : bellOp M obs obs *ᵥ v = w := by
  rw [bell_form]
  funext ⟨i,j⟩
  fin_cases i <;> fin_cases j <;>
    norm_num [Matrix.mulVec, dotProduct, Fintype.sum_prod_type, Fin.sum_univ_succ,
      Z, X, D, v, w, Matrix.kronecker_apply]

def euclid (f : Index → ℂ) : EuclideanSpace ℂ Index := WithLp.toLp 2 f

theorem input_sq : ‖euclid v‖ ^ 2 = 10 := by
  norm_num [EuclideanSpace.norm_sq_eq, euclid, Fintype.sum_prod_type, Fin.sum_univ_succ, v]

theorem output_sq : ‖euclid w‖ ^ 2 = 146 := by
  norm_num [EuclideanSpace.norm_sq_eq, euclid, Fintype.sum_prod_type, Fin.sum_univ_succ, w]

/-- Apply the induced Euclidean operator norm to the explicit nonzero vector. -/
theorem quantum_lower : 73 / 5 ≤ betaQ M obs obs ^ 2 := by
  have h := Matrix.l2_opNorm_mulVec (bellOp M obs obs) (euclid v)
  change ‖euclid (bellOp M obs obs *ᵥ v)‖ ≤ betaQ M obs obs * ‖euclid v‖ at h
  rw [action] at h
  have g := pow_le_pow_left₀ (norm_nonneg _) h 2
  rw [output_sq, mul_pow, input_sq] at g
  linarith

/-- Certified rational lower bound on the full squared violation. -/
theorem gap : 8 / 5 ≤ betaQ M obs obs ^ 2 - (betaC M ^ 2 + penalty M obs obs) := by
  rw [classical, penalty_eq]
  linarith [quantum_lower]

end Bell.Example

namespace Bell
open Example

/-- Wu, arXiv:2611.24604v2, Conjecture 1 is false. -/
theorem not_conjecture1 : ¬ Conjecture1 := by
  intro h
  have bound := h 3 3 3 3 (by decide) (by decide) (by decide) (by decide)
    M obs obs sharp_obs sharp_obs
  linarith [gap]

end Bell
