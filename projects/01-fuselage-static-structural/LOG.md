# Solver Log — Fuselage Static Structural

Transcribed from `artifacts/SYS-static-structural-solve.out`, the MAPDL output
written by the Solution cell of system `SYS`.

## Run environment

| | |
|---|---|
| Product | Ansys Mechanical APDL 2026 R1 (`26.1`) |
| License | Ansys Mechanical Enterprise Academic Student |
| Platform | Windows x64 |
| Job name | `file` |
| Run finished | 23:43:16, 2026-08-04 |

## Preprocessing

```
--- Number of total nodes    = 68179
--- Number of total elements = 34940
ANALYSIS TYPE . . . . . . . . . . . . . . . . . STATIC (STEADY-STATE)
```

Element types instanced: `SOLID187`, `CONTA174`, `TARGE170`.

## Solution timing

| Phase | Elapsed (s) |
|---|---:|
| Obtaining a license | 0.5 |
| Pre-processing (`/PREP7`) | 0.4 |
| Element formation & assembly | 2.7 |
| Equation solver | 2.6 |
| Element result calculations | 3.3 |
| Solution — postprocessing | 0.4 |
| Post-processing (`/POST1`) | 0.0 |
| **Total solution** | **8.8** |
| **Total CP time** | **21.469** |

Equation-solver time (2.6 s) is roughly the same order as element formation
(2.7 s) and result recovery (3.3 s), which is the expected balance for a model
of this size — the run is not solver-bound.

## Diagnostics

The run completed without errors. MAPDL emitted routine `*** NOTE ***` and
`*** WARNING ***` messages during element definition and contact setup; these
are the standard advisories Mechanical produces when contact pairs are built
from a Workbench connection group, not solution failures.

## Output

`file.rst` — 78,512,128 bytes of nodal results. Excluded from version control.

## Status

**Solved.** Static solution converged and results were written.
