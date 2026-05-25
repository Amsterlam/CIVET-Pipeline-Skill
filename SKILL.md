---
name: civet-pipeline
description: Operate CIVET neuroimaging pipeline projects. Use when Codex needs to work with CIVET, MINC, CBRAIN CIVET outputs, cortical thickness, surface extraction, CIVET QC, CIVET logs/status files, SurfStat/MATLAB vertex-based analyses, R legacy statistics, or average surface template creation. Supports checking environments, validating inputs, generating CIVET commands, auditing outputs, troubleshooting failed or incomplete runs, preparing QC summaries, creating subject id/glim files, and planning statistics or template handoff.
---

# CIVET Pipeline Operator

Use this skill as an operator for real CIVET projects, not only as a documentation lookup. Start from the user's current artifact: source MINC files, a CIVET `targetdir`, a CBRAIN download, logs, QC files, or a statistical analysis folder.

## Task Goals

Support these goals:

- Prepare CIVET inputs and subject id files.
- Check CIVET/MINC/MATLAB/SurfStat/R environment readiness.
- Generate command-line CIVET run commands and CBRAIN checklists.
- Monitor or audit existing CIVET outputs.
- Diagnose `.failed`, `.running`, `.lock`, missing outputs, and log evidence.
- Summarize QC metrics and gather human QC targets.
- Prepare MATLAB/SurfStat or legacy R statistics handoff files.
- Prepare MATLAB/SurfStat descriptive summary plots for single-subject or
  multi-subject age summaries.
- Plan average surface template creation.

## Inputs

Accept any of:

- Source directory containing MINC files named `<prefix>_<id>_t1.mnc`, with optional `_t2.mnc`, `_pd.mnc`, and `_mask.mnc`.
- CIVET output `targetdir` containing subject subdirectories `targetdir/<id>`.
- CBRAIN downloaded Civet Output or CivetVirtual Study directories.
- `logs/`, `verify/`, `QC/civet_<prefix>.csv`, `*_civet_qc.txt`, or `References.txt`.
- A subject list/id file, covariate CSV, or user-provided analysis design.
- A local MATLAB install, SurfStat folder, or user-provided MATLAB startup commands such as `addpath(genpath(...))`.
- User goals such as "run CIVET", "why did it fail", "make QC report", "prepare SurfStat", or "create template".

If the user omits paths, inspect the current directory first and ask only if no likely CIVET artifact can be found.

## Outputs

Prefer concrete artifacts and status reports:

- Environment report.
- Input validation report.
- Generated CIVET command or CBRAIN launch checklist.
- Output audit and troubleshooting report.
- QC report with subject-level flags and human review targets.
- Subject id file.
- Space-delimited SurfStat `.csv` glimfile.
- MATLAB SurfStat single-subject sanity-check, age-analysis, or group GLM template adapted to the study design when requested.
- MATLAB SurfStat descriptive plotting templates for single-subject summaries
  or multi-subject age scatter/summary figures when requested.
- Surface template command plan.

End each operation with this compact shape when useful:

```text
Status:
Evidence:
Problems:
Recommended next step:
Commands generated/run:
Files created:
Human QC needed:
```

## Default Workflow

1. Identify the user's current goal and artifact type.
   - If the user already has CIVET outputs, QC files, logs, or MATLAB/SurfStat artifacts, route from those existing artifacts first.
   - If the user wants to start CIVET from raw inputs, switch immediately to the **from-scratch CIVET run branch** below.
2. If the goal is MATLAB/SurfStat, classify the route before writing code:
   - `single subject` route: one subject folder or one-row glimfile. Produce sanity checks and visualization only.
   - `group` route: multiple observations with explicit design columns. Produce GLM-ready code and only interpret t/RFT/FDR on this route.
   - If the route cannot be inferred from files, ask the user to choose `single subject` or `group`.
   - If the user specifically wants `analyze age` on the `group` route and the intended model is unclear, ask them to choose one of:
     - `basic age effect`
     - `age plus group covariate`
     - `age by gender interaction`
     - `quadratic age`
     - `cubic age`
     - `longitudinal age slope`
3. Run safe read-only inspection before advice:
   - Environment: `scripts/civet_doctor.py`
   - Inputs: `scripts/civet_scan_inputs.py`
   - Outputs/logs: `scripts/civet_scan_outputs.py`
   - QC: `scripts/civet_qc_report.py`
4. Read only the relevant reference file:
   - Inputs and commands: `references/input-preparation.md`, `references/running-civet.md`
   - Outputs and errors: `references/outputs.md`, `references/troubleshooting.md`
   - QC: `references/quality-control.md`
   - MATLAB/SurfStat: `references/statistics-matlab-surfstat.md`
   - R legacy: `references/statistics-r-legacy.md`
   - Surface templates: `references/surface-template.md`
   - Overview and FAQ: `references/pipeline-overview.md`, `references/faq.md`
5. Generate or run the next safe step.
6. Clearly separate evidence from interpretation.

## From-Scratch CIVET Run Branch

If the user's goal is to **start the project by running CIVET from raw MINC inputs**, then the first execution step is terminal + Docker environment setup, followed by `CIVET_Processing_Pipeline`.

Execution order for this branch:

1. Confirm the source MINC directory, prefix, and subject IDs.
2. Make the Docker host/container path mapping explicit.
3. Run CIVET through Docker.
4. Only after that command starts or completes should downstream outputs such as `verify/`, `thickness/`, `surfaces/`, `logs/`, and QC artifacts be expected.

Concrete example for the current project:

```bash
docker run -it --rm \
  --platform linux/amd64 \
  -v /Users/jaydentong/CIVET_Full_Project/Test:/data \
  mcin/civet:2.1.1 \
  CIVET_Processing_Pipeline \
  -prefix mni_icbm \
  -sourcedir /data \
  -targetdir /data \
  -N3-distance 200 \
  -lsq12 \
  -resample-surfaces \
  -thickness tlaplace:tfs:tlink 30:20 \
  -VBM \
  -combine-surface \
  -spawn \
  -run 00100
```

This command belongs at the front of the **from-scratch run** branch because it is the action that creates the CIVET output tree.

When the user wants to run CIVET in Docker, make the host/container path
mapping explicit. Do not leave `/folder`-style placeholders unresolved; show
the host absolute path used in `-v` and the corresponding container path used
by `-sourcedir` and `-targetdir`.

Keep the top-level rule simple in `SKILL.md`:

- `-v <host_absolute_path>:<container_path>` maps the host filesystem into the container
- `-sourcedir` and `-targetdir` must use the container-side path, not the host path

Concrete example for the current project:

```bash
docker run -it --rm \
  --platform linux/amd64 \
  -v /Users/jaydentong/CIVET_Full_Project/Test:/data \
  mcin/civet:2.1.1 \
  CIVET_Processing_Pipeline \
  -prefix mni_icbm \
  -sourcedir /data \
  -targetdir /data \
  -N3-distance 200 \
  -lsq12 \
  -resample-surfaces \
  -thickness tlaplace:tfs:tlink 30:20 \
  -VBM \
  -combine-surface \
  -spawn \
  -run 00100
```

Use `references/running-civet.md` for the longer explanation and alternate
mounting patterns.

## Artifact Routing

Route from the concrete artifact first. Do not load all references up front.

| User provides | First action | Read next |
|---|---|---|
| Source MINC directory or `.mnc` files | Run `scripts/civet_scan_inputs.py <sourcedir>`; infer prefix, IDs, and modalities | `references/input-preparation.md`, then `references/running-civet.md` |
| Subject id file | Check that IDs match source files or output subject folders | `references/input-preparation.md` for inputs, `references/outputs.md` for outputs |
| CIVET `targetdir` | Run `scripts/civet_scan_outputs.py <targetdir>` | `references/outputs.md`; if failed/running/lock files exist, also read `references/troubleshooting.md` |
| Single subject output folder | Run `scripts/civet_scan_outputs.py <parent-targetdir>` if possible; otherwise manually inspect `logs/`, `verify/`, `thickness/`, and `surfaces/` | `references/outputs.md`, then task-specific reference |
| `logs/` directory | Find `.failed`, `.running`, `.lock`, and matching `.log` tails | `references/troubleshooting.md`, then `references/outputs.md` |
| `.failed`, `.running`, or `.lock` files | Identify stage name and matching `.log`; do not delete or reset without confirmation | `references/troubleshooting.md` |
| CIVET `.log` file | Read tail and nearby error/warning lines; classify stage and likely cause | `references/troubleshooting.md` |
| `verify/` directory or QC PNGs | Count image types and subjects; identify images needing human review | `references/quality-control.md` |
| `QC/civet_*.csv` or downloaded QC study | Run `scripts/civet_qc_report.py <qc-or-targetdir>` | `references/quality-control.md`; for SurfStat handoff also read `references/statistics-matlab-surfstat.md` |
| `*_civet_qc.txt`, `*_surface_qc.txt`, or `*_classify_qc.txt` | Summarize subject-level QC metrics and missing companion PNGs | `references/quality-control.md`, then `references/outputs.md` |
| `thickness/` files | Determine method, FWHM, left/right pairing, resolution, and whether files are resampled | `references/statistics-matlab-surfstat.md`, then `references/outputs.md` |
| `surfaces/` files | Determine white/gray/mid, native/resampled, left/right, and lores/hires | `references/outputs.md`; for statistics also read `references/statistics-matlab-surfstat.md` |
| Covariate CSV or study design table | Check ID alignment with CIVET subjects; prepare glimfile if requested | `references/statistics-matlab-surfstat.md` |
| One-row glimfile or one subject for SurfStat | Route to `single subject`; adapt `scripts/surfstat_single_subject_sanity_template.m` and stop at sanity-check outputs | `references/statistics-matlab-surfstat.md` |
| Single-subject summary-plot request | Route to `single subject`; adapt `scripts/surfstat_single_subject_sanity_template.m` and include descriptive outputs such as a thickness histogram and left/right mean comparison | `references/statistics-matlab-surfstat.md` |
| Reference-style TestTime summary-plot request | If the user wants the CIVET reference-style "Mean Cortical Thickness by Test Time" figure, adapt `scripts/surfstat_testtime_summary_template.m`; allow single-point plotting for one TestTime level, but state clearly that SEM needs more than one observation in that level | `references/statistics-matlab-surfstat.md` |
| Multi-row glimfile with `Group` or other design columns | Route to `group`; adapt `scripts/surfstat_group_glm_template.m` for between-subject designs or `scripts/surfstat_repeated_measures_template.m` when `TestTime` or repeated scans are present | `references/statistics-matlab-surfstat.md` |
| Age-analysis request on multi-subject data | Ask the user which age-analysis path they want if it is not explicit; adapt `scripts/surfstat_age_analysis_template.m` for basic, covariate-adjusted, interaction, quadratic, or cubic age models; use `scripts/surfstat_repeated_measures_template.m` for longitudinal age slopes | `references/statistics-matlab-surfstat.md` |
| Multi-subject age scatter or summary-plot request | Keep this separate from inferential age GLM work; adapt `scripts/surfstat_age_summary_plots_template.m` for overall scatter, grouped scatter, age-binned summaries, and left/right hemisphere summaries | `references/statistics-matlab-surfstat.md` |
| Local MATLAB app or SurfStat path | Prefer a local MATLAB sanity-check workflow over Dockerized MATLAB when the user already has MATLAB and SurfStat working locally | `references/statistics-matlab-surfstat.md` |
| MATLAB/SurfStat script or error | Check glimfile order, `textread` format, surface/mask version compatibility, and model terms; adapt the route-appropriate template: `scripts/surfstat_single_subject_sanity_template.m`, `scripts/surfstat_age_analysis_template.m`, `scripts/surfstat_group_glm_template.m`, or `scripts/surfstat_repeated_measures_template.m` | `references/statistics-matlab-surfstat.md` |
| R/RMINC request | Treat as legacy unless user explicitly wants it; verify local packages | `references/statistics-r-legacy.md` |
| Average surface/template request | Generate staged plan and commands; do not edit `%SURFACEmodels` without confirmation | `references/surface-template.md` |
| CIVET command generation request | Scan inputs if paths are available; build command with explicit assumptions | `references/running-civet.md`, plus `references/input-preparation.md` |
| Missing CIVET/MINC commands or install/setup issue | Run `scripts/civet_doctor.py`; ask whether CIVET `init.sh` has been sourced | `references/source-access-and-binaries.md`, then `references/running-civet.md` |
| CBRAIN project, upload, launch, or download issue | Produce a manual checklist; avoid browser automation unless explicitly requested | `references/running-civet.md`, plus `references/quality-control.md` for QC downloads |
| Beginner conceptual question | Explain the pipeline before operating on files | `references/pipeline-overview.md` |
| Ambiguous folder | List top-level files/directories; look for `native/`, `final/`, `classify/`, `surfaces/`, `thickness/`, `verify/`, `logs/`, `QC/`, and `*.mnc`; then route again | Relevant reference after classification |

If multiple artifacts are present, prioritize:

1. Failure/status evidence: `.failed`, `.running`, `.lock`, `logs/`
2. Output completeness: `targetdir`, subject folders
3. QC evidence: `QC/`, `verify/`, `*_qc.txt`
4. Statistical handoff: `thickness/`, covariates, glimfile, MATLAB/R scripts
5. Input preparation: source `.mnc`, id files

When a script can inspect the artifact safely, run the script before giving recommendations.

## Environment

Check for `CIVET_Processing_Pipeline`, `average_surface_builder_mc.pl`, MINC tools such as `mincheader`, `mincinfo`, `minc_modify_header`, `dcm2mnc`, `nii2mnc`, and analysis tools such as MATLAB, SurfStat paths, R, and `average_objects`.

If commands are missing, ask whether the user has sourced CIVET `init.sh` or is using CBRAIN-only outputs. Do not assume a local workstation can run CIVET.

When the user already has a working local MATLAB install and SurfStat on the MATLAB path, prefer local MATLAB for SurfStat sanity checks and script debugging. Reserve Dockerized MATLAB routes for cases where the user explicitly wants containerized statistics or lacks a usable local MATLAB setup.

For SurfStat requests, maintain both implementation paths:

- `single subject`: no inferential GLM; create loading, masking, mean/std, and rendering checks only.
- `single subject` optional descriptive summaries: thickness histogram and
  left/right hemisphere mean comparison are valid and may be generated on request.
- `single subject` optional reference-like summary: a one-point `Time1`
  mean-cortical-thickness plot is valid when clearly labeled as a
  single-subject summary without across-observation SEM.
- `group`: create a GLM pathway using explicit design columns and only interpret t maps, RFT, and FDR here.

For age-analysis requests on the `group` route, maintain both:

- `basic` age analysis: linear age effect, optionally controlling for a group term.
- `advanced optional` age analysis: age by gender interaction, quadratic age, cubic age, or longitudinal age slope.

For multi-subject descriptive plotting requests, maintain a separate
non-inferential path:

- `age summary plots`: overall age scatter, grouped age scatter, age-binned
  cohort means +/- SEM, and left/right hemisphere age scatter, implemented via
  `scripts/surfstat_age_summary_plots_template.m`.
- `TestTime summary plot`: a reference-style mean cortical thickness by
  TestTime figure, implemented via `scripts/surfstat_testtime_summary_template.m`,
  with the note that SEM requires more than one observation per TestTime level.

## Boundaries

Safe by default:

- Inspect files, count outputs, read logs, summarize QC, and generate commands.
- Create new report/id/glim files when the user asks for generated artifacts.

Require explicit user confirmation before:

- Starting a full CIVET run or long average surface builder job.
- Re-running CIVET with `-reset-from`, `-reset-after`, `-reset-to`, or `-reset-all`.
- Deleting or moving `.lock`, `.running`, or other status files.
- Editing `CIVET_Processing_Pipeline` or `%SURFACEmodels`.
- Modifying source imaging data or anonymizing headers in place.

Never present automated QC as final neuroimaging acceptance. The operator can flag likely issues and organize images/metrics; trained human review remains necessary.

## Error Handling

When failures are present, inspect `logs/*.failed`, corresponding `logs/*.log`, `.running`, `.lock`, and subject output completeness. Classify the situation as:

- Complete run with QC needed.
- Incomplete run with leftover `.running`.
- Failed stage with log evidence.
- Crash/restart state with lock files.
- Missing or malformed outputs.
- Analysis handoff mismatch, especially CIVET 1.x vs 2.x surface model incompatibility.

Use `references/troubleshooting.md` before recommending a restart.
