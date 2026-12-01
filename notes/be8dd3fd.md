+++
id = "be8dd3fd"
title = "Mean squared error has constant curvature"
created = 2026-11-30T21:10:38Z
updated = 2026-11-30T21:10:38Z
tags = ["ggn"]
aliases = []
+++
# Mean squared error has constant curvature

For a prediction $y$, target $t$ and optional elementwise weight $w$, the little
loss is

```typst
ell(y) = 1/n sum_i w_i (y_i - t_i)^2,
```

with $n$ the number of elements. Differentiating once gives
$partial ell slash partial y = 2 w (y - t) slash n$, and once more gives

```typst
H = op("diag")(2 w slash n),
```

a diagonal matrix that does not depend on $y$. Without weights it is
$H = (2 slash n) I$, a scale. The sum-squared error is the same with $2w$ instead of
$2w slash n$ ([[7955b0cf|The curvature descriptions are a small algebra]]).

The library derives the value and the curvature from the same reduction, so they
cannot drift apart:

```ocaml
let n = float_of_int (numel y) in
let d = Infix.(y - target) in
let sq = Infix.(d * d) in
match w with
| None -> mean sq, Curv.scale (2.0 /. n)
| Some w ->
  let w = cast (Nx.dtype y) w in
  let two_over_n = Nx.Dtype.of_float (Nx.dtype y) (2.0 /. n) in
  mean Infix.(w * sq), Curv.diag (Rune.detach Infix.(w *$ two_over_n))
```

The `detach` is not cosmetic. The mark is a custom rule, and a rule must not use a
value the differentiation tracks; a weight computed from the prediction would be
such a value, while a weight that is data of the loss is a constant. Detaching it
says so ([[2b74c510|detach says what a rule may capture]]).

Constant curvature is why a linear model under a mean squared error is the natural
test case: its loss is exactly quadratic in the parameters, so the sketch's
second-order model is exact ([[3cacc8e1|The sketched GGN is exact on a quadratic]]).
The Lorenz network uses the same packaged loss with a $1 slash "horizon"$ weight,
which scales both the loss and its curvature
([[f91cdef2|The RNN in the Lorenz example]]).

For a weighted loss the curvature is diagonal but not constant, which is the
difference between `Curv.scale` and `Curv.diag`; the mean over a batch is the
$1 slash n$ in both.
