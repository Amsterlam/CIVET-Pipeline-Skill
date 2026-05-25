# R Legacy Statistics

The BIC R page in this source set marks itself as possibly obsolete, inaccurate, and incomplete. Use this route only when the user explicitly asks for R/RMINC or legacy `mni.cortical.statistics` workflows.

## Requirements

- R installed.
- MINC2 tooling available.
- Relevant R packages such as `mni.cortical.statistics` or modern RMINC, depending on the local environment.

## Legacy input idea

Create a text/CSV matrix with one row per scan. The first column is an absolute thickness filename; subsequent columns are variables such as intercept, group, age, or subject ID for longitudinal data.

Example shape:

```text
Filename Intercept Group Age
/path/subject001_thickness.txt 1 Normal 23
/path/subject002_thickness.txt 1 Patient 25
```

Legacy docs mention converting to GLIM with:

```bash
nih_make_glim.pl -native -nlin -fwhm 30 input.csv output.glim
```

Then reading in R with functions such as `mni.read.glim.file()` and `mni.build.data.table()`.

## Operator guidance

Prefer MATLAB/SurfStat for the CIVET vertex-based path unless the user requests R. If R is required, verify packages and paths first; do not assume these legacy packages are installed.
