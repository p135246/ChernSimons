---
Template: TechNote
Name: FromASullivanModelToAnIBLAlgebra
Title: A String Self-Bracket on the Complex Projective Plane
Context: ChernSimons`
Paclet: ChernSimons
URI: ChernSimons/tutorial/FromASullivanModelToAnIBLAlgebra
Keywords: [string topology, string bracket, equivariant loop homology, cyclic words, complex projective space, Sullivan model, Poincare duality, Maurer-Cartan]
RelatedGuides: [ChernSimons, BeilinsonDrinfeldFormalism, AlgebraicModels]
RelatedTutorials: [HodgeTypeAndTheNondegenerateQuotient, TheCanonicalIBLAlgebraOfTheCircle]
---

Does the cyclic word with letters $a,a,a^2$ represent a nonzero class of the reduced equivariant loop homology of $\mathbb{CP}^2$, and what is its string bracket with itself?
Here $a$ generates the degree-two cohomology of $\mathbb{CP}^2$, and the letters label the dual basis.
We compute the differential from the cohomology product and use it twice, first to detect the class and then to decide whether its bracket is a boundary.

## The differential from the cohomology product

The Sullivan model has an even generator $a$ of degree $2$ and an odd generator $b$ of degree $5$, with $\mathrm{d}a=0$ and $\mathrm{d}b=a^3$.
The orientation takes the coefficient of $a^2$, so the pairing of two elements is the coefficient of $a^2$ in their product.
Every $a^k b$ and $a^{k+3}$ is in the radical of this pairing, and $\mathrm{d}(a^k b)=a^{k+3}$ pairs them off for $k\geq0$.
Quotienting by this acyclic radical gives the finite Poincaré duality model $\mathbb{R}[a]/(a^3)$ with zero differential.

```wl
model = SullivanModel["ComplexProjectiveSpace"[2]];
pd = NondegenerateQuotient[model];
{pd["Basis"], pd["Degrees"]}
```

<!-- => {{1, a, a^2}, {0, 2, 4}} -->

The shifted Poincaré pairing gives the contractions used by [CanonicalLieBracket]().
The triple product gives the canonical Maurer-Cartan element $m$.
Its two words come from the nonzero triple products of $1,1,a^2$ and $1,a,a$, with the signs of the cyclic-word convention.

```wl
pairing = GradedPairing[pd];
m = CanonicalMaurerCartan[pairing];
m[{1, 0}]
```

<!-- => -CyclicWord[{1, 1, a^2}] - CyclicWord[{1, a, a}] -->

Since the quotient differential is zero, [TwistedDifferential]() is the bracket with $m$.
Each contraction removes one letter from each word, so the bracket with a word of length three raises length by one.
For a simply connected closed manifold, the algebraic comparison identifies the bracket on the reduced cyclic homology of the Poincaré duality model with the string bracket on equivariant loop homology relative to a base point. [Cieliebak, Hájek and Volkov, Theorem 1.3](https://arxiv.org/abs/2202.06837).

## A cycle and a boundary

We use normalized cyclic cochains, which vanish on words containing the unit.
Restriction to positive-degree inputs commutes with the differential, since products of positive-degree classes are still in positive degrees.
Thus any primitive for a normalized cycle would restrict to a primitive on the positive-degree words.

The shifted degrees of the letters $a$ and $a^2$ are both odd.
A cyclic rotation of a two-letter word changes its sign, so repeated letters give zero and the two orders of the mixed word differ by a sign.
There is just one possible source of a boundary in length three, up to scale.

```wl
mixed = CyclicWord[{a^2, a}];
cycle = CyclicWord[{a, a, a^2}];
{TwistedDifferential[m, mixed], TwistedDifferential[m, cycle]}
```

<!-- => {CyclicWord[{a, a, a}], 0} -->

Every length-three boundary is therefore a multiple of the word with three copies of $a$.
The cycle with an $a^2$ represents a nonzero class.

## The self-bracket

We compute the bracket of the cycle with itself and compare it with the differential of the word with three copies of $a^2$.

```wl
bracket = CanonicalLieBracket[cycle, cycle, pairing];
{bracket =!= 0,
 bracket === 2/3 TwistedDifferential[m, CyclicWord[{a^2, a^2, a^2}]]}
```

<!-- => {True, True} -->

The bracket is nonzero as a cyclic cochain.
The second equality gives a primitive for it, so the self-bracket of the class in reduced string topology is zero.
