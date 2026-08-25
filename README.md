# Ansys Aerospace Simulations

Six Ansys Workbench 2026 R1 simulation projects spanning structural, modal,
stability, impact and reacting-flow analysis of aerospace structures.

Each project folder contains the Workbench project file, a `README.md`
describing the model and physics, a `LOG.md` transcribing the actual solver run,
and the small text artifacts those documents are drawn from.

## Projects

| # | Project | Solver | Analysis | Status |
|---|---|---|---|---|
| 01 | [Fuselage — Static Structural](projects/01-fuselage-static-structural) | Mechanical APDL | Static structural | Solved |
| 02 | [Fuselage Skin with Stringers — Eigenvalue Buckling](projects/02-fuselage-skin-stringer-buckling) | Mechanical APDL | Linear buckling (Block Lanczos) | Solved |
| 03 | [Composite Block — Static Structural](projects/03-composite-block-static-structural) | Mechanical APDL | Static structural ×2 | Solved |
| 04 | [Payload Structure — Modal](projects/04-payload-structure-modal) | Mechanical APDL | Modal (Block Lanczos) | Solved |
| 05 | [Shuttle Crash — Explicit Dynamics](projects/05-shuttle-crash-explicit-dynamics) | Autodyn | Explicit transient impact ×2 | Solved |
| 06 | [Cavity Scramjet Combustor — DES](projects/06-scramjet-cavity-des-combustion) | Fluent | Transient DES + combustion | Setup only |

## At a glance

| # | Mesh | Key result |
|---|---|---|
| 01 | 68,179 nodes / 34,940 elem | Pressure ramp to ±15.4 kPa, solved in 8.8 s |
| 02 | 47,736 nodes / 37,652 elem | Load multipliers −2684.17 and −2468.49 |
| 03 | 46,682 / 78,030 nodes | Orthotropic Al vs FRP laminate comparison |
| 04 | 56,976 nodes / 33,823 elem | f₁ = 24.36 Hz; modes cluster at 24–30 Hz and 388–462 Hz |
| 05 | 27,249 / 7,479 shell elem | Both cases ran to 1 ms (5,326 and 5,109 cycles) |
| 06 | 27,438 quad cells | SST k-ω DES, finite-rate chemistry, initialised only |

## Common environment

All six projects were built and run on the same setup:

| | |
|---|---|
| Ansys release | 2026 R1 |
| Workbench framework build | `26.1.174.0` |
| Project format version | `25.2.1.0` |
| Platform | Windows x64 |
| Hardware | AMD Ryzen 7 7445HS w/ Radeon 740M, 12 cores |
| License | Academic Student (Mechanical Enterprise / `explicit_basic`) |

## What is and is not committed

**Committed** — everything needed to read, review and understand the work:

- `*.wbpj` — the Workbench project files (57–84 KB each)
- `README.md` / `LOG.md` — per-project documentation
- `artifacts/` — MAPDL `solve.out` files, Autodyn `admodel.prt` model summaries
  and decimated cycle traces, the Fluent session transcript

**Not committed** — the `<project>_files/` solver payloads, roughly **700 MB**
across the six projects:

| Project | `_files` size | Largest single file |
|---|---:|---|
| Space shuttle crash | 271 MB | `admodel_5326.ad` — 22.2 MB |
| Fuselage skin buckling | 152 MB | `file.rdb` — 28.4 MB |
| Composite block | 122 MB | `file.rst` — 68.6 MB |
| Fuselage | 95 MB | `file.rst` — 78.5 MB |
| Payload structure | 39 MB | — |
| Scramjet DES | 21 MB | `FFF.mshdb` — 7.4 MB |

These hold geometry databases (`.agdb`), Mechanical databases (`.mechdb`),
meshes, and solver result files (`.rst`, `.rdb`, `.ad`, `.cas.h5`, `.dat.h5`).
They are excluded deliberately:

- They are **regenerable** — re-solving reproduces them exactly.
- They are **opaque binaries** that Git cannot diff or compress meaningfully;
  every re-solve would add a fresh full copy to history.
- Four files exceed GitHub's 50 MB warning threshold, and the total would make
  cloning slow for anyone who only wants to read the analysis.

### If you need the full projects

A `.wbpj` on its own opens in Workbench with **empty cells** — the geometry,
mesh and results all live in the `_files` directory. Two ways to get a portable,
fully-loaded project:

**Preferred — Workbench archive (`.wbpz`).** In Workbench:
`File → Archive…`, tick *Result/Solution files* if you want results included.
This is Ansys's own portable single-file format and the correct way to hand a
project to someone else.

**Alternative — Git LFS.** If the binaries must live in this repository, see
[`scripts/add-solver-files-lfs.sh`](scripts/add-solver-files-lfs.sh). Note that
GitHub's free LFS tier is 1 GB of storage and 1 GB/month of bandwidth; ~700 MB
would consume most of it immediately.

## Reproducing any project

1. Install Ansys 2026 R1 (or newer — older releases will not open a
   `25.2.1.0`-format project).
2. Open the `.wbpj` in Workbench.
3. Re-attach the geometry to the Geometry cell.
4. Update Mesh → Setup → Solution.

Per-project specifics, including the order in which linked systems must be
solved, are in each project's `README.md`.

## Open issues

Three findings from the logs that are worth acting on:

1. **Project 05, System A** — 3 of 6 bonded connections failed to find a target
   face and fell back to closest-face bonding. Fix the scoping and re-solve
   before using those results quantitatively.
2. **Project 06** — Fluent ran on 1 of 12 available cores. Enabling parallel is
   the prerequisite for actually completing the transient DES.
3. **Project 03** — the two systems being compared have different mesh densities
   (17,017 vs 29,988 elements), so the material comparison is confounded with a
   discretisation effect.

## Redactions

The solver artifacts in `projects/*/artifacts/` are the real files produced by
Ansys, with exactly two substitutions applied before this repository was first
published:

| Original | Replaced with | Where |
|---|---|---|
| Ansys licence/customer number | `XXXXXXXX` | MAPDL banner lines in the six `solve.out` files (34 occurrences) |
| Machine hostname | `WORKSTATION-01` | MAPDL and Autodyn banners, the Fluent transcript, and the project 06 docs that quote it |

No mesh statistics, timings, frequencies, load multipliers, cycle counts or
solver settings were altered. Every number quoted in a `README.md` or `LOG.md`
still matches its artifact byte-for-byte.

Local Windows user paths were deliberately left intact: the repository is
published under that name anyway, so stripping it would achieve nothing.

## Licence

See [`LICENSE`](LICENSE). Note that the licence covers this repository's
documentation and project files only — it does not extend to Ansys software,
which requires its own licence, or to the Ansys material library data embedded
in the engineering-data sets.
