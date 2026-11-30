+++
id = "daf4eb05"
title = "vmap names its axis, so a rule can read its lanes"
created = 2026-11-30T21:10:38Z
updated = 2026-11-30T21:10:38Z
tags = ["rune"]
aliases = []
+++
# vmap names its axis, so a rule can read its lanes

`Rune.vmap ~axis:a f` maps `f` over axis 0, and the name `a` is a first-class value.
Inside the map, three functions read it: `lane_index a x` is the calling lane's
position, `lane_count a` is `Some n` or `None`, and `lanes a x` is **every lane's**
`x`, stacked on a new leading axis.

`lanes` is the one SOFO cannot do without. A mark's rule runs inside one lane of the
sketch's map, and it needs the tangent of the prediction for *all* lanes to form
$Y^top H Y$:

```ocaml
(fun dy ->
   let ys = Rune.lanes Observe.directions dy in
   let rows t = reshape [| dim 0 t; -1 |] t in
   let block = cast float64 Infix.(rows ys *@ transpose (rows (Curv.apply curv ys))) in
   Rune.Total.add curvature block)
```

Semantically, `dy` is the calling lane's tangent and `lanes` gathers the $k$ of them.
Operationally, the tangent is already the whole $k$-lane batch in the batched
representation, so the gather costs nothing: the map carries the lanes and `lanes`
names them. Without a named axis there would be no way to say "all lanes" from
inside a single lane.

A map applied without `~axis` gets a fresh name that no code can read. That is the
right default for a map whose body is a per-example function, and the wrong one for
a map whose lanes a custom rule must observe. The sketch names its axis
`Observe.directions`, and the mark's rule is the only code that reads it.

The name is also part of `Rune.jit`'s key: a compiled call keys on the lane counts
of the named maps its trace asked about, so a function that asks `lane_count` and
one that does not are different programs ([[0a034235|Rune.jit caches per closure]]).
And `lane_count` answers without raising where no map of the name is around, which a
traced rule needs because it may be traced outside the map
([[f18d87ad|A rule runs on values or is traced]]).
