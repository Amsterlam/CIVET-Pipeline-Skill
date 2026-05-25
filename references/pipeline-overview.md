# Pipeline Overview

CIVET is a human brain MR image-processing pipeline for automated corticometric, morphometric, and volumetric analyses. It runs a sequence of registration, correction, masking, tissue classification, surface extraction, surface registration, thickness, area/volume, parcellation, and QC steps.

## Core flow

1. Register native MR images to stereotaxic space using 9- or 12-parameter linear/affine registration.
2. Correct radio-frequency non-uniformity and compute a brain mask.
3. Compute nonlinear transformation to the selected model.
4. Classify tissue into WM, GM, CSF, and optionally subcortical GM using T1 or multispectral T1/T2/PD data.
5. Split hemispheres and extract white matter, gray/pial, and mid surfaces.
6. Register surfaces to the surface template for group comparison.
7. Compute cortical thickness in native space and interpolate it onto the surface template.
8. Compute vertex-wise surface area and volume from resampled surfaces.
9. Produce regional maps, parcellation summaries, QC figures, QC tables, and references.

## Version notes

- CIVET 2.1.x uses marching-cubes surface extraction and updated surface models.
- CIVET 2.x surface models are incompatible with CIVET 1.x models for SurfStat visualization and statistics.
- CIVET 2.1.0/2.1.1 recommends `tlaplace` or `tfs` thickness rather than `tlink` when choosing modern thickness methods.
- Study prefix is optional in newer CIVET, but many workflows and examples still use `<prefix>_<id>_<modality>.mnc`.

## Operator stance

For a real project, prefer this order: identify artifacts, check environment, scan inputs or outputs, inspect logs/status, then recommend or generate the next step. Do not start with generic documentation unless the user only asks conceptually.
