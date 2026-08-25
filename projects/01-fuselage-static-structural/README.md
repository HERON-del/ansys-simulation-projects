# Fuselage — Static Structural Analysis

Linear static stress analysis of an aircraft fuselage section under a balanced
pair of opposing surface pressure loads, run in Ansys Mechanical (MAPDL).

| | |
|---|---|
| **Project file** | `fuselage.wbpj` |
| **Solver** | Ansys Mechanical APDL (Static Structural) |
| **Ansys release** | 2026 R1 (framework build `26.1.174.0`) |
| **License feature** | Ansys Mechanical Enterprise Academic Student |
| **Analysis type** | `STATIC (STEADY-STATE)` |
| **Last saved** | 2026-08-04 18:15:03 UTC |

## Workbench schematic

A single analysis system:

| Cell | System | Directory |
|---|---|---|
| A | Static Structural (ANSYS) | `SYS` |

## Model

**Mesh**

| Quantity | Value |
|---|---|
| Nodes | 68,179 |
| Elements | 34,940 |

**Element formulation**

| Element | Role |
|---|---|
| `SOLID187` | 10-node quadratic tetrahedron — fuselage skin and frames |
| `CONTA174` / `TARGE170` | Surface-to-surface contact pairs between assembled bodies |

**Material**

`Aluminum Alloy` from the Ansys Engineering Data library. The engineering data
set carries isotropic elasticity plus an alternating-stress (S-N) fatigue curve
and cyclic strain-hardening constants, so the model is ready for a downstream
fatigue evaluation even though this run is static only.

## Loading and boundary conditions

- **Fixed support** — `D,ALL,ALL` on the restrained region (all DOF).
- **Two opposing surface pressures**, applied as tabular loads ramped over five
  substeps against the analysis time column `0, 1, 2, 3, 4, 5`:

| Time | Pressure A (Pa) | Pressure B (Pa) |
|---:|---:|---:|
| 0 | 0.0 | 0.0 |
| 1 | 6,589.7 | −6,589.7 |
| 2 | 8,786.4 | −8,786.4 |
| 3 | 10,984.1 | −10,984.1 |
| 4 | 13,179.4 | −13,192.3 |
| 5 | 15,375.7 | −15,375.7 |

  The equal-and-opposite sign convention means the two faces are pressed toward
  each other, producing a net crushing/pinching load path rather than an
  internal pressurisation case.

## Results

Nodal results are written to `file.rst` (78.5 MB). That file is **not committed**
— see [the note on solver output](../../README.md#what-is-and-is-not-committed).
To regenerate it, open the project and click **Solve**.

## Reproducing

1. Open `fuselage.wbpj` in Ansys Workbench 2026 R1.
2. The geometry, mesh and results directories (`fuselage_files/`) are not in this
   repository, so Workbench will open the project with empty cells.
3. Re-attach the geometry, then update the Mesh, Setup and Solution cells.

See [`LOG.md`](LOG.md) for the recorded solver run.
