# Solver Log — Payload Structure, Modal

Transcribed from `artifacts/SYS-modal-solve.out`.

## Run environment

| | |
|---|---|
| Product | Ansys Mechanical APDL 2026 R1 (`26.1`) |
| License | Ansys Mechanical Enterprise Academic Student |
| Platform | Windows x64 |
| Job name | `file0` |
| Analysis label | `wbnew--Modal (A5)` |
| Started | 22:16:21, 2026-08-10 |
| Batch mode | `-b NOLIST`, input copy mode `COPY` |

## Preprocessing

```
--- Number of total nodes    = 56976
--- Number of total elements = 33823
ANALYSIS TYPE . . . . . . . . . . . . . . . . . MODAL
```

Element types instanced: `SOLID187`, `SOLID186`, `CONTA174`, `TARGE170`, `SURF154`.

## Eigensolver settings

```
USE SYM. BLOCK LANCZOS MODE EXTRACTION METHOD
NORMALIZE THE MODE SHAPES TO THE MASS MATRIX
WRITE ALL  ITEMS TO THE DATABASE WITH A FREQUENCY OF NONE
WRITE NSOL ITEMS TO THE DATABASE WITH A FREQUENCY OF ALL
```

Mass-matrix normalisation is the setting that makes the participation factors and
effective-mass ratios meaningful, so the downstream launch-loads numbers are
available from this run.

## Timeline

| Elapsed (s) | Clock | Event |
|---:|---|---|
| 0.125 | 22:16:21 | Job `file0` starts |
| 5.481 | 22:16:21 | MAPDL initialised |
| 5.898 | — | Model routine completed |
| 5.961 | 22:16:22 | Eigensolver setup |
| 6.778 | 22:16:23 | Entering `MODAL` analysis |
| 9.944 | 22:16:26 | Element pass complete |
| 37.442 | 22:16:53 | Frequencies reported; participation-factor calculation begins |

Total wall clock from launch to frequency table: **≈ 37.4 s**.

## Results

```
*** FREQUENCIES FROM BLOCK LANCZOS ITERATION ***

  MODE    FREQUENCY (HERTZ)

    1     24.35988384569
    2     29.64324482197
    3     30.07153230914
    4     388.3393052962
    5     392.8359584976
    6     405.1555112721
    7     446.3393872209
    8     462.4255858582
```

Eight modes requested, eight converged. Frequency range 24.36 – 462.43 Hz.

After the frequency table the log proceeds into:

```
***** PARTICIPATION FACTOR CALCULATION *****  X  DIRECTION
                                              CUMULATIVE   RATIO EFF.MASS
```

— and repeats for Y and Z. Those tables are in the artifact and are the input
to any effective-mass acceptance check.

## Diagnostics

The run completed without error. `*** WARNING ***` entries at elapsed 6.720 s
and 6.849 s occur during contact-element setup and are the standard Workbench
contact advisories.

## Status

**Solved.** Eight modes extracted, mass-normalised, participation factors computed.
