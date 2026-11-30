+++
id = "1d8cfdf8"
title = "Four reading paths through the forest"
created = 2026-11-30T21:10:37Z
updated = 2026-11-30T21:10:37Z
tags = ["meta"]
aliases = []
+++
# Four reading paths through the forest

The [[index|forest map]] is a graph, not a book. These paths are the ones that
make sense; each is short and self-contained.

## 1. The five-minute version

[[3c37e763|A sketch is a random subspace of parameter space]] → [[10a9b031|Generalized Gauss-Newton is JᵀHJ]] →
[[cc465574|Batched JVPs carry k tangents through one pass]] → [[5983702c|The damped k×k solve is the whole update]] →
[[e93ffbb2|The Lorenz endpoint task]]. Five notes: what is measured, what it means,
how it is measured, what is done with it, and what it buys.

## 2. For someone who lives in JAX

Start at [[c67926ee|A Jacobian-vector product in one forward pass]], then
[[cc465574|Batched JVPs carry k tangents through one pass]] for the composition that
JAX makes awkward. Read [[daf4eb05|vmap names its axis, so a rule can read its lanes]]
and [[a8825359|A total is a write-only sum the compiler understands]] for the two
primitives with no JAX counterpart, then [[4da622e8|custom_jvp is where a mark becomes a rule]]
and [[f0e18897|The mark's extent is an OCaml effect]] for the plumbing. Finish with
[[8062e74e|What JAX would have made hard]], which collects the argument.

## 3. The implementer's path

The longest path, in dependency order: [[98c82330|The sketch is four nested transformations]] →
[[daf4eb05|vmap names its axis, so a rule can read its lanes]] → [[a8825359|A total is a write-only sum the compiler understands]] →
[[5d173704|Sketch.run, walked through]] → [[c28a8f77|The sketch's float64 waist]] →
[[e089d8e9|gram accumulates ΘΘᵀ one leaf at a time]] → [[16984540|apply and shift: from coordinates to parameters]] →
[[2b61792b|Optim.state is a key and a counter]] → [[d99d0704|sketch_jit takes three input trees]] →
[[5f59e24f|The solve is eager, the sketch and shift compile]] → [[7160b240|Nx.check raises where the matrix lies]] →
[[7eb25317|The four test suites]]. Read [[d2bfda22|Marks are made when the loss is traced]]
before you write your first loss.

## 4. For the recurrent-network person

[[7b590214|Long-horizon RNN training is a memory problem]] →
[[45061fb9|Backpropagation through time has a horizon-sized tape]] →
[[63dae16a|Constant memory in the horizon]] →
[[71c0ad89|Why SOFO suits long-horizon RNNs]] →
[[e93ffbb2|The Lorenz endpoint task]] → [[f91cdef2|The RNN in the Lorenz example]] →
[[d48209f0|The SOFO loop in the Lorenz example]] → [[986f1bdf|Adam on the same objective]] →
[[522da868|Reading the Lorenz comparison]]. The gallery holds the pictures
([[775e9dc5|Gallery of figures]]).

## A note on order

The GGN trail ([[10a9b031|Generalized Gauss-Newton is JᵀHJ]]) and the forward-mode
trail ([[c67926ee|A Jacobian-vector product in one forward pass]]) are independent
until [[2e354d1d|The gradient sketch is the tangent of the loss]]. If you already
know Gauss-Newton, start with the forward-mode notes; if you know JAX, start with
Rune ([[0062f472|Rune is SOFO's implementation language]]).
