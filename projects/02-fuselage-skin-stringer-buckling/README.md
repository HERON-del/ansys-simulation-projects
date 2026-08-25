# Eigenvalue Buckling — Fuselage Skin with Stringers

Linear (eigenvalue) buckling analysis of a stiffened fuselage skin panel. A
Static Structural system establishes the prestress state; a linked Eigenvalue
Buckling system extracts the critical load multipliers from it.

| | |
|---|---|
| **Project file** | `Eigenvalue Buckling Analysis of a Fuselage Skin with Stringers.wbpj` |
| **Solver** | Ansys Mechanical APDL |
| **Ansys release** | 2026 R1 (framework build `26.1.174.0`) |
| **License feature** | Ansys Mechanical Enterprise Academic Student |
| **Eigensolver** | Block Lanczos |
| **Last saved** | 2026-08-12 08:43:13 UTC |

## Workbench schematic

Two linked systems — this is the standard prestressed-buckling chain:

| Cell | System | Directory | Role |
|---|---|---|---|
| A | Static Structural (ANSYS) | `SYS` | Applies the unit reference load, produces the stress stiffness matrix |
| B | Linear Buckling (ANSYS) | `SYS-1` | Consumes A's solution, solves the eigenvalue problem |

## Model

**Mesh** (shared by both systems)

| Quantity | Value |
|---|---|
| Nodes | 47,736 |
| Elements | 37,652 |

**Element formulation**

| Element | Role |
|---|---|
| `BEAM188` | Stringers — 2-node linear beam with 6 DOF per node |
| `SHELL208` | Axisymmetric shell |
| `SOLID187` | 10-node quadratic tetrahedron — solid regions of the panel |
| `CONTA177` / `CONTA174` / `TARGE170` | Line-to-surface and surface-to-surface contact between stringers and skin |
| `SURF154` | Surface effect elements for pressure application |

The `BEAM188` + `CONTA177` combination is what makes this a genuinely stiffened
panel model rather than a smeared-stiffness approximation: each stringer is a
discrete beam bonded to the skin through line contact, so the eigenmodes can
capture local skin buckling *between* stringers as well as global panel modes.

**Materials**

| Material | Note |
|---|---|
| `2024 T3 Aluminium Alloy` | Classic skin alloy — good damage tolerance |
| `2024 T8511 Aluminium Alloy` | Extruded temper, typical stringer material |
| `Aluminum Alloy` | Ansys library generic |

## Loading and boundary conditions

- **Fixed support** — `D,ALL,ALL`.
- **Reference surface pressure** — `1.98581230440553e-004` (model pressure units)
  applied to face 3. This is deliberately a small *unit-scale* load: in an
  eigenvalue buckling analysis the applied load only sets the reference, and the
  reported multiplier scales it to the critical value.

## Results — buckling load multipliers

From the Block Lanczos eigensolve (`artifacts/SYS-1-eigenvalue-buckling-solve.out`):

```
***** EIGENVALUES (LOAD MULTIPLIERS FOR BUCKLING) *****
         *** FROM BLOCK LANCZOS ITERATION ***

    SHAPE NUMBER   LOAD MULTIPLIER

          1           -2684.1678
          2           -2468.4864
```

| Mode | Load multiplier | Critical pressure (reference × multiplier) |
|---:|---:|---:|
| 1 | −2,684.1678 | −0.5330 |
| 2 | −2,468.4864 | −0.4902 |

### Reading the negative sign

Both multipliers are **negative**. That is not an error — it means the panel does
not buckle under the applied load direction at any positive scale factor, and
that the critical instability occurs with the reference load **reversed**. The
first mode reverses at 2,684× the reference magnitude.

Two consequences worth carrying into any follow-up work:

1. **The load direction as modelled is the stabilising one.** Pressure pushing
   the skin against its stringers stiffens the panel; buckling needs the
   opposite sense (suction, or compressive in-plane load).
2. **Mode 1 and mode 2 are only 8.7% apart** (−2684 vs −2468). Closely spaced
   eigenvalues mean the panel has near-degenerate buckling modes, so the
   real-world critical load is sensitive to imperfections. A linear eigenvalue
   result is an upper bound; a nonlinear post-buckling analysis with seeded
   geometric imperfections would give a more trustworthy allowable.

Only two modes were requested. If the mode shapes matter for design, request
6–10 so the family of local skin modes between stringers is visible.

## Reproducing

1. Open the `.wbpj` in Ansys Workbench 2026 R1.
2. Re-attach geometry (the `_files` payload is not committed).
3. Update **A: Static Structural** first — B cannot solve without A's stress state.
4. Update **B: Eigenvalue Buckling**.

See [`LOG.md`](LOG.md) for both solver runs.
