# MATLAB SurfStat Statistics

Use this reference for CIVET vertex-based cortical thickness analyses with MATLAB and SurfStat.

## Choose the route first

Before writing SurfStat code, classify the request into one of two routes:

- `single subject`: one subject folder or a one-row glimfile. This route is for sanity checks only: load data, confirm surface/mask compatibility, and render mean or subject-level thickness maps.
- `group`: multiple observations with explicit design columns such as `Group`, `Age`, or `TestTime`. This route is for GLM-based vertex statistics and can produce t maps, RFT, and FDR outputs.

If the route is not obvious from the files, ask the user to choose `single subject` or `group`.

## Setup

Required:

- MATLAB.
- SurfStat installed and on the MATLAB path.
- CIVET average surfaces, masks, and atlases matching the CIVET version and resolution.
- CIVET output thickness files.
- A glimfile containing one row per observation.

Important compatibility rule: CIVET 1.x and CIVET 2.x surface models are incompatible. The default model in SurfStat is based on older CIVET; load the correct CIVET 2.x marching-cubes surfaces/masks for CIVET 2.x outputs.

## Expected CIVET 2.x resources

For low resolution/default data, use CIVET 2.x average mid surfaces such as left/right `.obj` files with 40,962 vertices per hemisphere. Hires data needs hires surfaces/masks; do not mix hires masks with lores surfaces.

## Glimfile

The glimfile is a space-delimited `.csv` table. Use the `.csv` extension for CIVET/SurfStat convention, but keep the delimiter as spaces, not commas. For SurfStat, save one version with headers for human reference and one without headers for MATLAB reading.

Typical columns:

```text
ID Group Age ThicknessLeft ThicknessRight
```

For repeated measures, include one row per scan/visit and a subject ID column to support `random(id) + I`.

Use `scripts/civet_make_glimfile.py <targetdir> --prefix <prefix> --output <study>_glim.csv --headers-output <study>_glim_headers.csv` to generate ID/thickness path columns, then merge covariates if available.

## Template files

The skill includes four ready-to-edit MATLAB templates:

```text
scripts/surfstat_single_subject_sanity_template.m
scripts/surfstat_age_analysis_template.m
scripts/surfstat_age_summary_plots_template.m
scripts/surfstat_testtime_summary_template.m
scripts/surfstat_group_glm_template.m
scripts/surfstat_repeated_measures_template.m
```

Use them as follows:

- `surfstat_single_subject_sanity_template.m`
  - one-row glimfile
  - no inferential GLM
  - generates masked and unmasked visualization outputs, vertex-count checks,
    a single-subject thickness histogram, and a left/right hemisphere mean comparison
- `surfstat_age_analysis_template.m`
  - age-focused group analysis
  - supports user choice among:
    - `basic_age`
    - `age_plus_group`
    - `age_gender_interaction`
    - `quadratic_age`
    - `cubic_age`
  - repeated-measures / longitudinal age slopes should move to `surfstat_repeated_measures_template.m`
- `surfstat_age_summary_plots_template.m`
  - multi-subject descriptive age plots without vertex-wise inference
  - supports:
    - `age_only`
    - `age_plus_group`
    - `age_plus_gender`
  - generates:
    - overall age scatter with linear fit
    - age-binned mean cortical thickness +/- SEM
    - left/right hemisphere age scatter
    - grouped age scatter when a label column is present
- `surfstat_testtime_summary_template.m`
  - strict reference-style TestTime summary plotting
  - columns:
    ```text
    ID TestTime ThicknessLeft ThicknessRight
    ```
  - collapses each observation across masked vertices, then plots mean
    cortical thickness by TestTime level
  - important boundary:
    - a TestTime level with one observation can still be plotted as a point
    - SEM is only meaningful when that TestTime level has more than one observation
- `surfstat_group_glm_template.m`
  - between-subject group design
  - columns like `ID Group Age ThicknessLeft ThicknessRight`
  - generates mean/std maps plus group, age, RFT, and FDR outputs
- `surfstat_repeated_measures_template.m`
  - repeated-measures or mixed design
  - columns like `ID TestTime Group Age ThicknessLeft ThicknessRight`
  - uses `random(id) + I` for repeated observations

## Local MATLAB workflow

If the user already has MATLAB installed locally and SurfStat has been added
to the MATLAB path, prefer the local route over Docker for sanity checks and
single-subject visualization. This avoids MATLAB container licensing friction
and is usually the fastest path to a working SurfStat session.

Typical startup command:

```matlab
addpath(genpath('/absolute/path/to/surfstat'))
savepath
```

Worked example from the current local project:

```matlab
addpath(genpath('/Users/jaydentong/CIVET_Full_Project/surfstat'))
savepath
run('/Users/jaydentong/CIVET_Full_Project/Test/surfstat_single_subject_sanity_check.m')
```

Concrete files used in that example:

```text
Local MATLAB app:
  /Applications/MATLAB_R2026a.app

SurfStat path:
  /Users/jaydentong/CIVET_Full_Project/surfstat

Local glimfile:
  /Users/jaydentong/CIVET_Full_Project/Test/Test_glim.csv

Human-readable glimfile:
  /Users/jaydentong/CIVET_Full_Project/Test/Test_glim_headers.csv

Left/right surfaces:
  /Users/jaydentong/CIVET_Full_Project/Test/surfstat_models/icbm_avg_mid_sym_mc_left.obj
  /Users/jaydentong/CIVET_Full_Project/Test/surfstat_models/icbm_avg_mid_sym_mc_right.obj

Lores masks:
  /Users/jaydentong/CIVET_Full_Project/Test/surfstat_models/icbm_avg_white_sym_mc_mask_left_40962.txt
  /Users/jaydentong/CIVET_Full_Project/Test/surfstat_models/icbm_avg_white_sym_mc_mask_right_40962.txt

Single-subject sanity-check script:
  /Users/jaydentong/CIVET_Full_Project/Test/surfstat_single_subject_sanity_check.m

Rendered sanity-check PNG:
  /Users/jaydentong/CIVET_Full_Project/Test/single_subject_thickness_sanity_00100.png
  /Users/jaydentong/CIVET_Full_Project/Test/thickness_histogram_00100.png
  /Users/jaydentong/CIVET_Full_Project/Test/left_right_mean_comparison_00100.png
  /Users/jaydentong/CIVET_Full_Project/Test/mean_cortical_thickness_time1_00100.png
```

The local sanity-check script confirms:

- glimfile parsing works with macOS absolute paths
- left/right thickness files each contain 40,962 vertices
- the lores masks each contain 40,962 vertices
- SurfStat can load the surfaces and render a cortical thickness map
- single-subject descriptive summaries can be exported as histogram and
  left/right mean comparison figures

Current project summary values from that run:

```text
Subject: 00100
Left vertices: 40962
Right vertices: 40962
Mask vertices retained: 77122 / 81924
Mean thickness within mask: 3.3961 mm
Std thickness within mask: 0.3215 mm
Min thickness within mask: 2.4631 mm
Max thickness within mask: 4.7255 mm
```

## Age-analysis choices

If the user asks to analyze age on multi-subject data, offer these choices
unless the intended model is already explicit:

1. `basic age effect`
   - minimum columns:
     ```text
     ID Age ThicknessLeft ThicknessRight
     ```
   - model:
     ```matlab
     Y = 1 + Age;
     ```
   - use when the user simply wants cortical thickness vs age

2. `age plus group covariate`
   - minimum columns:
     ```text
     ID Group Age ThicknessLeft ThicknessRight
     ```
   - model:
     ```matlab
     Y = 1 + Group + Age;
     ```
   - use when the user wants age effect adjusted for group differences

3. `age by gender interaction`
   - minimum columns:
     ```text
     ID Gender Age ThicknessLeft ThicknessRight
     ```
   - model:
     ```matlab
     Y = 1 + Age + Gender + Age*Gender;
     ```
   - use when the user wants to know whether age slopes differ by gender

4. `quadratic age`
   - minimum columns:
     ```text
     ID Age ThicknessLeft ThicknessRight
     ```
   - model:
     ```matlab
     Y = 1 + Age + Age^2;
     ```
   - use when a curved age trajectory is hypothesized

5. `cubic age`
   - minimum columns:
     ```text
     ID Age ThicknessLeft ThicknessRight
     ```
   - model:
     ```matlab
     Y = (1 + Age)^3;
     ```
   - use when the user explicitly wants a higher-order exploratory age model

6. `longitudinal age slope`
   - minimum columns:
     ```text
     ID TestTime Group Age ThicknessLeft ThicknessRight
     ```
   - model family:
     ```matlab
     Y = 1 + TestTime + Group + Age + random(id) + I;
     ```
     or a study-specific age slope extension of the repeated-measures model
   - use when the same subject contributes repeated scans over time
   - implement via `scripts/surfstat_repeated_measures_template.m`

Suggested default:

- choose `basic age effect` when the user only says "analyze age"
- choose `age plus group covariate` when a `Group` column is already present
- choose an advanced option only when the user explicitly asks for it or the study design clearly calls for it

## MATLAB skeleton

Adjust column order and format specifiers to match the glimfile exactly:

```matlab
[id, group, age, thick_file_left, thick_file_right] = textread( ...
    'study_glim.csv', '%s %s %f %s %s');
Group = term(group);
Age = term(age);

Tleft = SurfStatReadData(thick_file_left);
Tright = SurfStatReadData(thick_file_right);
T = [Tleft Tright];

Y = 1 + Group + Age;
slm = SurfStatLinMod(T, Y, surf);
contrast = Group.Patient - Group.Control;
slm_contrast = SurfStatT(slm, contrast);
SurfStatView(slm_contrast.t .* mask, surf, 'group contrast');
[pval, peak, clus] = SurfStatP(slm_contrast, mask);
qval = SurfStatQ(slm_contrast, mask);
```

For repeated measures, add `random(id) + I` to the model.

## Sanity checks

- On the `single subject` route, stop after loading, masking, mean/std maps, and rendering checks.
- On the `single subject` route, optional descriptive summary plots such as a
  thickness histogram and left/right mean comparison are appropriate.
- On the `single subject` route, a one-point `Time1`-style plot is also
  appropriate if it is clearly labeled as a single-subject summary without
  across-observation SEM.
- On the `group` route, create the GLM only after confirming there are multiple observations and the glimfile contains the required design columns.
- On an age-analysis request, confirm or infer whether the user wants the basic age effect or an advanced optional age model before adapting code.
- On a multi-subject descriptive plotting request, prefer
  `scripts/surfstat_age_summary_plots_template.m` over a full inferential GLM
  when the user only wants scatter or cohort summary figures.
- On a TestTime summary plotting request, prefer
  `scripts/surfstat_testtime_summary_template.m` when the user wants the
  reference-style mean cortical thickness by TestTime figure.
- The bracketed variable list in `textread(...)` must match the glimfile column order exactly.
- Rename the `study_glim.csv` placeholder in code to the actual filename you created.
- The number of `%s` and `%f` specifiers must match the number of glimfile columns exactly.
- Prefer lowercase names for raw glimfile variables such as `group`, `age`, and `thick_file_left`, then create uppercase SurfStat terms such as `Group` and `Age`.
- Plot mean and standard deviation maps before modeling.
- Test with and without the midline mask; off-center data can mean version/model mismatch or native instead of resampled data.
- Reverse contrasts when examining negative effects with RFT/FDR.
- Exclude midline mask vertices before collapsing vertex values for plots.
- `textread` does not expand `~`; use absolute paths in the glimfile and in MATLAB path variables.
- With one subject, do not create or interpret group contrasts, t maps, RFT, or FDR as valid inference.
- Newer MATLAB releases may break older SurfStat calls to `whitebg(gcf, background)`. A small compatibility shim placed in the project folder, such as `/Users/jaydentong/CIVET_Full_Project/Test/whitebg.m`, can restore figure rendering for local sanity checks.
