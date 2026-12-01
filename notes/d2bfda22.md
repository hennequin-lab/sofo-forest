+++
id = "d2bfda22"
title = "Marks are made when the loss is traced"
created = 2026-11-30T21:10:38Z
updated = 2026-11-30T21:10:38Z
tags = ["impl"]
aliases = []
+++
# Marks are made when the loss is traced

`Sofo.observe` decides whether to mark by asking whether a sketch is around the call:

```ocaml
let observe ~y ~curv l =
  ...
  if sketching () then mark ~curv y
```

`sketching` is an OCaml effect — a `Sketching` request with a `within_sketch` handler
— so the answer is "is the sketch's map around the code running now", whatever thread
or domain that is. The question is asked once, while the loss is being traced:
[[4da622e8|the mark becomes a rule]] at trace time, and a trace is a value.

That is why the loss handed to a sketch must be uncompiled. A `Rune.jit`ed loss is
traced on its first call; if that trace happens outside a sketch, `sketching ()`
answers false, the program keeps no mark, and every later sketch of that program
returns zero curvature. The failure is quiet: the loss and C are still right, because
C is the tangent of the returned loss and owes nothing to the marks, but the GGN is a
matrix of zeros. [[7160b240|The guards in the solve]] name the case rather than
dividing by a damping of zero — a sketch with no curvature under a relative mode has
nothing to be relative to.

[[d99d0704|sketch_jit]] compiles the loss itself, inside the map it opens, so the
marks are made there and that trap never opens. The same rule explains the other
direction: marks are inert under `Rune.value_and_grad` and under a bare
`Rune.vmap`/`jvp`, because no sketch surrounds them — [[f0e18897|the mark's extent]]
is a property of the handler stack and of nothing else.
[[a73f4013|Blocks add across little losses]]: one mark per little loss, all of them
joining the total the sketch collects, and a mean the caller applies outside a mark
reaches the loss but not the block.
