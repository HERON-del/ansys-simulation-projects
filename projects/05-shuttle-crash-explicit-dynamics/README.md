# Space Shuttle Crash Analysis — Explicit Dynamics (Autodyn)

Two explicit transient impact simulations of a shuttle orbiter model: one
against a landing surface, one against a vertical wall. Solved with the Autodyn
explicit solver through the Workbench Explicit Dynamics system.

> **Filename note:** the original project file is spelled
> `Space shutle crash analysis landing and wall.wbpj` ("shutle"). It is kept
> verbatim so the file still matches the user's local Workbench history.

| | |
|---|---|
| **Project file** | `Space shutle crash analysis landing and wall.wbpj` |
| **Solver** | Ansys Autodyn — `EXPLICIT` |
| **Ansys release** | 2026 R1 |
| **License feature** | `explicit_basic`, Academic Student |
| **Simulated duration** | 1.000 × 10⁻³ s (1 ms) per case |
| **Last saved** | 2026-08-05 12:20:48 UTC |

## Why explicit, not implicit

Impact at these timescales is a wave-propagation problem. The stable time
increment is set by the Courant condition — the time a stress wave takes to
cross the smallest element — and here it settles around **1.8–2.2 × 10⁻⁷ s**.
An implicit solver would need equilibrium iterations at every one of those
steps; explicit central-difference integration marches through them without
iterating, which is why 5,000+ cycles are cheap.

## Workbench schematic

Two independent Explicit Dynamics systems:

| Cell | System | Directory | Scenario |
|---|---|---|---|
| A | Explicit Dynamics (AUTODYN) | `SYS` | Landing-surface impact |
| B | Explicit Dynamics (AUTODYN) | `SYS-1` | Wall impact |

## Models

Both models are built entirely from **shell elements** (`Shell 4` quadrilateral
and `Shell 3` triangular), with AD STANDARD hourglass control and a viscous
coefficient of 1.0 × 10⁻¹ throughout.

### System A — `SYS` (landing)

| Part | Shell 4 | Shell 3 | Total |
|---|---:|---:|---:|
| Land | 7,370 | — | 7,370 |
| Deck | 354 | 51 | 405 |
| Rudder | 224 | 22 | 246 |
| Engine | 574 | — | 574 |
| Body | 18,099 | 555 | 18,654 |
| **Total** | | | **27,249 elements / 27,309 nodes** |

The `Land` part (7,370 elements) is the impact surface. `Body` dominates the
orbiter mesh at 68% of all elements.

### System B — `SYS-1` (wall)

| Part | Shell 4 | Shell 3 | Total |
|---|---:|---:|---:|
| Deck | 62 | 32 | 94 |
| Rudder | 47 | 28 | 75 |
| Engine | 108 | 3 | 111 |
| Body | 2,938 | 205 | 3,143 |
| Wall | 4,056 | — | 4,056 |
| **Total** | | | **7,479 elements / 7,546 nodes** |

The orbiter is meshed **~6× coarser** in B than in A (3,143 vs 18,654 body
elements). B trades resolution for turnaround.

## Materials

| Material | Model |
|---|---|
| `Aluminum Alloy NL` | Nonlinear — plasticity active, so permanent deformation is captured |
| `RIGID-Concrete NL` | Rigid concrete for the impact surface / wall |

The `NL` suffix matters: these are nonlinear material models with plastic flow,
not linear-elastic ones. The engineering data set also carries a
`Crack Softening Failure` model for the concrete.

## Settings

| Setting | Value |
|---|---|
| Solver | `EXPLICIT` |
| Erosion | **None** |
| Hourglass control | AD STANDARD |
| Viscous coefficient | 1.0 × 10⁻¹ |
| Contact (A) | `BONDED` — 6 connections, 30 nodes |

### Erosion is off — read results accordingly

With erosion set to `None`, no element is ever deleted, however badly it
distorts. For a 1 ms impact that keeps the energy balance exact and avoids the
mass-loss artefacts erosion introduces. But it also means **the model cannot
represent material actually tearing or breaking away** — severely deformed
elements will keep carrying load and will shrink the stable time step. If the
goal is to visualise structural break-up rather than initial crush response,
erosion needs to be enabled with a strain-based criterion.

## Known issue — unbonded nodes in System A

`SYS/MECH/admodel.log` opens with:

```
WARNING There are 3 bonded connections where none of the Candidate nodes found
a Target face. A node will be bonded to the closest face only and this may
therefore result in non-bonded nodes. Please consider adjusting the Maximum
Offset, Scoping or the ...
```

Three of the six bonded connections failed to find a target face and fell back
to closest-face bonding. Those joints are weaker than intended, and parts may
separate under load in a way the design does not. **This should be fixed before
the System A results are used quantitatively** — increase the Maximum Offset or
re-scope the connections, then re-solve.

## Results

Both cases ran to completion at 1 ms simulated time:

| System | Final cycle | Final time | Progress | Controlling element |
|---|---:|---:|---:|---|
| `SYS` | 5,326 | 1.000 × 10⁻³ s | 100.00% | element 7456, part `Deck` |
| `SYS-1` | 5,109 | 1.000 × 10⁻³ s | 100.00% | element 151, part `Rudder` |

Result states are in `admodel_*.ad` files (five ~22 MB snapshots for A, five
~4.7 MB for B). Not committed.

See [`LOG.md`](LOG.md) for the cycle-by-cycle traces.
