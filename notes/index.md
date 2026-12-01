+++
id = "index"
title = "Map of the SOFO forest"
created = 2026-11-30T21:10:37Z
updated = 2026-11-30T21:10:37Z
tags = ["meta"]
aliases = ["index", "forest map", "start here"]
+++
# Map of the SOFO forest

These notes are a working map of **second-order forward-mode optimization** as it is
actually implemented: the algorithm, the generalized Gauss-Newton matrix it sketches,
the forward-mode machinery that measures it, the Rune transformations that make the
measurement expressible, and the Lorenz RNN that shows what it buys. Every note is
atomic; the links are the argument.

SOFO trains a model without ever backpropagating through it. At each iteration it
draws $k$ random directions $Theta$ in parameter space, measures the loss and its
curvature along those directions in **one batched forward pass**, solves a damped
$k times k$ system, and steps. With $k$ far below the number of parameters $P$, the
solve is cheap, the pass is parallel, and the memory is independent of the horizon.
The whole method fits in [[bcd5ecc2|one page]].

## The six trails

| trail | start here | what it gives you |
| --- | --- | --- |
| The method | [[bcd5ecc2|SOFO in one page]] | sketches, the subspace solve, damping, whitening |
| The curvature | [[10a9b031|Generalized Gauss-Newton is JᵀHJ]] | little losses, marks, the GGN algebra |
| Forward mode | [[c67926ee|A Jacobian-vector product in one forward pass]] | JVPs, batched JVPs, why $k$ directions cost one pass |
| Rune | [[0062f472|Rune is SOFO's implementation language]] | lanes, totals, custom rules, effects, compilation |
| The implementation | [[5d173704|Sketch.run, walked through]] | the driver, the state, the two compiled halves |
| Recurrences | [[e93ffbb2|The Lorenz endpoint task]] | long-horizon RNNs and the Adam comparison |

If you would rather be told in which order to read, take one of the
[[1d8cfdf8|four reading paths]]; if you want the flat list,
[[c65b96ad|the index of all notes]] lists everything by cluster. Every drawing is
collected on [[775e9dc5|the gallery page]].

## The five ideas worth carrying away

1. **Curvature along a random subspace is enough**
   ([[3c37e763|A sketch is a random subspace of parameter space]]). A second-order
   step does not need the Hessian; it needs the generalized Gauss-Newton action
   inside a $k$-dimensional subspace, and a random subspace is an unbiased sketch of
   it.
2. **A little loss can mark its own curvature**
   ([[f9078548|A little loss knows its own curvature]]). The model supplies the
   tangents $Y = J Theta$; the loss supplies the small matrix $H$; the block
   $Y^top H Y$ is the GGN, accumulated without ever forming $J$.
3. **Batched forward mode is the engine**
   ([[cc465574|Batched JVPs carry k tangents through one pass]]). A named map around
   a JVP carries all $k$ directions through one primal pass, and the tangent of the
   scalar loss is already the gradient sketch $C$.
4. **Rune has the primitives JAX lacks** ([[8062e74e|What JAX would have made hard]]):
   a map whose lanes a rule can read, a write-only total that survives compilation,
   and a custom rule whose extent is a first-class dynamic scope.
5. **The memory does not grow with the horizon**
   ([[63dae16a|Constant memory in the horizon]]), which is what makes the method
   interesting for RNNs trained over long sequences
   ([[71c0ad89|Why SOFO suits long-horizon RNNs]]).

## Provenance

The method and its Algorithm 1 are Yu, Xia, Ma, Lengyel and Hennequin,
[Second-order forward-mode optimization of recurrent neural networks for
neuroscience](https://openreview.net/forum?id=Pox8jNQOo5), NeurIPS 2024. The "paper"
the notes cite is that one; [[63172539|the notation note]] has the full reference.

The code samples are from `murder/packages/sofo` — `Sofo.Curv`, `observe`, `mse`,
`sse`, `softmax_ce`, `sketch`, and `Sofo.Optim` — and from Raven's `rune` and `nx`.
The figures are vector SVGs drawn by Hugin from the tensors of a real training run
in `sofo-forest/src/generate_figures.ml`; the run's numbers are quoted where a note
needs them. There is no Python in this vault.
