+++
id = "3cacc8e1"
title = "The sketched GGN is exact on a quadratic"
created = 2026-11-30T21:10:38Z
updated = 2026-11-30T21:10:38Z
tags = ["ggn"]
aliases = []
+++
# The sketched GGN is exact on a quadratic

The strongest check of a sketch needs no reference implementation. Take a loss that
is exactly quadratic in the parameters, so its second-order Taylor expansion is
exact:

```typst
c(theta + delta) = c(theta) + nabla c^top delta + 1/2 delta^top G delta.
```

For a linear model under a mean squared error, $G$ is both the Hessian and the GGN
([[e28dd9f2|The GGN is the Hessian of the linearized model]]). Put
$delta = epsilon Theta z$:

```typst
c(theta + epsilon Theta z) = c(theta) + epsilon C^top z + epsilon^2 / 2 z^top tilde(G) z,
```

with $C = Theta^top nabla c$ and $tilde(G) = Theta^top G Theta$. Every quantity on
the right is a field of the sketch, so the identity is checkable to rounding without
forming $J$, $H$ or $G$.

`test_sketch.ml` does exactly this (`test_quadratic_expansion`): it steps the
parameters by $epsilon Theta z$ for a few $epsilon$, compares the measured loss with
the sketch's model, and requires agreement to $10^(-9)$ relative. The same idea
drives the optimizer suite: with no damping and unit learning rate, a Newton step on
a quadratic must *annihilate* the sketched gradient at the new parameters, so the
next sketch of the same subspace has $C approx 0$. That single property exercises
the SVD solve, the damping, the lane contraction and the parameter shift together
([[7eb25317|The four test suites]]).

The identity also says what "exact" means for a nonlinear loss. The sketch is exact
for the quadratic model inside the subspace, not for the loss; the loss's cubic and
higher terms are what the model misses. In the figure below, the quadratic model
tracks the true loss closely near the current iterate ($epsilon = 0$), but by the
full Newton step ($epsilon = 1$) it overshoots — predicting a minimum an order of
magnitude below the true loss, a relative error past 90%. That is why the Lorenz
loop steps with $eta = 0.3$ rather than $eta = 1$, staying where the quadratic
approximation still holds ([[d48209f0|The SOFO loop in the Lorenz example]]).

![The second-order model along the Newton path at the initial parameters of the Lorenz network. (a) The measured loss (solid) and the sketch's quadratic model (dashed); the dotted line marks the full step ε = 1. (b) The relative error of the model, small near ε = 0 and large by ε = 1.](figures/subspace-model.svg)

The test's value is that it is reference-free: it cannot pass because the sketch and
the reference make the same mistake. It can only pass if the sketch's own arithmetic
is consistent with the loss's.
