# A three-setting counterexample to the bilinear Bell bound

**Abstract.** Conjecture 1 of Wu [1, p. 11] fails for three binary sharp observables on each of two qutrits. A third correlation acts as the identity on a two-qubit CHSH sector and commutes locally with the other settings. It raises the classical and quantum values by the same amount while leaving the commutator penalty unchanged. The conjecture compares their squares. An integer test vector gives a certified excess of at least $8/5$. All six observables have both eigenvalues.

## 1. Statement

Let $M$ be a real $n\times m$ matrix. Let $A_x$ and $B_y$ be fixed Hermitian involutions on finite-dimensional complex Hilbert spaces. Write
$$
\mathcal B=\sum_{x,y}M_{xy} A_x\otimes B_y,\qquad
\beta_Q=\|\mathcal B\|_{\rm op},\qquad
\beta_C=\max_{s\in\{\pm1\}^n,\ t\in\{\pm1\}^m}s^TMt.
$$
Here $\beta_Q$ maximizes the absolute value over states for the given measurements. Theorem 1 of [1, Eq. (6)] gives $T(U,V)=\|UV-VU\|_{\rm op}/4$ for the Lüders order score. Set
$$
R=4\sum_{x\ne x'}\sum_{y\ne y'} |M_{xy}M_{x'y'}|
       T(A_x,A_{x'})T(B_y,B_{y'}).
$$
The indices in each sum form **ordered** pairs. Conjecture 1 asserts $\beta_Q^2\le\beta_C^2+R$ for all such data.

## 2. Counterexample

**Theorem.** There are data with $n=m=3$ on $\mathbb C^3\otimes\mathbb C^3$ for which
$$
\beta_Q^2-(\beta_C^2+R)\ \ge\ \frac85>0 .
$$

**Proof.** In the basis $e_0,e_1,e_2$, put
$$
M=\begin{pmatrix}1&1&0\\1&-1&0\\0&0&1\end{pmatrix},\qquad
(A_1,A_2,A_3)=(B_1,B_2,B_3)=(Z,X,D),
$$
$$
 Z=\begin{pmatrix}1&0&0\\0&-1&0\\0&0&1\end{pmatrix},\quad
 X=\begin{pmatrix}0&1&0\\1&0&0\\0&0&1\end{pmatrix},\quad
 D=\begin{pmatrix}1&0&0\\0&1&0\\0&0&-1\end{pmatrix}.
$$
Each matrix is real symmetric, squares to $I_3$, and has eigenvalues $1,1,-1$. Its spectral projections have ranks two and one. The extra term $D\otimes D$ is a genuine two-party correlation. For example it is $+1$ on $e_0\otimes e_0$ and $-1$ on $e_0\otimes e_2$ and $e_2\otimes e_0$.

**Classical maximum.** For any deterministic assignment,
$$
s^TMt=s_1(t_1+t_2)+s_2(t_1-t_2)+s_3t_3 .
$$
Exactly one of the two parentheses vanishes and the other has absolute value two. The maximum is therefore at most three, attained by the all-positive assignment. Thus $\beta_C=3$.

**Penalty.** The operator $D$ commutes with $Z$ and $X$. The only commutator needed up to sign is
$$
K=[Z,X]=\begin{pmatrix}0&2&0\\-2&0&0\\0&0&0\end{pmatrix},\qquad
K^*K=\operatorname{diag}(4,4,0).
$$
Hence $\|K\|_{\rm op}=2$ and $T(Z,X)=T(X,Z)=1/2$. For each party only $(1,2)$ and $(2,1)$ give a nonzero score. The four ordered combinations each have $|M_{xy}M_{x'y'}|=1$. This gives $R=4\cdot4\cdot(1/2)^2=4$.

**Witness.** Set $|ij\rangle=e_i\otimes e_j$, $f=|00\rangle-|11\rangle$ and $g=|01\rangle+|10\rangle$. The two vectors are orthogonal with squared norm two. On their span,
$$
\begin{aligned}
\mathcal B&=Z\otimes Z+Z\otimes X+X\otimes Z-X\otimes X+D\otimes D,\\
\mathcal B f&=3f+2g,\qquad \mathcal B g=2f-g .
\end{aligned}
$$
In particular $v=2f+g$ has $\|v\|^2=10$ and $\mathcal Bv=8f+3g$ has squared norm $146$. The induced operator norm now gives
$$
 \beta_Q^2\ \ge\ \frac{\|\mathcal Bv\|^2}{\|v\|^2}
 =\frac{73}{5}\ >\ 13=3^2+4=\beta_C^2+R .
$$
Subtracting proves the claimed rational gap. $\square$

## 3. Why the extra setting matters

On $\operatorname{span}\{e_0,e_1\}^{\otimes2}$ the third correlation contributes $I$. The first four terms form a CHSH operator $C$. The displayed action gives eigenvalues $1\pm2\sqrt2$ for $\mathcal B$ on $\operatorname{span}\{f,g\}$. Over the entire space, $C^2=4I-[Z,X]\otimes[Z,X]$ by multiplication, so $\|C\|^2\le 8$. Since $\|D\otimes D\|=1$, the triangle inequality gives $\beta_Q=1+2\sqrt2$. The exact excess is $4(\sqrt2-1)$. The rational test above suffices for the disproof and is the part used in Lean.

The hypotheses of [1, Theorem 8(b)] are absent. On the first two coordinates $Z+X+D$ has eigenvalues $1\pm\sqrt2$, so its square has an eigenvalue strictly below one. This violates the three-observable operator cut criterion for both parties. The anticommutator of $D$ and $Z$ is $2DZ$, which is nonscalar, so the collection is outside the Clifford realization in [1, Proposition 2]. The restriction to the two-coordinate sector makes $D$ the identity there. That restriction does not make it a traceless Pauli direction. The full example uses a nonconstant third observable on each qutrit.

## Reference and verification

[1] Shengjun Wu, [*Measurement-order dependence bounds uncertainty, contextuality, entanglement detection, steering, and Bell nonlocality*](https://arxiv.org/abs/2611.24604v2), arXiv:2611.24604v2 (14 December 2026). See Sections II.A, II.C, V.A–B and Appendix D.

The proof and accompanying code were developed with OpenAI Codex. The formal theorem [Bell.not_conjecture1](lean/Bell/Counterexample.lean) proves the negation of [the frozen statement](lean/Bell/Statement.lean) from the commutator expression for the order score. See [verification](VERIFICATION.md) for the exact scope and [literature notes](LITERATURE.md) for provenance and search limits. No priority claim is made.
