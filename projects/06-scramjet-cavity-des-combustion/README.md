# Detached Eddy Simulation of Supersonic Combustion in a Cavity-Based Scramjet Combustor

Transient DES of reacting supersonic flow through a cavity flameholder, solved in
Ansys Fluent. The cavity is the flame-stabilisation mechanism: at scramjet
through-flow speeds a free flame is blown out, so a recirculation cavity is used
to trap hot products long enough to sustain ignition.

| | |
|---|---|
| **Project file** | `Detached Eddy Simulation (DES) of Supersonic Combustion Process of a Cavity Based Scramjet Combustor.wbpj` |
| **Solver** | Ansys Fluent 2026 R1 (`v261`) |
| **Turbulence model** | SST k-ω DES (Detached Eddy Simulation) |
| **Combustion model** | Species transport, finite-rate chemistry |
| **Time formulation** | Transient / unsteady |
| **Dimensionality** | 2D |
| **Last saved** | 2026-08-21 05:21:46 UTC |

## Why DES here

DES is a hybrid: it runs RANS in the attached boundary layers, where full LES
would be ruinously expensive, and switches to LES in separated regions where the
large eddies actually matter. A cavity flameholder is almost the textbook case
for it — the shear layer spanning the cavity mouth and the recirculation inside
are exactly the unsteady separated structures RANS smears out, and they are what
governs whether the flame holds.

The settings file confirms the hybrid blending constants are active:
`des-cdes`, `sst-des-cdes-i`, alongside the SST closure terms (`sst-sig-k`,
`sst-sig-w`, `sst-beta-i`, `sst-ca`, `sst-ce`, `sst-production-limiter`,
`sst-kato-launder`) and `spalart-allmaras-kappa`.

## Workbench schematic

| Cell | System | Directory |
|---|---|---|
| A | Fluid Flow (FLUENT) | `FFF` |

Full cell chain present: `DM` (geometry) → `MECH` (meshing) → `Fluent`
(setup/solution) → `Post` (CFD-Post).

## Mesh

Read from `FFF.msh` (see `artifacts/Fluent-Solution.trn`):

```
26966 nodes, binary.
  946 nodes, binary.
54403 2D interior faces, zone 1, binary.
   70 2D velocity-inlet faces, zone 5, binary.
    1 2D mass-flow-inlet faces, zone 6, binary.
   73 2D pressure-outlet faces, zone 7, binary.
  802 2D wall faces, zone 8, binary.
27438 quadrilateral cells, zone 2, binary.
```

| Quantity | Value |
|---|---:|
| Nodes | 26,966 (+946) |
| Cells | 27,438 quadrilateral |
| Interior faces | 54,403 |
| Wall faces | 802 |

An all-quad 2D mesh — the right choice for a DES, since quad cells align with
the flow direction and keep numerical diffusion low along the shear layer.

## Named zones

| Zone | Type | Purpose |
|---|---|---|
| `inlet` | velocity-inlet | Main supersonic air stream |
| `mass_flow_inlet` | mass-flow-inlet | Fuel injection port (single face) |
| `outlet` | pressure-outlet | Combustor exit |
| `wall-cavityys` | wall | Combustor and cavity walls |
| `cavityys` | fluid | Fluid domain |
| `interior-cavityys` | interior | Interior face zone |

The fuel port being a **single face** is worth flagging: injection is resolved by
one cell face, so the near-field fuel jet is not resolved at all. Mixing
downstream of the injector will be dominated by numerical rather than physical
diffusion in that region.

## Physics setup

| Setting | Value |
|---|---|
| Density | `ideal-gas` (compressibility active — mandatory at supersonic Mach) |
| Species model | Species transport, enabled |
| Reaction model | `finite-rate` |
| Species list | `ch4`, `h2`, `o2`, `h2o`, `co2` |
| Supersonic treatment | `supersonic-switch? #t`, `supersonic? #t` |
| Unsteady statistics | Enabled (`unsteady-statistics`) |
| Particle tracking | `unsteady-tracking` |

**On the species list:** the setup carries both `ch4` and `h2` as fuel species.
Hydrogen is the conventional scramjet fuel (its ignition delay is short enough
for millisecond residence times); methane appears in the list as well. Which is
actually injected depends on the mass-flow-inlet composition — read
`species-in-mole-fractions` in the case file before reporting the fuel.

**Finite-rate chemistry, not eddy-dissipation.** Finite-rate solves the Arrhenius
kinetics directly rather than assuming mixing-limited burning. That is the
correct choice for supersonic combustion, where the flow timescale and the
chemical timescale are genuinely comparable — but it is also stiff and expensive,
and it is what makes this the costliest run in the repository.

## Temperature values in the setup

The settings file contains this set of constant-temperature entries:

```
temperature (constant . 298.15)     temperature (constant . 2239)
temperature (constant . 126.2)      temperature (constant . 2686)
temperature (constant . 132.3)      temperature (constant . 3395)
temperature (constant . 154.58)     temperature (constant . 6330)
temperature (constant . 647.14)     temperature (constant . 32.98)
```

These are a mix of boundary conditions and **material property constants** — the
low values (32.98 K, 126.2 K, 132.3 K, 154.58 K, 647.14 K) are the critical
temperatures of H₂, N₂, CO, O₂ and H₂O respectively, from Fluent's material
database, not flow conditions. Do not read them as boundary temperatures. Two
mass-flow entries are recorded: `1` and `1.2`.

## Run status

`artifacts/Fluent-Solution.trn` covers the **setup and mesh-reading session**
(21:40:22, 20 Aug 2026), ending at:

```
"Updating Setup cell..."
"Updating Solution cell..."
```

The data file present is `FFF-1-00000.dat.h5` — **iteration 00000**, i.e. the
initialised state. Together with `SolutionMonitor.gz` (39 KB) this indicates the
case was fully set up and initialised, with the transient solve either not run
to a converged statistical steady state or not retained. Treat this project as
**a validated setup rather than a completed result set.**

## Hardware (from the transcript)

| | |
|---|---|
| Host | `LAPTOP-3LAU7EE6` |
| CPU | AMD Ryzen 7 7445HS w/ Radeon 740M Graphics |
| Cores used | 1 of 12 |
| MPI | Intel |
| Fluent build | Feb 2 2026 16:37:12 EST |

**Running 1 core of 12** is the single biggest performance issue in this
repository. A stiff finite-rate DES is exactly the workload that scales well
across cores; enabling parallel would give close to an order-of-magnitude
speed-up and is very likely why the transient solve was not carried further.

## Reproducing

1. Open the `.wbpj` in Ansys Workbench 2026 R1.
2. Re-attach geometry and mesh (the `_files` payload is not committed).
3. **Set Fluent to parallel** — 10–12 processes — before launching the solution.
4. Initialise, then run the transient solve; enable unsteady statistics
   averaging only after the flame has stabilised.

See [`LOG.md`](LOG.md) for the session transcript.
