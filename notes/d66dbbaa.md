+++
id = "d66dbbaa"
title = "Marks survive scan, remat and vmap"
created = 2026-11-30T21:10:38Z
updated = 2026-11-30T21:10:38Z
tags = ["rune"]
aliases = []
+++
# Marks survive scan, remat and vmap

A mark is not required to sit at the top of the loss. It may be inside a
`Rune.scan` over a horizon, inside a `Rune.vmap` over trials, or inside a
`Rune.remat` that recomputes a function in the backward pass. The total's scope
threads each of them.

- **A scan.** The collect's scope owns the fold, so each step's mark contributes its
  own block and the blocks accumulate over the horizon. This is the recurrent case: an
  RNN's loss marks every step's prediction, and the sketched GGN is the sum of the
  per-step blocks ([[a73f4013|Blocks add across little losses]]). `test_compose.ml`
  checks it against per-step blocks built from single-tangent JVPs.
- **A remat.** A function that the backward pass recomputes adds its block once, not
  once per pass over it.
- **A vmap.** Each lane makes the additions of the code it runs; a collect inside the
  map receives its lane's, and a collect outside receives them in order. In the
  sketch the collect is inside the map and the addition does not depend on the lane,
  so every lane's collect holds the same block, the map returns it stacked, and the
  driver takes lane 0
  ([[a8825359|A total is a write-only sum the compiler understands]]).
- **A jit.** A compiled function adds its additions once per call, as the call
  returns, and computes their sums in its program. A long compiled scan therefore
  equals the eager one, which `test_compose.ml` checks at 120 steps.

The one thing a mark cannot survive is a trace that happened without it. A loss
jitted outside a sketch keeps the program from that trace, so a later sketch over it
has no marks and a zero GGN ([[d2bfda22|Marks are made when the loss is traced]]).
`sketch_jit` traces the loss inside the sketch, which is why it is the recommended
entry point for a training loop.

The guarantees are Rune's, not SOFO's. The library relies on the total's semantics
being the same under every construct, and the composition suite is mostly a check
that this is true rather than a check of the arithmetic
([[7eb25317|The four test suites]]).
