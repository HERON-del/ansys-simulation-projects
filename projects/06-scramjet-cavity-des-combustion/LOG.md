# Solver Log — Cavity Scramjet Combustor, Fluent DES

Transcribed from `artifacts/Fluent-Solution.trn`.

## Session header

```
Transcript Start Time:  21:40:22, 20 Aug 2026 India Standard Time
Current Directory: "C:\Users\Ayush Aryan"
Build Time: Feb  2 2026 16:37:12 EST
Executable Path: C:/PROGRA~1/ANSYSI~1/ANSYSS~1/v261/fluent/ntbin/win64/fluent.exe
```

## Compute configuration

```
---------------------------------------------------------------------------
ID    Hostname         Core  O.S.         PID    CPU Model Name
---------------------------------------------------------------------------
n0*   LAPTOP-3LAU7EE6  1/12  Windows-x64  20932  AMD Ryzen 7 7445HS w/ Radeon 740M
host  LAPTOP-3LAU7EE6       Windows-x64  33932  AMD Ryzen 7 7445HS w/ Radeon 740M

MPI Option Selected: intel
Selected system interconnect: default
Cortex Process ID: 25348
```

**`Core 1/12`** — one of twelve available cores in use. Flagged as the primary
performance finding for this project.

## Mesh read

Source: `...\wbnew_files\dp0\FFF\MECH\FFF.msh`

```
Buffering for file scan...

   26966 nodes, binary.
     946 nodes, binary.
   54403 2D interior faces, zone  1, binary.
      70 2D velocity-inlet faces, zone  5, binary.
       1 2D mass-flow-inlet faces, zone  6, binary.
      73 2D pressure-outlet faces, zone  7, binary.
     802 2D wall faces, zone  8, binary.
   27438 quadrilateral cells, zone  2, binary.
```

## Domain build

```
Building...
     mesh
     materials,
     interface,
     domains,
     zones,
        wall-cavityys
        outlet
        mass_flow_inlet
        inlet
        cavityys
        interior-cavityys
     parallel,
Done.

Preparing mesh for display...
Done.
```

All six named zones resolved. No mesh-quality errors reported during the build.

## Settings write

```
Writing Settings file "...\dp0\FFF\Fluent\FFF.set"...
        writing rp variables ... Done.
        writing domain variables ... Done.
        writing cavityys (type fluid) (mixture) ... Done.
        writing interior-cavityys (type interior) (mixture) ... Done.
        writing inlet (type velocity-inlet) (mixture) ... Done.
        writing mass_flow_inlet (type mass-flow-inlet) (mixture) ... Done.
        writing outlet (type pressure-outlet) (mixture) ... Done.
        writing wall-cavityys (type wall) (mixture) ... Done.
        writing zones map name-id ... Done.
```

Every zone is written as `(mixture)`, confirming the multi-species mixture
material is active on the whole domain — the species-transport model is
correctly applied everywhere, not just at the injector.

## Session end

```
"Updating Setup cell..."
"Updating Solution cell..."
```

The transcript ends here. It records **setup and initialisation only** — there
is no iteration history, no residual trace, and no time-step advancement in this
log.

## File evidence

| File | Size | Reading |
|---|---:|---|
| `FFF-Setup-Output.cas.h5` | 1,289,353 B | Case after setup, 20 Aug 21:40 |
| `FFF-1.cas.h5` | 1,308,369 B | Case, 21 Aug 10:31 |
| `FFF-1-00000.dat.h5` | 4,441,537 B | Data at **iteration 00000** |
| `FFF.set` | 427,432 B | Full settings — models, materials, BCs |
| `FFF.ip` | 3,073,650 B | Interpolation file, 21 Aug 10:19 |
| `SolutionMonitor.gz` | 39,442 B | Monitor definitions |
| `report.xml` | 20,012 B | Progress report |

The data file suffix `00000` is decisive: the retained solution field is the
**initialised state**, not an advanced one. The case was revisited on 21 Aug
(newer case and interpolation files) but no converged transient data was saved.

## Status

**Set up and initialised; transient solve not completed in the retained data.**

Next steps, in order:

1. Switch Fluent to parallel (10–12 processes). This is the blocking issue.
2. Verify the injected fuel composition at `mass_flow_inlet`.
3. Run the transient solve; enable unsteady statistics averaging only once the
   flame has stabilised in the cavity.
