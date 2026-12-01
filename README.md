# 🌀 Chern-Simons Theory

Computable aspects of the Chern-Simons theory proposed in [Cieliebak, Fukaya, Latschev](https://arxiv.org/abs/1508.02741).

> 📖 **[Wolfram Paclet Documentation](https://www.wolframcloud.com/obj/hajek_pavel/DeployedResources/Paclet/ChernSimons)**

Based on the original implementation of the canonical IBL algebra in the Wolfram Notebook Archive notebook [Algebraic Model of String Operations](https://notebookarchive.org/2024-07-6ij9go2).

## Tutorials

Choose a question and evaluate the notebook from top to bottom. In the Wolfram Documentation Center these pages are linked from the Chern-Simons guide.

### Worked tutorials

- [A String Self-Bracket on the Complex Projective Plane](docs/Tutorials/FromASullivanModelToAnIBLAlgebra.md) finds a nonzero reduced loop class and gives a primitive for its self-bracket.
- [Can a Hodge Extension Repair the Degree-Four Quotient?](docs/Tutorials/HodgeTypeAndTheNondegenerateQuotient.md) constructs a coexact primitive and checks that the extra degree-two cohomology class disappears.
- [The Propagator Jump and Circle Graph Weights](docs/Tutorials/TheStandardPropagatorOnTheCircle.md) plots the cut kernel, compares endpoint derivatives, and computes five exact graph weights.
- [Which Circle Brackets Survive the Canonical Twist?](docs/Tutorials/TheCanonicalIBLAlgebraOfTheCircle.md) computes surviving brackets and checks explicit primitives for the others in a finite range.

### Research computations

- [A Homology Class in the Degenerate Circle Twist](docs/Tutorials/HomologyOfTheDegenerateCircleTwist.md) computes the blocks with two or three occurrences of $x$ and up to eight of $y$. It exhibits a cycle with three occurrences of $x$ that survives in homology.

## ⚙️ Installation

```wl
PacletInstall[ResourceObject["https://www.wolframcloud.com/obj/hajek_pavel/DeployedResources/Paclet/ChernSimons"], ForceVersionInstall -> True]
Needs["ChernSimons`"]
```

Requires [Wolfram Engine](https://www.wolfram.com/engine/) 15.0.1 or higher.

## Building the documentation

The editable sources are under `docs/`. In the paper checkout, `BuildDocs.wls` uses the pinned `Resources/MarkdownToNotebook` clone. From a standalone checkout, clone the converter alongside the paclet and select its file explicitly. The command below builds the tutorials and their entry guide.

```sh
git clone https://github.com/WolframInstitute/MarkdownToNotebook.git ../MarkdownToNotebook
git -C ../MarkdownToNotebook checkout 204db7c924ad562757abd13fe390ca56b39a35c3
CHERNSIMONS_MARKDOWN_CONVERTER="$PWD/../MarkdownToNotebook/MarkdownToNotebook.wl" \
  wolframscript -file BuildDocs.wls --tutorials --guides
```

## 📜 Licence

[MIT](https://opensource.org/license/mit) for the code.
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) for the mathematics and the ideas.
