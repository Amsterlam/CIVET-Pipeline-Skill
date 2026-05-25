# Outputs

CIVET writes results to `targetdir`. Each subject is under `targetdir/<id>`. `References.txt` in the target directory lists citations for the algorithms/modules used and should be preserved for publications.

## Subject folder map

Expected subject subdirectories vary with options, but common folders are:

- `native`: native images, regular spacing, MINC2, and partial non-uniformity correction.
- `final`: stereotaxic T1/T2/PD and fully corrected final images.
- `transforms/linear`: linear transformations.
- `transforms/nonlinear`: nonlinear transformations and deformation fields.
- `transforms/surfreg`: surface maps to the surface model.
- `mask`: stereotaxic skull/brain masks.
- `classify`: tissue classification and PVE outputs.
- `surfaces`: white, gray, mid, resampled surfaces, surface area/volume, gyrification, regional summaries.
- `thickness`: cortical thickness maps and cerebral volume.
- `VBM`: smoothed VBM maps when `-VBM` is selected.
- `segment`: ANIMAL segmentation when `-animal` is selected.
- `verify`: QC images.
- `logs`: stage logs and status files.
- `temp`: temporary working files.

Use `scripts/civet_scan_outputs.py <targetdir>` to audit subject completeness, status files, QC assets, and failed log tails.

## Important QC/output files

- `verify/*_verify.png`: registration and classification QC.
- `verify/*_clasp.png`: surface extraction QC.
- `verify/*_atlas.png`: surface registration/parcellation QC.
- `verify/*_surfsurf.png`: surface-surface intersections.
- `verify/*_laplace.png`: gray surface expansion convergence.
- `verify/*_angles.png`: mesh distortion.
- `verify/*_gradient.png`: white surface gradient calibration.
- `verify/*_converg.png`: surface convergence history.
- `verify/*_classify_qc.txt`: classified tissue percentages.
- `verify/*_surface_qc.txt`: white/gray surface error.
- `verify/*_civet_qc.txt`: variables for QC table.
- `logs/<id>.<stage>.log`: commands and logs.
- `logs/<id>.<stage>.failed`: stage failed.
- `logs/<id>.<stage>.running`: stage ready/running or leftover incomplete marker.
- `logs/<id>.<stage>.lock`: stage lock file.
- `logs/<id>.options`: options used for that subject.

## Vertex-wise area and volume

Vertex-wise surface area/volume reflects local contraction/stretching relative to the surface template after resampling. Do not interpret the raw vertex-wise area mean as a direct expansion/contraction field across ROIs without understanding normalization and smoothing choices.
