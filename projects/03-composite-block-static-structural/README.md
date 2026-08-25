# Composite Block — Static Structural Comparison

Two parallel Static Structural systems solving the same loading case, used to
compare an orthotropic aluminium construction against a fibre-reinforced polymer
laminate.

| | |
|---|---|
| **Project file** | `Composite block.wbpj` |
| **Solver** | Ansys Mechanical APDL (Static Structural) |
| **Ansys release** | 2026 R1 (framework build `26.1.174.0`) |
| **Analysis type** | `STATIC (STEADY-STATE)` |
| **Last saved** | 2026-08-04 19:46:43 UTC |

## Workbench schematic

Two independent Static Structural systems — a side-by-side material trade study
rather than a linked chain:

| Cell | System | Directory | Nodes | Elements |
|---|---|---|---|---:|
| A | Static Structural (ANSYS) | `SYS` | 46,682 | 17,017 |
| B | Static Structural (ANSYS) | `SYS-1` | 78,030 | 29,988 |

System B is meshed roughly 1.8× finer than A, so the two are **not** a
mesh-independent comparison. Any stress delta between them mixes the material
effect with a discretisation effect. Worth normalising before drawing
conclusions — see [Caveats](#caveats).

## Model

**Element formulation**

| Element | Present in | Role |
|---|---|---|
| `SOLID186` | Both | 20-node quadratic hexahedron — the block body |
| `CONTA174` / `TARGE170` | Both | Surface-to-surface contact pairs |
| `SURF156` | `SYS` | Line-surface effect element |
| `SURF154` | `SYS-1` | Surface effect element for pressure application |

`SOLID186` (quadratic brick) rather than a tetrahedron is the right call here —
hex elements handle the through-thickness bending of a layered block with far
fewer elements and no shear locking.

**Materials**

| Material | Model |
|---|---|
| `AL 5052 (ortho)` | Orthotropic — independent `E_x`, `E_y`, `E_z`, `G_xy`, `G_xz`, `G_yz`, direction-dependent compressive ultimate strengths |
| `FRP Uni Lam (Iso)` | Fibre-reinforced polymer, unidirectional laminate, treated as isotropic |

The pairing is the point of the study: an orthotropic metal against an
isotropically-idealised composite.

## Loading and boundary conditions

- **Fixed support** — `D,ALL,ALL`.
- **Symmetry / roller constraint** — `D,ALL,UY,0` (Y-displacement suppressed).
- **Surface pressure**, applied through `SURF` elements in three components.
  Only the Y-component is non-zero; X and Z are held at 0 throughout:

| Step | Pressure X | Pressure Y (Pa) | Pressure Z |
|---:|---:|---:|---:|
| 1 | 0 | 0.0 | 0 |
| 2 | 0 | 3,823.5 | 0 |
| 3 | 0 | 7,647.1 | 0 |
| 4 | 0 | 11,470.6 | 0 |
| 5 | — | 15,294.1 | — |
| 6 | — | 19,117.6 | — |
| 7 | — | 22,941.2 | — |
| 8 | — | 26,764.7 | — |
| 9 | — | 30,588.2 | — |
| 10 | — | 34,411.8 | — |
| 11 | — | 38,235.3 | — |

A clean 11-point linear ramp to 38,235.3 Pa in uniform increments of
3,823.53 Pa — i.e. the load table is `38235.2941 × n/10`.

## Caveats

- **Mesh densities differ between the two systems** (17,017 vs 29,988 elements).
  Before comparing peak stresses, either re-mesh both to a common element size
  or run a convergence check on each.
- **`FRP Uni Lam (Iso)` is an isotropic idealisation of a unidirectional
  laminate.** A real UD laminate is strongly orthotropic; modelling it as
  isotropic will underpredict the stiffness along the fibre direction and
  overpredict it transversely. For layup-level fidelity, ACP (Ansys Composite
  PrepPost) is the correct tool.

## Results

Nodal results are in `file.rst` — 68.6 MB for `SYS`, 19.9 MB for `SYS-1`.
Neither is committed.

See [`LOG.md`](LOG.md) for both solver runs.
