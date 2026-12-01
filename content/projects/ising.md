+++
title = "Encoding many spins, considering every bit"
description = "Computing project · Statistical physics."
weight = 2
template = "prose.html"
+++

*Computing project · Statistical physics · 2025.*

A Monte Carlo simulation of the Ising model that packs **16 spins into each
64-bit integer** and updates them with bitwise logic (the multi-spin coding of
Jacobs and Rebbi), written in Python and NumPy.

<figure>
<img src="/img/ising-stitched-lattice.png" alt="Seven snapshots of a stitched lattice coarsening from random spins into large domains at βJ = 1" width="1189" height="308" loading="lazy">
<figcaption>A stitched lattice coarsening at βJ = 1.</figcaption>
</figure>

- **Two encodings, one bit layout.** The *parallel* lattice runs 16 independent
  copies at once, for example 16 couplings in one sweep. The *stitched* lattice
  stores 16 sites of a single lattice in each word, spaced so that none are
  neighbours.
- **16× less memory** than a conventional `float64` lattice: 0.5 bytes per site.
- **Metropolis–Hastings and Wolff** cluster updates, in up to 7 dimensions.
- **Checked against exact results:** Onsager's 2D solution and the zero-coupling
  limit.
- **Benchmarked** time, memory and decorrelation. Multi-spin Metropolis is
  faster per spin flip, while Wolff is slower because the bit shifting cancels
  the gain. A 3D proof of concept brackets the literature critical coupling.

<p class="projlink"><a href="https://git.samtee.party/sam-tee/multi-spin-encoding">Code ↗</a> · <a href="https://git.samtee.party/sam-tee/multi-spin-encoding/src/branch/main/report.md">Report ↗</a></p>
