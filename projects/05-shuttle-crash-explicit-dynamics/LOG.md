# Solver Log — Shuttle Crash, Explicit Dynamics

Two Autodyn explicit runs. Transcribed from `artifacts/`.

| System | Scenario | Model summary | Cycle trace |
|---|---|---|---|
| `SYS` | Landing-surface impact | `SYS-landing-admodel.prt` | `SYS-landing-cycle-trace-every100.log` |
| `SYS-1` | Wall impact | `SYS-1-wall-admodel.prt` | `SYS-1-wall-cycle-trace-every100.log` |

> The raw `admodel.log` files are ~780 KB each — one line per cycle for 5,000+
> cycles. The committed traces are **decimated to every 100th cycle** with the
> final cycles appended, which preserves the time-step history without the bulk.

## Run environment

| | |
|---|---|
| Product | Ansys Autodyn 2026 R1 |
| License feature | `explicit_basic` |
| License type | Academic Student |
| Solver | `EXPLICIT` |
| Run date | 2026-08-05 |

---

## System A — `SYS` (landing)

### Model

```
TOTAL NUMBER ELEMENTS:       27249
TOTAL NUMBER NODES:          27309
```

| Part | Elements | Element type |
|---|---:|---|
| 1 Land | 7,370 | Shell 4 |
| 2 Deck | 354 / 51 | Shell 4 / Shell 3 |
| 3 Rudder | 224 / 22 | Shell 4 / Shell 3 |
| 4 Engine | 574 | Shell 4 |
| 5 Body | 18,099 / 555 | Shell 4 / Shell 3 |

Materials: `Aluminum Alloy NL`, `RIGID-Concrete NL`. Erosion: `None`.
Contact: `BONDED` — 6 connections, 30 nodes.

### Setup warning

```
WARNING There are 3 bonded connections where none of the Candidate nodes found
a Target face. A node will be bonded to the closest face only and this may
therefore result in non-bonded nodes. Please consider adjusting the Maximum
Offset, Scoping or the
```

Half the bonded connections degraded to closest-face fallback. Carried forward
as an open issue — see [`README.md`](README.md#known-issue--unbonded-nodes-in-system-a).

### Time-step history

```
Cycle:  0, Time: 0.000E+00s, Progress:  0.00%, Time Inc.: 5.642E-08s @ element 7456 in Part Deck
Cycle:  1, Time: 6.206E-08s, Progress:  0.01%, Time Inc.: 6.206E-08s @ element 7456 in Part Deck
Cycle:  5, Time: 3.789E-07s, Progress:  0.04%, Time Inc.: 9.086E-08s @ element 7456 in Part Deck
Cycle: 10, Time: 9.891E-07s, Progress:  0.10%, Time Inc.: 1.463E-07s @ element 7456 in Part Deck
Cycle: 13, Time: 1.522E-06s, Progress:  0.15%, Time Inc.: 1.948E-07s @ element 7456 in Part Deck
Cycle: 14, Time: 1.718E-06s, Progress:  0.17%, Time Inc.: 1.963E-07s @ element 7456 in Part Deck
...
Cycle: 5326, Time: 1.000E-03s, Progress: 100.00%, Time Inc.: 1.787E-07s @ element 7456 in Part Deck
```

The stable increment climbs from 5.642 × 10⁻⁸ s at cycle 0 to 1.963 × 10⁻⁷ s by
cycle 14 — a 3.5× rise in the first 14 cycles — then plateaus. That early ramp
is Autodyn relaxing off its conservative initial estimate; the plateau is the
true Courant limit of the model.

**Element 7456 in part `Deck` controls the time step for the entire run** — from
cycle 0 through cycle 5,326. A single element is throttling the whole
simulation. Refining or re-shaping that one element is the highest-leverage
speed-up available here.

By the end the increment has eased slightly to 1.787 × 10⁻⁷ s (−9% off the
plateau), consistent with mild compressive deformation of the controlling
element during impact.

### Estimated-time behaviour

Autodyn's own remaining-time estimate collapsed rapidly as the step stabilised:

| Cycle | Est. clock remaining |
|---:|---|
| 2 | 1.2 hrs |
| 3 | 47.7 mins |
| 5 | 29.2 mins |
| 10 | 14.1 mins |
| 18 | 7.4 mins |

### Completion

```
Cycle: 5325, Time: 9.999E-04s, Progress:  99.99%
Cycle: 5326, Time: 1.000E-03s, Progress: 100.00%
```

**5,326 cycles to 1 ms. Ran to completion.**

---

## System B — `SYS-1` (wall)

### Model

```
TOTAL NUMBER ELEMENTS:        7479
TOTAL NUMBER NODES:           7546
```

| Part | Elements | Element type |
|---|---:|---|
| 1 Deck | 62 / 32 | Shell 4 / Shell 3 |
| 2 Rudder | 47 / 28 | Shell 4 / Shell 3 |
| 3 Engine | 108 / 3 | Shell 4 / Shell 3 |
| 4 Body | 2,938 / 205 | Shell 4 / Shell 3 |
| 5 Wall | 4,056 | Shell 4 |

Materials: `Aluminum Alloy NL`, `RIGID-Concrete NL`. Erosion: `None`.

### Completion

```
Cycle: 5108, Time: 1.000E-03s, Progress: 100.00%, Time Inc.: 2.153E-07s @ element 151 in Part Rudder
Cycle: 5109, Time: 1.000E-03s, Progress: 100.00%, Time Inc.: 2.153E-07s @ element 151 in Part Rudder
```

**5,109 cycles to 1 ms. Ran to completion.**

Here **element 151 in part `Rudder`** is the controlling element, at a stable
increment of 2.153 × 10⁻⁷ s — 20% larger than System A's. That larger step is
why B needed only 4% fewer cycles despite being a 3.6× smaller model: cycle
count is set by the smallest element, not by model size.

## Cross-run comparison

| | `SYS` (landing) | `SYS-1` (wall) |
|---|---:|---:|
| Elements | 27,249 | 7,479 |
| Nodes | 27,309 | 7,546 |
| Cycles to 1 ms | 5,326 | 5,109 |
| Final time increment | 1.787 × 10⁻⁷ s | 2.153 × 10⁻⁷ s |
| Controlling element | 7456 (`Deck`) | 151 (`Rudder`) |
| Setup warnings | 3 unbonded connections | none recorded |

## Output

| System | Files | Size each |
|---|---|---:|
| `SYS` | `admodel_1047/2115/3188/4256/5326.ad` | ~22 MB |
| `SYS` | `admodel_0.ad` | 1.8 MB |
| `SYS-1` | `admodel_1006/2031/3060/4072/5109.ad` | ~4.7 MB |
| `SYS-1` | `admodel_0.ad` | 705 KB |

Five result snapshots per case, plus the initial state. None committed.

## Status

**Both solved.** Each reached 100.00% of the 1 ms end time.
System A carries an **open setup issue** (unbonded connections) that should be
resolved before its results are relied on quantitatively.
