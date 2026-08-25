# Solver Log — Composite Block, Static Structural

Two independent MAPDL runs. Transcribed from `artifacts/`.

| System | Artifact | Finished |
|---|---|---|
| `SYS` | `SYS-static-structural-solve.out` | 01:15:38 |
| `SYS-1` | `SYS-1-static-structural-solve.out` | 01:00:37 |

Note the wall-clock order: `SYS-1` was solved *before* `SYS` on the same night
of 2026-08-04 / 08-05, despite the numbering.

## Run environment

| | |
|---|---|
| Product | Ansys Mechanical APDL 2026 R1 (`26.1`) |
| License | Ansys Mechanical Enterprise Academic Student |
| Platform | Windows x64 |

---

## System A — `SYS`

```
--- Number of total nodes    = 46682
--- Number of total elements = 17017
ANALYSIS TYPE . . . . . . . . . . . . . . . . . STATIC (STEADY-STATE)
```

Element types: `SOLID186`, `CONTA174`, `TARGE170`, `SURF156`.

| Phase | Elapsed (s) |
|---|---:|
| Obtaining a license | 0.5 |
| Pre-processing (`/PREP7`) | 0.2 |
| Element formation & assembly | 9.1 |
| Equation solver | 18.1 |
| Element result calculations | 4.7 |
| Solution — postprocessing | 0.4 |
| **Total solution** | **32.8** |
| **Total CP time** | **52.250** |

## System B — `SYS-1`

```
--- Number of total nodes    = 78030
--- Number of total elements = 29988
ANALYSIS TYPE . . . . . . . . . . . . . . . . . STATIC (STEADY-STATE)
```

Element types: `SOLID186`, `CONTA174`, `TARGE170`, `SURF154`.

| Phase | Elapsed (s) |
|---|---:|
| Obtaining a license | 0.5 |
| Pre-processing (`/PREP7`) | 0.4 |
| Element formation & assembly | 2.5 |
| Equation solver | 11.8 |
| Element result calculations | 0.9 |
| Solution — postprocessing | 0.2 |
| **Total solution** | **15.8** |
| **Total CP time** | **33.562** |

## Timing comparison

| | `SYS` | `SYS-1` |
|---|---:|---:|
| Elements | 17,017 | 29,988 |
| Element formation (s) | 9.1 | 2.5 |
| Equation solver (s) | 18.1 | 11.8 |
| Total solution (s) | 32.8 | 15.8 |

`SYS` has **76% fewer** elements yet took **2.1× longer** to solve. Element
formation alone is 3.6× slower. That inversion is the most interesting thing in
these two logs.

The likely driver is the contact behaviour rather than model size: an
orthotropic material (`AL 5052 (ortho)`) produces a less well-conditioned
stiffness matrix than an isotropic one, and the `SURF156` line-effect elements in
`SYS` are a different load-application scheme from `SURF154` in `SYS-1`. Both
push work into assembly and into the sparse solver. If solve time matters,
`SYS` is the one to profile.

## Diagnostics

Both runs completed without error. Both logs carry the usual Workbench contact
`*** NOTE ***` and `*** WARNING ***` advisories.

## Output

| System | Result file | Size |
|---|---|---:|
| `SYS` | `file.rst` | 68,550,656 B |
| `SYS-1` | `file.rst` | 19,857,408 B |

Neither committed.

## Status

**Solved.** Both systems converged and wrote results.
