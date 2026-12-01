---
Template: TechNote
Name: TheCanonicalIBLAlgebraOfTheCircle
Title: Which Circle Brackets Survive the Canonical Twist?
Context: ChernSimons`
Paclet: ChernSimons
URI: ChernSimons/tutorial/TheCanonicalIBLAlgebraOfTheCircle
Keywords: [circle, canonical Maurer-Cartan element, Hochschild differential, cyclic words, alphabet, x squared y]
RelatedGuides: [ChernSimons, CanonicalLieBialgebra, BeilinsonDrinfeldFormalism]
RelatedTutorials: [FromASullivanModelToAnIBLAlgebra, HodgeTypeAndTheNondegenerateQuotient, TheStandardPropagatorOnTheCircle]
---

In the canonical twist of the cyclic algebra of $H^*(S^1)$, both $[x,y^2]$ and $[x^3,y^2]$ are nonzero on cochains. Which of them survives in homology? We compute both brackets and look for a primitive. This gives a test we can repeat for other mixed brackets $[x^a,y^b]$.

## Compute the two brackets

The cohomology algebra of the circle is $\Lambda(v)$ with $v$ of degree $1$ and orientation $\mathcal{O}(v)=1$. Its pairing is perfect, so the nondegenerate quotient gives back the same algebra. We label its dual letters by $x$ and $y$, corresponding to $1$ and $v$. The triple product determines the canonical Maurer-Cartan element $x^2y$.

```wl
circle = NondegenerateQuotient[SullivanModel["Circle"]];
pairing = GradedPairing[circle, {x, y}];
m = CanonicalMaurerCartan[pairing];
m[{1, 0}]
```

<!-- => CyclicWord[{x, x, y}] -->

The bracket contracts one $x$ against one $y$. For the words below, every contraction gives the same cyclic word with the same sign. There are two contractions for $[x,y^2]$ and six for $[x^3,y^2]$.

```wl
mixedWord[a_, b_] := CyclicWord[Join[ConstantArray[x, a], ConstantArray[y, b]]];
bracket[a_, b_] := CanonicalLieBracket[mixedWord[a, 0], mixedWord[0, b], pairing];
{bracket[1, 2], bracket[3, 2]}
```

<!-- => {-2 CyclicWord[{y}], -6 CyclicWord[{x, x, y}]} -->

## Find a primitive

The pure words $x^a$ for odd $a$ and $y^b$ are cycles. The twisted differential raises word length by one and preserves the number of $y$ letters. On the mixed words $x^a y^b$ with $a$ odd and $b\ge 1$, it inserts one $x$. To find a primitive for $-6x^2y$, try $-6xy$.

```wl
{TwistedDifferential[m, mixedWord[0, 1]],
 TwistedDifferential[m, -6 mixedWord[1, 1]] === bracket[3, 2]}
```

<!-- => {0, True} -->

The second bracket is therefore a boundary. The first is a nonzero multiple of the length-one cycle $y$. The complex uses words of positive length, so a length-one cycle has no incoming differential.

## Check the same pattern at other lengths

For odd $a\ge 3$ and $b\ge 2$, the bracket is $-ab\,x^{a-1}y^{b-1}$, with primitive $-ab\,x^{a-2}y^{b-1}$. When $a=1$, the bracket is $-b\,y^{b-1}$. A possible primitive would have length $b-2$ and would need to contain $b-1$ letters $y$, which is impossible. The next cell displays the surviving brackets for $b=2,\ldots,5$ and checks every proposed primitive for $a=3,5$ in that range.

```wl
{Table[bracket[1, b], {b, 2, 5}],
 And @@ Flatten[Table[
   TwistedDifferential[m, -a b mixedWord[a - 2, b - 1]] === bracket[a, b],
   {a, {3, 5}}, {b, 2, 5}]]}
```

<!-- => {{-2 CyclicWord[{y}], -3 CyclicWord[{y, y}], -4 CyclicWord[{y, y, y}], -5 CyclicWord[{y, y, y, y}]}, True} -->

These calculations give the mixed brackets on the homology of the canonical algebraic twist. The geometric string bracket on the circle has a separate description in terms of loop winding numbers.
