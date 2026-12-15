# Verification record

**Result** — The closed theorem `Bell.not_conjecture1 : ¬ Bell.Conjecture1` compiles from the frozen statement. Its proof instantiates the four positive counts by 3 and contradicts the certified positive rational excess. No external computation is assumed in the proof.

## Provenance and environment

The [source statement](lean/Bell/Statement.lean) was frozen after enabling Lean’s module system, before the certificate was built. Its SHA-256 is `1c7468dd07c41c0a53077e1dd224434462b06e2ab957422ce7d16622efc7ac68`. The clean run recorded this same digest. The [full log](lean/verification.log) includes the other file hashes, unfolded definitions, checked types, exact axiom lists and exit codes.

- Windows x86-64, Elan 4.5.0, Lean 4.36.0 (commit `611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9`), Lake 5.0.0-src+611c117.
- Mathlib v4.36.0 at `fc4f59e577feb1a4956671bc04ac18aaaf8cd842`. The [manifest](lean/lake-manifest.json) pins the transitive dependencies. The local package cache is an independent copy with missing modules obtained from the official Mathlib cache.
- Python 3.12.10 for the supplementary integer computation. NumPy 2.5.5, SymPy 1.14.0 and mpmath 1.3.0 were available. The installed MATLAB release metadata read R2026a, 26.1.0.3203278. The certificate needs none of these numerical packages or MATLAB.

## Clean run on 15 December 2026 UTC

The clean run removed the package `bell` build outputs only. The locked dependency cache was retained. Run the commands from [README.md](README.md) or see [verify.ps1](lean/verify.ps1).

| Operation | Exit | Observation |
|---|---:|---|
| `lake clean bell` | 0 | Previous statement object absent after clean. |
| `lake build` | 0 | Built Bell.Statement, Bell.Counterexample and the re-export Bell, 5070 jobs including cached dependencies. |
| `lake env lean -DwarningAsError=true Bell/Statement.lean` | 0 | Full statement with independent counts and dimensions. |
| `lake env lean -DwarningAsError=true Bell/Counterexample.lean` | 0 | Complete proof including witnesses for both local eigenvalues. |
| `lake env lean -DwarningAsError=true Check.lean` | 0 | Definitions, theorem types, axiom lists, an explicit norm identification by reflexivity and a direct use of the negation. |
| `lake env leanchecker --verbose Bell.Statement` | 0 | Single-process replay with one Lean thread. |
| `lake env leanchecker --verbose Bell.Counterexample` | 0 | Single-process replay with one Lean thread. |
| `python -B experiments/check.py` | 0 | All exact controls and the target certificate passed. |

An initial extra batch run of `lake env leanchecker --verbose Bell` exited with Windows status −1073741819. The two declaration-bearing modules then replayed successfully in separate processes with `LEAN_NUM_THREADS=1`, using the same objects. The root only re-exports the proof. The log retains the initial failure and both corrective checks. The supplied PowerShell wrapper uses the successful per-module invocations. The cause of the batch exit was not established. Leanchecker provides an additional replay check using the same Lean kernel.

## Theorem and axiom audit

The type of the instantiated certificate, with the common namespace `Bell.Example` opened, is

```lean
8 / 5 ≤ betaQ M obs obs ^ 2 - (betaC M ^ 2 + penalty M obs obs)
```

The main conclusion and the three dependency queries in the log are

```text
Bell.not_conjecture1 : ¬Bell.Conjecture1
'Bell.Example.both_signs' depends on axioms: [propext, Classical.choice, Quot.sound]
'Bell.Example.gap' depends on axioms: [propext, Classical.choice, Quot.sound]
'Bell.not_conjecture1' depends on axioms: [propext, Classical.choice, Quot.sound]
```

The source audit found no proof placeholders, additional axiom declarations, native decision shortcuts or kernel bypasses. The classical bound is the maximum of all sign pairs, with both the upper estimate and an attaining strategy proved. The commutator norm follows from its adjoint product and the norm of a diagonal matrix. The full ordered expression computes to 4. The matrix action is computed over all nine coordinates. The norm inequality uses `Matrix.l2_opNorm_mulVec`. The [check file](lean/Check.lean) identifies the square-matrix norm with the norm of the associated Euclidean continuous linear map. The score uses the paper’s Eq. (6) directly. Deriving Eq. (6) from the original sequential probability experiment and the optional exact spectral value in the manuscript are outside the machine claim. Neither is a new Lean axiom.

## Adversarial review and independent arithmetic

A separate AI referee, without the primary conversation history, was given read-only access to the proof, Lean files and rendered reference pages 3, 4, 10 and 11. The referee independently checked the 64 classical assignments, ordered coefficients, full Bell action, norm convention, both output ranks, and possible objections involving a constant on the occupied sector. No mathematical defect was reported. The referee did not compile the project. The primary run performed the machine checks. This is a separate model review, with no external human peer review claimed.

The review noted that the involution predicate also admits constant operators. The subsequent lemma `both_signs` supplies actual nonzero positive and negative eigenvectors for each of the three local settings. The frozen proposition was left unchanged. The supplement was verified directly and included in the clean run.

The standard-library [exact check](experiments/check.py) obtains the four classical values −3, −1, 1, 3 with 16 occurrences each. Of 36 permitted ordered combinations, 32 vanish and four contribute one each. It obtains squared input and output norms 10 and 146, and separately computes the normalized expectation 19/5. The square of this expectation also exceeds 13. Controls cover the zero matrix, one setting, commuting settings, the CHSH numbers 4, 8, 4, and the paper’s distinct Jordan example at p = 1/2. The Python script specializes its commutator norm calculation to the diagonal Gram matrices it actually checks. Its results do not enter Lean.
