---
Template: TechNote
Name: HomologyOfTheDegenerateCircleTwist
Title: A Homology Class in the Degenerate Circle Twist
Context: ChernSimons`
Paclet: ChernSimons
URI: ChernSimons/tutorial/HomologyOfTheDegenerateCircleTwist
Keywords: [circle, cyclic words, twisted homology, degenerate Maurer-Cartan element, exact rank]
RelatedGuides: [ChernSimons, CanonicalLieBialgebra]
RelatedTutorials: [TheCanonicalIBLAlgebraOfTheCircle]
---

Does the circle twist with $m_{1,0}=xyxy^2$ have a nonzero homology class represented by a word with three $x$'s?
We compute the cycles and boundaries among words with three $x$'s and six $y$'s, and test the word $(xy^2)^3$.
The earlier research note *The degenerate stratum of the circle IBL algebra* computes the homology for zero or one $x$ in its main theorem and leaves the higher degrees open.
We use its specialization $h=0$ and $\lambda=1$, with the other Maurer-Cartan components set to zero.
The source is `Research/Artifacts/DegenerateHomology_261019.tex` in the circle paper repository.

## The two maps that determine the answer

Use the circle alphabet with bar degrees $|x|=-1$ and $|y|=0$ and pairing $\langle x,y\rangle=1$.
The twist has no $x^2y$ term, so its coefficient $c_{0,1}$ vanishes.
The paclet checks the Maurer-Cartan equation before we use the twisted differential.

```wl
pairing = GradedPairing[<|x -> -1, y -> 0|>, <|{x, y} -> 1|>];
m = MaurerCartanElement[CyclicWord[{x, y, x, y, y}], pairing];
RelationsQ[m]
```

<!-- => True -->

Write $C_{a,b}$ for the space of cyclic words with $a$ copies of $x$ and $b$ copies of $y$.
The differential brackets with $xyxy^2$ and removes one $x$ and one $y$, so it sends $C_{a,b}$ to $C_{a+1,b+2}$.
Thus the cycles and boundaries in $C_{3,6}$ are determined by the two maps
$$C_{2,4}\xrightarrow{\partial} C_{3,6}\xrightarrow{\partial} C_{4,8}.$$
Every possible primitive of a class in $C_{3,6}$ contributes through its $C_{2,4}$ component, even in the word-length completion.

To list a basis of $C_{a,b}$, choose the positions of the $x$'s and fill the other positions with $y$'s.
[CyclicWord]() chooses one representative of each cyclic orbit with the appropriate sign.
We discard zero words and retain one representative of each remaining orbit, up to sign.

```wl
wordBasis[a_Integer, b_Integer] := wordBasis[a, b] =
  If[Min[a, b] < 0 || a + b == 0, {},
    DeleteDuplicates[
      Cases[Map[positions |-> CyclicWord[
          ReplacePart[ConstantArray[y, a + b], Thread[positions -> x]], pairing],
        Subsets[Range[a + b], {a}]], _CyclicWord | Times[_, _CyclicWord]] /.
      Times[_, word_CyclicWord] :> word]];

previous = wordBasis[2, 4];
current = wordBasis[3, 6];
following = wordBasis[4, 8];
Length /@ {previous, current, following}
```

<!-- => {2, 10, 42} -->

Each matrix column is the differential of one domain basis word, expressed in the codomain basis.
The nullity of the outgoing matrix counts cycles, and the rank of the incoming matrix counts boundaries.
We check that the product of the two matrices is zero and subtract the two ranks from the dimension of $C_{3,6}$.

```wl
coordinates[expression_, basis_List] := With[{polynomial = Expand[expression]},
  Map[word |-> Coefficient[polynomial, word], basis]];

differentialMatrix[domain_List, codomain_List] :=
  If[domain === {} || codomain === {}, {},
    Transpose[Map[word |-> coordinates[TwistedDifferential[m, word], codomain], domain]]];

incoming = differentialMatrix[previous, current];
outgoing = differentialMatrix[current, following];
{MatrixRank[incoming], MatrixRank[outgoing],
 outgoing . incoming === ConstantArray[0, {Length[following], Length[previous]}],
 Length[current] - MatrixRank[incoming] - MatrixRank[outgoing]}
```

<!-- => {2, 7, True, 1} -->

## Find a representative

The three-dimensional kernel contains a two-dimensional space of boundaries.
To test $(xy^2)^3$, check that it is closed, then place its coordinate column beside the incoming columns.
The rank increases precisely when the column lies outside the space of boundaries.

```wl
representative = CyclicWord[Flatten[ConstantArray[{x, y, y}, 3]], pairing];
withRepresentative = Join[incoming, Transpose[{coordinates[representative, current]}], 2];
{TwistedDifferential[m, representative] === 0, MatrixRank[withRepresentative]}
```

<!-- => {True, 3} -->

Thus $(xy^2)^3$ generates the one-dimensional homology in $C_{3,6}$.

## Check the neighboring letter counts

We can repeat the computation with two or three $x$'s and with zero through eight $y$'s.
Each entry uses the complete incoming and outgoing spaces for its counts.
The rows below correspond to two and three $x$'s, and the columns run from zero to eight $y$'s.

```wl
matrixRank[matrix_List] := If[matrix === {}, 0, MatrixRank[matrix]];

homologyDimension[a_Integer, b_Integer] := With[
  {previous = wordBasis[a - 1, b - 2], current = wordBasis[a, b],
   following = wordBasis[a + 1, b + 2]},
  Length[current] - matrixRank[differentialMatrix[previous, current]] -
    matrixRank[differentialMatrix[current, following]]];

Table[homologyDimension[a, b], {a, 2, 3}, {b, 0, 8}]
```

<!-- => {{0, 0, 0, 0, 0, 0, 0, 0, 0}, {0, 0, 0, 0, 0, 0, 1, 0, 0}} -->

Among these counts, only $(3,6)$ contributes to homology.
