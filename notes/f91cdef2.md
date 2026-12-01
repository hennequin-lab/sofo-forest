+++
id = "f91cdef2"
title = "The RNN in the Lorenz example"
created = 2026-11-30T21:10:38Z
updated = 2026-11-30T21:10:38Z
tags = ["rnn"]
aliases = []
+++
# The RNN in the Lorenz example

The recurrent step is a linear skip plus a one-hidden-layer MLP on the state and a
bias:

```ocaml
let step (theta : _ P.t) x =
  let open Nx.Infix in
  let bs = dim 0 x in
  (x *@ theta.a)
  + (relu
       (concatenate ~axis:1 [ x; ones_at (beside x) float32 [| bs; 1 |] ] *@ theta.c)
     *@ theta.w)
```

With a batch of $n$ states $z$ of shape $[n; 3]$, the parameters are $A : [3; 3]$,
$C : [4; 400]$ and $W : [400; 3]$. The skip $z A$ is a learned linear map; the
nonlinear branch is $op("relu")([z, 1] C) W$. The bias is the appended column of ones,
not a separate parameter, hence $C$'s four rows. The initialization sets
$A = I$ and draws $C$ and $W$ small; $A$ is trained like everything else.

The rollout is a `Rune.scan` over $31 = "horizon" - 1$ zero rows, with the state as
the carry and no per-step output:

```ocaml
let forward ~horizon theta x0 =
  Rune.scan Ptree.tensor Ptree.tensor Ptree.unit
    (fun x _t -> step theta x, ())
    ~init:x0
    (zeros_at (beside x0) float32 [| horizon - 1 |])
  |> fst
```

The rows are zeros because the step ignores them; they exist to give the scan a
length. The result is the state at step 31, and the objective is
`Sofo.mse ~w:(scalar_like pred Float.(1. /. of_int horizon)) ~target:xf pred`. The
weight is a constant scaling of the loss and of its curvature
([[be8dd3fd|Mean squared error has constant curvature]]).

Two properties of the step matter for the sketch. Its only nonlinearity is `relu`,
which is piecewise linear, so the tangent of a step is a step with the same active
set; and its parameters enter linearly, so the tangent of the rollout is the
rollout's linearization, computed by the scan's forward derivative
([[5df2536d|The tangent of a scan is a scan]]).

The architecture is the paper's small Lorenz network, not a generic RNN cell. It is
deliberately small: 2809 parameters, a three-dimensional state, 400 hidden units.
The example is a demonstration of the optimizer, not a benchmark of the model
([[e93ffbb2|The Lorenz endpoint task]]).
