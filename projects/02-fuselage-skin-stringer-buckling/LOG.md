# Solver Log — Fuselage Skin with Stringers, Eigenvalue Buckling

Two MAPDL runs, chained. Transcribed from the files in `artifacts/`.

| Stage | Artifact | System |
|---|---|---|
| 1. Prestress | `SYS-static-structural-solve.out` | `SYS` (Static Structural) |
| 2. Eigensolve | `SYS-1-eigenvalue-buckling-solve.out` | `SYS-1` (Linear Buckling) |

## Run environment

| | |
|---|---|
| Product | Ansys Mechanical APDL 2026 R1 (`26.1`) |
| License | Ansys Mechanical Enterprise Academic Student |
| Platform | Windows x64 |
| Run date | 2026-08-12 |

---

## Stage 1 — Static Structural (`SYS`)

Finished 13:56:32.

```
--- Number of total nodes    = 47736
--- Number of total elements = 37652
ANALYSIS TYPE . . . . . . . . . . . . . . . . . STATIC (STEADY-STATE)
```

| Phase | Elapsed (s) |
|---|---:|
| Obtaining a license | 0.5 |
| Pre-processing (`/PREP7`) | 0.9 |
| Element formation & assembly | 1.4 |
| Equation solver | 1.7 |
| Element result calculations | 1.0 |
| Solution — postprocessing | 0.5 |
| **Total solution** | **5.0** |
| **Total CP time** | **16.172** |

## Stage 2 — Eigenvalue Buckling (`SYS-1`)

Job name `file0`, started 13:56:59, eigensolve reported at 13:57:27.

The log records the analysis switching type mid-run — MAPDL replays the static
pass to rebuild the stress stiffness matrix, then re-enters as a buckling solve:

```
line  228:   ANALYSIS TYPE . . . . . . . . . . . . . . . . . STATIC (STEADY-STATE)
line 1028:   ANALYSIS TYPE . . . . . . . . . . . . . . . . . BUCKLING
```

| Phase | Elapsed (s) |
|---|---:|
| Solution — computing | 14.2 |
| **Total CP time** | **21.438** |

### Eigenvalues

```
***** EIGENVALUES (LOAD MULTIPLIERS FOR BUCKLING) *****
         *** FROM BLOCK LANCZOS ITERATION ***

    SHAPE NUMBER   LOAD MULTIPLIER

          1           -2684.1678
          2           -2468.4864
```

Two modes requested, two extracted. Both negative — see the discussion in
[`README.md`](README.md#reading-the-negative-sign).

### Element result calculation breakdown

The eigensolve log itemises result recovery by element type, which is a useful
census of what actually carries the model:

```
   TYPE    NUMBER     ENAME     TOTAL ELAPSED   AVG ELAPSED
      1      5946  SOLID187           0.3918    0.000065887
      2      5147  SOLID187           0.2768    0.000053788
      3      4990  SOLID187           0.2987    0.000059867
      4      5171  SOLID187           0.2504    0.000048415
      5      2109  CONTA174           0.1542    0.000073110
      7      2175  CONTA174           0.1301    0.000059799
      9      2185  CONTA174           0.1220    0.000055829
     11         6  CONTA177           0.0000    0.000000900
     13         6  CONTA177           0.0000    0.000000917
    ...
```

Four `SOLID187` bodies of roughly 5,000 elements each (21,254 total), three
`CONTA174` surface pairs binding them, and a long tail of 6-element `CONTA177`
line-contact definitions — one per stringer attachment.

## Diagnostics

Both runs completed. `*** WARNING ***` entries appear at lines 233, 299, 1035
of the buckling log during element and contact setup; these are Mechanical's
standard advisories for Workbench-generated contact, not failures.

## Output

`file.rdb` (28.4 MB), `file.rst` (21.0 MB and 14.9 MB), and per-mode restart
files `file0.r001`–`file3.r001` (~11 MB each). None are committed.

## Status

**Solved.** Both stages completed; two buckling modes extracted.
