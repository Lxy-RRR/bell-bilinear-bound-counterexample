module

import Bell

/-! Expand the frozen target, show the certificate and inspect the trusted axioms. -/
open scoped Matrix.Norms.L2Operator Kronecker

#print Bell.Sharp
#print Bell.sign
#print Bell.value
#print Bell.betaC
#print Bell.bellOp
#print Bell.betaQ
#print Bell.score
#print Bell.penalty
#print Bell.Conjecture1

#check Bell.Example.sharp_obs
#check Bell.Example.both_signs
#check Bell.Example.classical
#check Bell.Example.norm_comm
#check Bell.Example.penalty_eq
#check Bell.Example.action
#check Bell.Example.input_sq
#check Bell.Example.output_sq
#check Bell.Example.quantum_lower
#check Bell.Example.gap
#check Bell.not_conjecture1
#print axioms Bell.Example.both_signs
#print axioms Bell.Example.gap
#print axioms Bell.not_conjecture1

-- The norm of the square matrix is definitionally the norm of its Euclidean map.
example {d : ℕ} (U : Bell.Op d) :
    ‖U‖ = ‖Matrix.toEuclideanCLM (n := Fin d) (𝕜 := ℂ) U‖ := rfl

example : ¬ Bell.Conjecture1 := Bell.not_conjecture1
