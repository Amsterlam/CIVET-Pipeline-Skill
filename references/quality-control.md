# Quality Control

QC is required after subjects finish processing. The operator can collect metrics, surface likely issues, and organize visual review targets, but final acceptance requires human neuroimaging review.

## Group QC outputs

CBRAIN QC or CivetCombiner/CIVET QC tool can produce:

- `civet_<prefix>.html`: main browser QC report with group stats and links to subject PNGs.
- `civet_<prefix>.csv`: comma-delimited QC table that can be viewed in a spreadsheet and adapted for SurfStat.

Use `scripts/civet_qc_report.py <target-or-qc-dir>` for a lightweight local summary.

## Numeric checks

Watch these metrics:

- `MASK_ERROR`: stereotactic brain mask error; BIC docs say it should be `10%` or less.
- `LEFT_INTER`, `RIGHT_INTER`: self-intersections in resampled mid surfaces; should be `100` or less.
- `LEFT_SURF_SURF`, `RIGHT_SURF_SURF`: gray-white surface intersections; values above `500` are often associated with defects due to motion artifacts or masking.
- Outliers more than one or two standard deviations from the cohort mean should be examined.

## Visual QC checklist

- `verify`: linear/nonlinear registration, tissue classification, and surface overlays. Brain should fit the model mask; surface outlines should match classification.
- `clasp`: surface extraction. Look for skull attached to white surface, motion artifacts, bridges across gyri, gray under-expansion, and poor N3 patterns.
- `atlas`: surface registration and parcellation. Central sulcus/frontal-parietal border should be credible; painted lines should generally follow gyri.
- `surfsurf`: gray-white intersections. Pink spots can reflect thin cortex, poor N3, masking error, classification error, or white surface defects.
- `laplace` and `converg`: gray/white surface convergence. Flat convergence or blue/black under-expansion regions need review.
- `angles`: mesh distortion; large distortion can bias `tlink` thickness.
- `gradient`: T1 gradient at calibrated white surface; abnormal extremes can reflect mask problems.
