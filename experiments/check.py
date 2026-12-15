"""Exact arithmetic for the certificate and small regression tests. Python 3.10+."""
from collections import Counter
from fractions import Fraction as Q
from itertools import product
from math import isqrt


def require(test):
    if not test:
        raise ArithmeticError("certificate check failed")


def eye(d):
    return tuple(tuple(int(i == j) for j in range(d)) for i in range(d))


def dot(a, b):
    return sum(x*y for x, y in zip(a, b, strict=True))


def transpose(A):
    return tuple(zip(*A, strict=True))


def mul(A, B):
    cols = transpose(B)
    return tuple(tuple(dot(r, c) for c in cols) for r in A)


def tensor(A, B):
    return tuple(tuple(x*y for x in a for y in b) for a in A for b in B)


def linear(*terms):
    d = len(terms[0][1])
    return tuple(tuple(sum(c*X[i][j] for c, X in terms) for j in range(d))
                 for i in range(d))


def bell(M, A, B):
    return linear(*[(M[i][j], tensor(a, b))
                    for i, a in enumerate(A) for j, b in enumerate(B)])


def assignments(M):
    """All sign pairs including both global orientations."""
    for s in product((-1, 1), repeat=len(M)):
        for t in product((-1, 1), repeat=len(M[0])):
            yield sum(x*dot(r, t) for x, r in zip(s, M, strict=True)), s, t


def comm_norm(a, b):
    """The commutators in these tests have diagonal K^T K and integer norm."""
    K = linear((1, mul(a, b)), (-1, mul(b, a)))
    G = mul(transpose(K), K)
    require(all(i == j or x == 0 for i, row in enumerate(G) for j, x in enumerate(row)))
    m = max(row[i] for i, row in enumerate(G))
    r = isqrt(m)
    require(r*r == m)
    return r


def contributions(M, A, B):
    ca = [[comm_norm(x, y) for y in A] for x in A]
    cb = [[comm_norm(x, y) for y in B] for x in B]
    return {(i, k, j, l): Q(abs(M[i][j]*M[k][l])*ca[i][k]*cb[j][l], 4)
            for i, k in product(range(len(A)), repeat=2) if i != k
            for j, l in product(range(len(B)), repeat=2) if j != l}


Z = ((1, 0, 0), (0, -1, 0), (0, 0, 1))
X = ((0, 1, 0), (1, 0, 0), (0, 0, 1))
D = ((1, 0, 0), (0, 1, 0), (0, 0, -1))
M = ((1, 1, 0), (1, -1, 0), (0, 0, 1))
A = (Z, X, D)
H = ((1, 1), (1, -1))


def controls():
    zero = ((0, 0), (0, 0))
    qubits = tuple(tuple(r[:2] for r in U[:2]) for U in A[:2])
    commuting = (Z, D)
    for m, obs, c in [(zero, qubits, 0), (((-3,),), (Z,), 3), (H, commuting, 2)]:
        L = bell(m, obs, obs)
        require(max(assignments(m))[0] == c)
        require(sum(contributions(m, obs, obs).values()) == 0)
        require(mul(L, L) == linear((c*c, eye(len(L)))))
    L = bell(H, qubits, qubits)
    S = mul(L, L)
    # The nonzero positive square satisfies S^2=8S. Its largest eigenvalue is 8.
    require(any(any(row) for row in S) and mul(S, S) == linear((8, S)))
    require(max(assignments(H))[0]**2 == 4)
    require(sum(contributions(H, qubits, qubits).values()) == 4)


def jordan_regression():
    """Wu p. 11 at p=1/2 in the basis e0,(e1+e2)/sqrt(2),(e1-e2)/sqrt(2)."""
    a = (((-1, 0, 0), (0, 0, 1), (0, 1, 0)),
         ((-1, 0, 0), (0, 0, -1), (0, -1, 0)),
         ((0, -1, 0), (-1, 0, 0), (0, 0, 1)))
    b = (*a[:2], linear((-1, a[2])))
    m = ((1, 1, 1), (1, 1, -1), (1, -1, 0))
    L = bell(m, a, b)
    I = eye(9)
    S = mul(L, L)
    require(L == transpose(L) and L[0] == tuple(4*x for x in I[0]))
    # A polynomial annihilator of S bounds its spectrum by 16, attained on e00.
    P = S
    for r in (4, 8, 12, 16):
        P = mul(P, linear((1, S), (-r, I)))
    require(P == linear((0, I)) and max(assignments(m))[0] == 4)

    def twice_jordan(u, v):
        return linear((1, mul(u, v)), (1, mul(v, u)))

    four_gamma = linear(*[(m[i][j]*m[k][l], tensor(twice_jordan(a[i], a[k]),
                                                  twice_jordan(b[j], b[l])))
                          for i, j, k, l in product(range(3), repeat=4)])
    u = (5, 0, 0, 0, 0, 0, 0, 0, -1)
    require(dot(u, [dot(row, u) for row in four_gamma]) > 4*16*dot(u, u))


def certificate():
    I = eye(3)
    for U in A:
        require(U == transpose(U) and mul(U, U) == I)
        require(U != I and U != linear((-1, I)))
    values = list(assignments(M))
    hist = Counter(x for x, _, _ in values)
    c, s, t = max(values)
    require(hist == {-3: 16, -1: 16, 1: 16, 3: 16} and c == 3)
    terms = contributions(M, A, A)
    require(len(terms) == 36 and Counter(terms.values()) == {0: 32, 1: 4})
    R = sum(terms.values())
    L = bell(M, A, A)
    v = (2, 1, 0, 1, -2, 0, 0, 0, 0)
    w = tuple(dot(row, v) for row in L)
    require(w == (8, 3, 0, 3, -8, 0, 0, 0, 0))
    require((dot(v, v), dot(w, w)) == (10, 146))
    lower = Q(dot(w, w), dot(v, v))
    gap = lower - (c*c + R)
    require(gap == Q(8, 5) and gap > 0)
    expectation = Q(dot(v, w), dot(v, v))
    require(expectation == Q(19, 5) and expectation**2 > c*c + R)
    print(f"64 assignments: {dict(sorted(hist.items()))}, beta_C={c}, s={s}, t={t}")
    print(f"Ordered terms: {len(terms)}, nonzero: {sum(bool(x) for x in terms.values())}, R={R}")
    print(f"||v||^2={dot(v,v)}, ||Bv||^2={dot(w,w)}, normalized expectation={expectation}")
    print(f"beta_Q^2 >= {lower}, RHS={c*c+R}, Delta >= {gap} > 0")


if __name__ == "__main__":
    controls()
    jordan_regression()
    print("Passed: zero, one setting, commuting, CHSH, Wu's Jordan example at p=1/2")
    certificate()
