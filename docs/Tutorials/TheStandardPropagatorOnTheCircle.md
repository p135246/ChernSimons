---
Template: TechNote
Name: TheStandardPropagatorOnTheCircle
Title: The Propagator Jump and Circle Graph Weights
Context: ChernSimons`
Paclet: ChernSimons
URI: ChernSimons/tutorial/TheStandardPropagatorOnTheCircle
Keywords: [circle, Hodge propagator, circular graph integrals, Bernoulli polynomials]
RelatedGuides: [ChernSimons, HodgeDecompositions]
RelatedTutorials: [TheCanonicalIBLAlgebraOfTheCircle]
---

The standard Hodge propagator on the unit circle $S^1=\mathbb{R}/\mathbb{Z}$ jumps when its two arguments meet. We can cut a circular graph at one vertex and integrate over the internal vertices of the resulting path. Does the integrated path still jump as its endpoints meet, and what weight do we obtain by closing it? With volume form $\mathrm{d}x$, we can compute both by integrating polynomials on the two sides of the jump.

## The two sides of the diagonal

For distinct points $x,y$ of $S^1$, set $t=\operatorname{Mod}(y-x,1)$, so that $0<t<1$. In this coordinate the standard propagator is $p(x,y)=t-\tfrac12$. As $y$ approaches $x$ from the two sides, $t$ approaches $0$ or $1$. The cut interval keeps the two limits separate. The open circles mark the boundary values $-\tfrac12$ and $\tfrac12$.

```wl
endpoints = {{0, -1/2}, {1, 1/2}};
Plot[t - 1/2, {t, 0, 1},
  Frame -> True, FrameLabel -> {"Separation t", "p(0,t)"},
  PlotRange -> {{-1/10, 11/10}, {-3/5, 3/5}}, PlotStyle -> Blue,
  Epilog -> {Blue, AbsolutePointSize[10], Point[endpoints],
    White, AbsolutePointSize[6], Point[endpoints]}]
```

## Integrating along the cut graph

Write $b_k(t)$ for the integral along a path with $k$ propagator edges and endpoints $0$ and $t$. Thus $b_1(t)=t-\tfrac12$. To add an edge, integrate over its starting point $u$. Its separation from $t$ is $t-u$ for $u<t$ and $t-u+1$ for $u>t$. This gives two polynomial integrals for each new path kernel.

```wl
addEdge[polynomial_, t_Symbol] := Module[{u, lower, upper},
  lower = Integrate[(polynomial /. t -> u) (t - u - 1/2), u];
  upper = Integrate[(polynomial /. t -> u) (t - u + 1/2), u];
  Expand[(lower /. u -> t) - (lower /. u -> 0) +
    (upper /. u -> 1) - (upper /. u -> t)]];

cutKernels = NestList[polynomial |-> addEdge[polynomial, t], t - 1/2, 5];
cutKernels[[2]]
```

<!-- => -1/12 + t/2 - t^2/2 -->

For $k\ge 2$ the two endpoint values of $b_k$ agree because the last edge has the same periodic kernel at $t=0$ and $t=1$ for every $0<u<1$. The plot shows a jump in the values of $b_1$. To see what happens to that jump under integration, compare the endpoint values of successive derivatives of each polynomial, starting with derivative order zero.

```wl
Table[
  With[{derivative = D[cutKernels[[k]], {t, j}]},
    (derivative /. t -> 0) - (derivative /. t -> 1)],
  {k, 1, 6}, {j, 0, k - 1}]
```

<!-- => {{-1}, {0, 1}, {0, 0, -1}, {0, 0, 0, 1}, {0, 0, 0, 0, -1}, {0, 0, 0, 0, 0, 1}} -->

For the lengths computed here, each additional edge moves the jump up one derivative. For example, $b_2$ is continuous when we identify $t=0$ with $t=1$, and its first derivative has a jump.

## The weights after closing

For $k\ge 2$ we can close the path using its common endpoint value. Translation invariance makes the integral independent of the choice of common endpoint on $S^1$, and the circle has total volume one. The resulting weight is $I_k=b_k(0)$. We compare the exact integrals with the formula $I_k=(-1)^{k+1}B_k/k!$ from the subsection on circular integrals and Bernoulli numbers in *Chern-Simons theory on the circle*.

```wl
cycleIntegrals = Rest[cutKernels] /. t -> 0;
bernoulliValues = Table[(-1)^(k + 1) BernoulliB[k, 0]/k!, {k, 2, 6}];
{cycleIntegrals, cycleIntegrals === bernoulliValues}
```

<!-- => {{-1/12, 0, 1/720, 0, -1/30240}, True} -->

In the two-edge cycle, the two propagators have opposite orientations, so $p(0,u)p(u,0)=-p(0,u)^2$. Integrating gives $-1/12$, the first entry in the list.
