---
Template: TechNote
Name: HodgeTypeAndTheNondegenerateQuotient
Title: Can a Hodge Extension Repair the Degree-Four Quotient?
Context: ChernSimons`
Paclet: ChernSimons
URI: ChernSimons/tutorial/HodgeTypeAndTheNondegenerateQuotient
Keywords: [Hodge decomposition, Hodge type, degenerate subspace, nondegenerate quotient, differential Poincare duality model, counterexample, special propagator]
RelatedGuides: [ChernSimons, HodgeDecompositions]
RelatedTutorials: [FromASullivanModelToAnIBLAlgebra, TheCanonicalIBLAlgebraOfTheCircle]
---

In the degree-four model below, taking the nondegenerate quotient creates a degree-two cohomology class. Can one acyclic extension remove that extra class and give a Hodge decomposition? We find the obstruction, compute the coexact generator of the extended model, and check the cohomology of its quotient.

## Find the extra class

The algebra has basis $1,a,c,a^2$, where $a$ has degree $2$ and $c=\mathrm{d}a$ has degree $3$. The orientation takes the coefficient of $a^2$. The cohomology is spanned by $[1]$ and $[a^2]$. In degree $2$ the coexact subspace would have to be spanned by $a$, but $\langle a,a\rangle=1$. The pairing therefore rules out a Hodge decomposition. [Example 6.3, Hodge decompositions and differential Poincaré duality models](https://arxiv.org/html/2004.07362v4).

```wl
model = SullivanModel["Degree4Obstruction"];
quotient = NondegenerateQuotient[model];
{HodgeTypeQ[model], DegenerateSubspace[model, 3], quotient["Basis"],
 MatrixRank[quotient["Differential"]]}
```

<!-- => {False, {c}, {1, a, a^2}, 0} -->

The cochain $c$ spans the radical in degree $3$. The quotient sets it to zero, so $a$ becomes closed. Its image gives an extra class because the quotient differential is zero.

## Find a coexact primitive after extension

The degree-two Hodge extension adjoins an acyclic pair $s,t$ with $\mathrm{d}s=t$, of degrees $1$ and $2$. The orientation is extended so that $\langle a,t\rangle=1$, while $\langle t,t\rangle=0$ since $t^2=\mathrm{d}(st)$. Thus $a-t/2$ has self-pairing zero and still has differential $c$. The Hodge decomposition should therefore use this vector in degree $2$. With the convention $\mathrm{d}P+P\mathrm{d}=\pi-\mathrm{Id}$, we expect the propagator to send $c$ to its negative.

```wl
extension = HodgeExtension[model, 2];
decomposition = FindHodgeDecomposition[extension];
propagator = SpecialPropagator[decomposition];
{decomposition["Coexact", 2], propagator[c], HarmonicProjection[c, propagator],
 SullivanModelDifferential[-propagator[c], extension] === c}
```

<!-- => {{a - \[FormalY][1]/2}, -a + \[FormalY][1]/2, 0, True} -->

The program denotes the new degree-two element $t$ by `\[FormalY][1]`. The coexact primitive of $c$ is $a-t/2$, and the harmonic projection of $c$ is zero.

## Check the repaired quotient

The extension retracts onto the original model by sending $s$ and $t$ to zero. We now take its nondegenerate quotient and compute its cohomology dimensions.

```wl
repaired = CochainComplexWithPairing[NondegenerateQuotient[extension]];
{HodgeTypeQ[extension], PerfectPairingQ[repaired],
 Normal[HodgeTypeReport[repaired][All, "Cohomology"]]}
```

<!-- => {True, True, <|0 -> 1, 1 -> 0, 2 -> 0, 3 -> 0, 4 -> 1|>} -->

The repaired quotient has a perfect pairing and the original cohomology dimensions. In particular, degree $2$ contributes no class.
