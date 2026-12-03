+++
id = "bde32ea6"
title = "What the curvature spectrum says"
created = 2026-11-30T21:10:38Z
updated = 2026-11-30T21:10:38Z
tags = ["rnn"]
aliases = []
+++
# What the curvature spectrum says

The sketched GGN is a $k times k$ matrix, and its spectrum is the most informative
object the sketch produces. The figure shows the whitened spectrum at five points of
the Lorenz run, sorted and on a log scale, and the two ends of the spectrum against
the iteration.

![The whitened sketched GGN of the Lorenz network along training. (a) The 128 eigenvalues, sorted, at iterations 0, 10, 50, 200 and 600. (b) The largest and smallest eigenvalues against the iteration, with the damping floor γ = 10⁻⁵ s_max marked.](figures/lorenz-curvature.svg)

Three things are visible. First, the spectrum is **broad**: the top eigenvalue is
around $10^3$ and the bottom around $10^(-4)$ at initialization, a condition number
of order $10^6$. A sketch is not a low-rank approximation in the sense of a few
dominant eigenvalues; it is a compression of a curved problem, and the small
eigenvalues are part of it.

Second, the spectrum **shrinks** as the model fits. The top end falls from about
$10^3$ to a few hundred within the first ten iterations, comes back up to about
$480$ and then flattens near $450$; the whole curve moves down. This is
the curvature of the loss at the current parameters, not a property of the
architecture, and it is why an absolute damping that is right at initialization is
too large later.

Third, the damping is doing real work. The run uses `Relative_from_top 1e-5`, so
$gamma$ is about $10^(-5) s_max approx 4.5 times 10^(-3)$: every mode below that is
suppressed in the solve. The smallest eigenvalues are more than an order of magnitude
below the damping, so the effective rank of the step is well under 128 even though
the sketch has 128 lanes. This is the intended behavior — the poorly resolved
directions are exactly the ones a finite batch and a random subspace get wrong
([[21e2f301|Damping is relative to the curvature]]) — and it is why the solve needs
whitening: without it, the spectrum would be the draw's, not the curvature's
([[8a4ad48d|Whitening the drawn basis]]).

The spectrum also explains why the pseudoinverse is a reasonable alternative
([[427a4141|Three ways to invert the damped spectrum]]): the bottom of the spectrum is
small enough that an undamped inverse would amplify noise, and the damped
pseudoinverse is what sends the unresolved end to zero.
