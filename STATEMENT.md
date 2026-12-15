# Frozen target

The reference is Shengjun Wu, [arXiv:2611.24604v2](https://arxiv.org/pdf/2611.24604v2#page=11), dated 14 December 2026, p. 11, Conjecture 1 (Bilinear bound). The online PDF and the local copy have SHA-256 `dad5ce0f00c529408a1222f0cabbd4c9b328461785a015e06c0aa63c26767df2`. The formula and scope were checked against rendered pages 3, 4, 10–12 and 19–20. See [the Lean statement](lean/Bell/Statement.lean).

## Scope

Section II.A fixes finite-dimensional complex Hilbert spaces and the operator norm. Section II.C uses Hermitian involutions for binary sharp observables. Sections V.A–B allow arbitrary finite positive setting counts $n,m$, a real $n\times m$ coefficient matrix $M$, and arbitrary fixed local observables $A_x$ on $\mathbb C^a$, $B_y$ on $\mathbb C^b$. Each satisfies $U^*=U$ and $U^2=I$. The spectral projections are $(I\pm U)/2$. There is no rank, trace, irreducibility, uniform support, or commutation restriction. Every observable in the certificate has both eigenvalues even if that is required. No infinite-dimensional reduction is needed.

Use the tensor-product model with only cross-party pair correlations. Set
$$
\mathcal B=\sum_{x,y}M_{xy} A_x\otimes B_y,\qquad
\beta_Q=\|\mathcal B\|_{\rm op},\qquad
\beta_C=\max_{s\in\{\pm1\}^n,\ t\in\{\pm1\}^m}
\sum_{x,y}s_xM_{xy}t_y.
$$
The state alone is varied in $\beta_Q$. For fixed $s$, maximizing over $t_y$ gives $\sum_y |(M^Ts)_y|$. In particular the classical maximum is nonnegative by sign symmetry.

With $[U,V]=UV-VU$, Theorem 1, Eq. (6), identifies the Lüders total-variation score as $T(U,V)=\|[U,V]\|_{\rm op}/4$. Write $c^A_{xx'}=\|[A_x,A_{x'}]\|_{\rm op}$ and likewise for $B$. The conjecture is $\beta_Q^2\le\beta_C^2+R$ with
$$
R=4\sum_{x\ne x'}\sum_{y\ne y'}
|M_{xy}M_{x'y'}| T^A_{xx'}T^B_{yy'}
=\frac14\sum_{x\ne x'}\sum_{y\ne y'}
|M_{xy}M_{x'y'}|c^A_{xx'}c^B_{yy'} .
$$
Both sums are ordered. For $x<x',y<y'$, abbreviate $p=|M_{xy}M_{x'y'}|$ and $q=|M_{xy'}M_{x'y}|$. Reversing neither pair, only the row pair, only the column pair, or both gives $p,q,q,p$, respectively. Reversing a commutator changes only its sign. Thus
$$
R=\sum_{x<x',y<y'}8(p+q)T^A_{xx'}T^B_{yy'}
=\tfrac12\sum_{x<x',y<y'}(p+q)c^A_{xx'}c^B_{yy'}.
$$

## Formal encoding and algebra check

The Lean indices are zero-based. Boolean sign functions enumerate exactly all local signs. The maximum is a nonempty finite supremum. The matrices act on the product basis by the Kronecker product. `Matrix.Norms.L2Operator` gives the Euclidean induced norm, definitionally the norm of `Matrix.toEuclideanCLM` for a square matrix. The penalty uses four complete finite sums with a guard for the two inequalities. The formal statement starts at Eq. (6)'s commutator expression for the score, as supplied by the paper.

For the check on Eq. (17) put $J(U,V)=(UV+VU)/2$ and $K(U,V)=[U,V]/(2i)$. Since $UV=J+iK$, exchanging the two edges $(x,y),(x',y')$ in the full double sum cancels each mixed term. The remaining summand is $M_{xy}M_{x'y'}(J_A\otimes J_B-K_A\otimes K_B)$, or equivalently the Jordan product term plus $\frac14 M_{xy}M_{x'y'}[A_x,A_{x'}]\otimes[B_y,B_{y'}]$. Equation (18) uses the largest eigenvalue of the entire Jordan part. Conjecture 1 replaces that eigenvalue by $\beta_C^2$ in the bound. The [proof of the negation](PROOF.md) works directly with $\mathcal B$.

