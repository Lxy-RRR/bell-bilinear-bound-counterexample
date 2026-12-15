# A counterexample to Wu’s bilinear Bell bound

[中文说明与证明](README_ZH.md) · [Proof](PROOF.md) · [Lean theorem](lean/Bell/Counterexample.lean) · [Verification](VERIFICATION.md) · [Literature](LITERATURE.md)

**Conjecture 1 is false.** For the fixed qutrit observables in [the proof](PROOF.md), the classical maximum is 3 and the complete ordered penalty is 4. A vector with integer entries gives a squared operator norm of at least 73/5. The proposed upper bound is 13, so the excess is at least **8/5**.

The source is Shengjun Wu, [arXiv:2611.24604v2, p. 11](https://arxiv.org/pdf/2611.24604v2#page=11). The construction adds a commuting third correlation to a CHSH block. Each of the six observables has both eigenvalues. The third correlation acts as the identity on the support of the witness.

## Why the bound fails

Adding the third setting increases both Bell values by one. The conjecture compares their squares, so the difference grows while the penalty stays fixed.

$$
\beta_Q^2 \ge \frac{146}{10}=\frac{73}{5} > 13 = 3^2+4 = \beta_C^2+R.
$$

## What Lean checks

- [Statement.lean](lean/Bell/Statement.lean) fixes arbitrary positive dimensions and setting counts, the induced Euclidean norm, all classical signs, and the two ordered sums. The score is expressed via Wu’s Theorem 1.
- [Counterexample.lean](lean/Bell/Counterexample.lean) proves `Bell.Example.gap` and `Bell.not_conjecture1 : ¬ Bell.Conjecture1` directly from these definitions.
- [Check.lean](lean/Check.lean) expands the statement, checks the norm convention and prints the axiom dependencies. The final theorem uses only `propext`, `Classical.choice`, and `Quot.sound`.

## Reproduce

Use Lean 4.36.0 via Elan and the supplied Lake manifest for Mathlib v4.36.0. From the project directory, run the independent integer check with Python 3.10 or newer. It uses only the standard library.

```sh
python -B experiments/check.py
cd lean
```

On a fresh checkout, fetch the pinned dependencies and the needed subset of the Mathlib cache. Skip this step when using the populated local `.lake` directory. Lake will materialize the packages recorded in the manifest.

```sh
lake exe cache get Mathlib.Analysis.CStarAlgebra.Matrix Mathlib.LinearAlgebra.Matrix.Kronecker Mathlib.LinearAlgebra.Matrix.Notation Mathlib.Tactic.FinCases Mathlib.Tactic.Linarith Mathlib.Tactic.NormNum Mathlib.Tactic.Ring
```

Run the following in `lean/` to build and inspect the result.

```sh
lake build
lake env lean -DwarningAsError=true Check.lean
```

For a project-only clean build, direct file checks, axiom reporting and separate kernel replays, use PowerShell 7 in `lean/`.

```powershell
pwsh -NoProfile -File ./verify.ps1 -Clean
```

The [verification report](VERIFICATION.md) and [build log](lean/verification.log) record the run, including recovery from a Windows batch replay failure. One local path in the log has been replaced with `<project>`.

## Scope and attribution

The [written proof](PROOF.md) also gives the exact excess $4(\sqrt{2}-1)$. Lean certifies the sufficient rational lower bound $8/5$ using Wu’s commutator formula for the order score. The Python check is independent of the formal proof.

The proof and code were developed with OpenAI Codex. See the [source statement](STATEMENT.md) and [literature review](LITERATURE.md) for attribution and the limits of the priority search. Corrections and independent checks are welcome.
