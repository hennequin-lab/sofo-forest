# SOFO — a forest of second-order forward-mode optimization

An [EG](https://github.com/hennequin-lab/eg) vault of 70 densely inter-linked atomic
notes and 8 vector [Hugin](https://github.com/raven-ml/raven) figures on SOFO —
sketched second-order optimization with batched forward-mode JVPs — built around
[`sofo`](https://github.com/hennequin-lab/murder/tree/main/packages/sofo) in the
[`murder`](https://github.com/hennequin-lab/murder) monorepo.

SOFO never backpropagates. At each iteration it measures the loss and its
generalized Gauss-Newton curvature along a random $k$-dimensional subspace of
parameter space, solves a damped $k \times k$ system, and steps. The vault explains
why that is a good idea, how forward mode measures it, how the Rune transformations
express it, how the OCaml implementation is put together, and what it buys on the
paper's Lorenz RNN task. The code samples are snippets of the library or of the
Lorenz example, apart from a few short fragments there written out to show a shape,
and every figure is drawn from a real training run.

Published at <https://hennequin-lab.github.io/sofo-forest/>.

## Usage

Preview the vault with live rebuilds:

```sh
eg serve --vault .
```

or validate and build the static site:

```sh
eg check --vault .
eg build --vault .
```

Start at **Map of the SOFO forest** (`index`), follow one of the **Four reading
paths through the forest** (`1d8cfdf8`), or browse all eight drawings in the
**Gallery of figures** (`775e9dc5`).

## Regenerating the Hugin figures (`src/`)

`src/` is a standalone OCaml project using Dune package management (`dune.lock`,
pinning `murder`'s `sofo` and `cmdargs` and inheriting `raven`'s `nx`, `rune`,
`hugin`, `vega` and `ppx_ptree`). It integrates the Lorenz data with its own RK4,
trains a SOFO model and an Adam baseline, and draws the figures and the measured
curves:

```sh
cd src && dune exec ./generate_figures.exe -- -d ../figures -dev amd
eg build --full --vault .
```

On an AMD Radeon AI PRO R9700 GPU (`-dev amd`, matching
`murder/packages/sofo/example/lorenz.ml`), training takes about twelve seconds after
warmup: 600 compiled SOFO iterations at $k = 128$ (5.8 s, 9.6 ms/iter), 8000 compiled
Adam iterations at `lr = 1e-3` (5.6 s, 0.69 ms/iter) for an equal wall-clock
comparison, a fixed validation batch of 1024 snippets, and the curvature spectra at
five checkpoints. Omit `-dev amd` to run on the CPU host instead. Every figure is a
vector SVG with transparent paper and `currentColor` ink, so `eg build` inlines it
into the note page and it adapts to both the dark and light themes.

There is no Python in the vault or in `src/`; the data, the training loops and the
plots are all OCaml.

## Publishing

<https://hennequin-lab.github.io/sofo-forest/> is a GitHub Pages project site served
under `/sofo-forest/`. `.eg/config.toml` sets `base_url = "/sofo-forest/"`, which
`eg build` uses for all internal URLs, and on every push to `main`
`.github/workflows/pages.yml` deploys the committed `site/` directory.

## Shape of the forest

One map, one gallery, one index and six trails:

| trail | tag | trailhead |
| --- | --- | --- |
| the method | `method` | `SOFO in one page` (`bcd5ecc2`) |
| the curvature | `ggn` | `Generalized Gauss-Newton is JᵀHJ` (`10a9b031`) |
| forward mode | `jvp` | `A Jacobian-vector product in one forward pass` (`c67926ee`) |
| Rune | `rune` | `Rune is SOFO's implementation language` (`0062f472`) |
| the implementation | `impl` | `Sketch.run, walked through` (`5d173704`) |
| recurrences and Lorenz | `rnn` | `The Lorenz endpoint task` (`e93ffbb2`) |

70 notes, 444 wikilinks, 0 broken links and 0 orphans. The notes cover the JVP and
batched-JVP primer, the GGN and its little-loss marks, the argument that SOFO suits
long-horizon RNNs, the Rune primitives that make the implementation possible (and
the JAX contrast), the driver's lanes, totals and custom effect, and a walk-through
of the Lorenz experiment with the Adam comparison.
```
