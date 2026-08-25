# Payload Structure — Modal (Vibrational) Analysis

Free-vibration analysis of a spacecraft payload structure, extracting the first
eight natural frequencies and mode shapes. This is the standard first step in
qualifying a payload against a launch-vehicle vibration environment.

| | |
|---|---|
| **Project file** | `Vibrational Analysis of a Payload Structure.wbpj` |
| **Solver** | Ansys Mechanical APDL (Modal) |
| **Ansys release** | 2026 R1 (framework build `26.1.174.0`) |
| **License feature** | Ansys Mechanical Enterprise Academic Student |
| **Eigensolver** | Symmetric Block Lanczos |
| **Normalisation** | Mode shapes normalised to the mass matrix |
| **Last saved** | 2026-08-10 16:48:51 UTC |

## Workbench schematic

| Cell | System | Directory |
|---|---|---|
| A | Modal (ANSYS) | `SYS` |

## Model

**Mesh**

| Quantity | Value |
|---|---|
| Nodes | 56,976 |
| Elements | 33,823 |

**Element formulation**

| Element | Role |
|---|---|
| `SOLID187` | 10-node quadratic tetrahedron — primary structure |
| `SOLID186` | 20-node quadratic hexahedron — regular regions |
| `CONTA174` / `TARGE170` | Nine surface-to-surface contact pairs between assembled components |
| `SURF154` | Surface effect elements |

Nine contact pairs is a lot for a modal analysis and is worth noting: in a
linear modal solve, contact is linearised about the initial state, so any
nonlinear contact is treated as bonded or as a fixed linear stiffness. If any
of those interfaces can gap or slip in service, the real structure will be
softer than this model predicts.

**Materials**

| Material | Typical role |
|---|---|
| `CFRP` | Carbon-fibre reinforced polymer — panels and struts |
| `Aluminium Honeycomb` | Sandwich panel core |
| `Aluminum Alloy` | Fittings and brackets |

A CFRP-faced aluminium-honeycomb sandwich is the canonical spacecraft panel
construction — very high specific stiffness, which is exactly what drives modal
frequencies up and away from launch-vehicle excitation.

## Loading and boundary conditions

- **Fixed support** — `D,ALL,ALL`. This is a constrained (fixed-base) modal
  analysis, so the six rigid-body modes are suppressed and mode 1 is a genuine
  elastic mode.

## Results — natural frequencies

Extracted by Block Lanczos (`artifacts/SYS-modal-solve.out`):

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

| Mode | Frequency (Hz) | Gap to previous |
|---:|---:|---:|
| 1 | 24.36 | — |
| 2 | 29.64 | +5.28 Hz (+21.7%) |
| 3 | 30.07 | +0.43 Hz (+1.4%) |
| 4 | 388.34 | +358.27 Hz (+1191%) |
| 5 | 392.84 | +4.50 Hz (+1.2%) |
| 6 | 405.16 | +12.32 Hz (+3.1%) |
| 7 | 446.34 | +41.18 Hz (+10.2%) |
| 8 | 462.43 | +16.09 Hz (+3.6%) |

### Reading the spectrum

The frequencies fall into **two sharply separated clusters**:

- **Modes 1–3: 24–30 Hz.** A tight low-frequency group. These are the global
  modes — the whole payload swaying and twisting on its mounting interface.
  Modes 2 and 3 are only 1.4% apart, which usually indicates a near-symmetric
  structure with a degenerate pair of orthogonal bending modes.
- **Modes 4–8: 388–462 Hz.** A second cluster more than a decade higher. These
  are local modes: individual panels and brackets flexing.

The **13× gap between mode 3 and mode 4** is the headline. It says the global
stiffness of the mounting interface and the local stiffness of the panels are on
completely different scales — characteristic of a stiff sandwich-panel payload
on a comparatively compliant mount.

### Why the first mode matters

Launch vehicles typically impose a minimum-frequency requirement on payloads
(commonly in the 20–35 Hz range for the primary lateral/axial modes, though the
exact figure is vehicle-specific and set by the user's manual for the launcher in
question). At **24.36 Hz**, mode 1 sits inside that band rather than safely above
it. Before treating this as qualified, check the number against the actual
launcher's stiffness requirement — and note that the nine linearised contact
pairs above mean this figure is more likely an **over**-estimate of the real
first mode than an under-estimate.

### What is missing

The log includes a participation-factor calculation, but only 8 modes were
extracted. For a launch-loads assessment the usual acceptance criterion is
**≥ 90% cumulative effective mass in each of the three translational
directions**. With the mode-4 jump to 388 Hz, whether modes 1–3 alone capture
90% of the mass is the question to answer next — extract more modes and read the
cumulative effective-mass ratios.

## Reproducing

1. Open the `.wbpj` in Ansys Workbench 2026 R1.
2. Re-attach geometry (the `_files` payload is not committed).
3. Update the Modal system.

See [`LOG.md`](LOG.md) for the solver run.
