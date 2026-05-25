# Vertex-Based Statistical Analysis Handoff

Project root: `/Users/jaydentong/CIVET_Full_Project/Test`

## Current Route

Route: single subject sanity check

Detected CIVET subjects:

- `00100`

Current glimfile:

- `/Users/jaydentong/CIVET_Full_Project/Test/Test_glim.csv`
- columns: `ID ThicknessLeft ThicknessRight`
- rows: 1

Because the project currently has one observation and no design columns such as
`Group`, `Age`, `Sex`, or `TestTime`, the current analysis can validate
vertex data and generate descriptive maps only. It cannot produce valid
vertex-wise GLM inference, t maps, RFT p maps, or FDR q maps.

## Completed Single-Subject Vertex Checks

MATLAB script:

- `/Users/jaydentong/CIVET_Full_Project/Test/surfstat_single_subject_sanity_check_civet20.m`

Inputs:

- SurfStat: `/Users/jaydentong/CIVET_Full_Project/surfstat`
- CIVET 2.0 resources: `/Users/jaydentong/CIVET_Full_Project/surfstat/CIVET_2.0`
- left thickness: `/Users/jaydentong/CIVET_Full_Project/Test/00100/thickness/mni_icbm_00100_native_rms_rsl_tlink_30mm_left.txt`
- right thickness: `/Users/jaydentong/CIVET_Full_Project/Test/00100/thickness/mni_icbm_00100_native_rms_rsl_tlink_30mm_right.txt`

Verified values:

- left vertices: 40962
- right vertices: 40962
- retained mask vertices: 77122 / 81924
- mean cortical thickness within mask: 3.3961 mm
- standard deviation within mask: 0.3215 mm
- minimum thickness within mask: 2.4631 mm
- maximum thickness within mask: 4.7255 mm
- left mean thickness within mask: 3.4174 mm
- right mean thickness within mask: 3.3747 mm

Generated outputs:

- `/Users/jaydentong/CIVET_Full_Project/Test/single_subject_thickness_sanity_00100_civet20.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/mean_cortical_thickness_00100_civet20.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/std_cortical_thickness_00100_civet20.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/mean_cortical_thickness_unmasked_00100_civet20.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/thickness_histogram_00100_civet20.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/left_right_mean_comparison_00100_civet20.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/mean_cortical_thickness_time1_00100_civet20.png`

## To Run True Vertex-Wise Statistics

Create a group or repeated-measures glimfile with one row per observation.
Use space delimiters, even if the file extension is `.csv`.

Between-subject example:

```text
ID Group Age ThicknessLeft ThicknessRight
00100 Control 34 /path/to/left.txt /path/to/right.txt
00101 Patient 29 /path/to/left.txt /path/to/right.txt
```

Repeated-measures example:

```text
ID TestTime Group Age ThicknessLeft ThicknessRight
00100 Time1 Control 34 /path/to/left_time1.txt /path/to/right_time1.txt
00100 Time2 Control 35 /path/to/left_time2.txt /path/to/right_time2.txt
```

Use the adapted group template here:

- `/Users/jaydentong/CIVET_Full_Project/Test/surfstat_group_glm_civet20_template.m`

Use a repeated-measures template instead if the same subject appears in more
than one row.

## Boundary

Do not interpret the current single-subject outputs as inferential statistics.
They are compatibility and descriptive outputs only.
