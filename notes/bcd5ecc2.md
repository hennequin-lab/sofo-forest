+++
id = "bcd5ecc2"
title = "SOFO in one page"
created = 2026-11-30T21:10:37Z
updated = 2026-11-30T21:10:37Z
tags = ["method"]
aliases = []
+++
# SOFO in one page

One iteration of SOFO is four lines of mathematics. Draw $k$ random directions
$Theta in RR^(P times k)$ (which [[8a4ad48d|whitening]] turns into an orthonormal
basis); measure the loss, its sketched gradient and its sketched curvature along
them; solve a damped $k times k$ system; step.

```typst
C = Theta^top nabla c, quad tilde(G) = Theta^top J^top H J Theta,
```

```typst
z = U (S + gamma I)^(-1) U^top C, quad theta <- theta - eta Theta z.
```

with $tilde(G) = U S U^top$ the eigendecomposition of the symmetric sketched GGN.
The step is a Newton step inside the subspace: $z$ solves
$tilde(G) z = C$ up to damping, and $Theta z$ is the parameter-space displacement
([[5983702c|The damped k×k solve is the whole update]]).

What is *not* done matters as much. There is no backward pass through the model, no
$P times P$ Hessian, no $d times P$ Jacobian, and no tape over the horizon. The
sketch is one forward pass with $k$ tangent lanes
([[cc465574|Batched JVPs carry k tangents through one pass]]), and the curvature is
assembled from blocks $Y^top H Y$ that little losses mark
([[10a9b031|Generalized Gauss-Newton is JᵀHJ]]). At $P = 2809$ and $k = 128$, the
only matrix the iteration factorizes is $128 times 128$.

![The five stages of one iteration. The sketch and the shift are one compiled Rune program each; the k×k solve between them is eager, because an eager LAPACK or blocked GPU routine is faster than the compiled Jacobi program.](figures/sofo-pipeline.svg)

| quantity | shape | cost |
| --- | --- | --- |
| $Theta$ | $P times k$ | one normal draw per float leaf |
| $Y = J Theta$ | $d times k$ per prediction | batched forward mode |
| $C$ | $k$ | the tangent of the scalar loss |
| $tilde(G)$ | $k times k$ | one block per mark |
| $z$ | $k$ | eager $O(k^3)$ solve |

The API is two calls. Build the compiled sketch once and the compiled shift once;
the loop replays them.

```ocaml
let sketch_step = Sofo.Optim.sketch_jit ~k:128 placement Params.ptree Aux.ptree loss in
let update_step = Sofo.Optim.update_jit placement Params.ptree in
let out = sketch_step ~key:state.Sofo.Optim.key ~aux:data params in
let params, state = update_step ~lr:0.3 ~damping:(`Relative_from_top 1e-5) state params out
```

[[5d173704|Sketch.run, walked through]] opens the first call;
[[2b61792b|Optim.state is a key and a counter]] explains why the loop threads one
state; [[5f59e24f|The solve is eager, the sketch and shift compile]] explains the
split. The measured instance is [[d48209f0|the Lorenz loop]]: on an AMD Radeon AI
PRO R9700 GPU, 600 iterations take 5.8 seconds (9.6 ms each) and reach a validation
loss of $6.1 times 10^(-6)$, against 8000 Adam iterations in 5.6 seconds reaching
$7.3 times 10^(-5)$ ([[522da868|Reading the Lorenz comparison]]).
