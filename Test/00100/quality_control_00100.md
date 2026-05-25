# CIVET Quality Control Report: 00100

Date: 2026-05-23  
Subject directory: `/Users/jaydentong/CIVET_Full_Project/Test/00100`  
CIVET version/options: `CIVET-2.1.1`, lo-res surface extraction, ICBM152 2009 symmetric model, VBM 8 mm, cortical thickness via `tlaplace`, `tfs`, and `tlink` at 20/30 mm.

## Overall QC Decision

**Automated QC status: PASS / 自动 QC 通过。**

No `.failed`, `.running`, or `.lock` files were found. All 123 detected CIVET log stages have matching `.log` and `.finished` files. Numeric QC metrics are within the main CIVET QC thresholds available in the local QC reference:

- `MASK_ERROR = 8.68%`, below the 10% warning threshold.
- `LEFT_INTER = 31`, `RIGHT_INTER = 44`, below the 100 self-intersection threshold.
- `LEFT_SURF_SURF = 0`, `RIGHT_SURF_SURF = 0`, no gray-white surface intersection issue detected.

Final acceptance still requires human neuroimaging review of the verify PNGs.

## Output Completeness

Expected CIVET output folders are present:

| Folder | File count | QC interpretation |
|---|---:|---|
| `native` | 2 | Native and NUC-corrected T1 present |
| `final` | 2 | Final native/Talairach images present |
| `transforms` | 7 | Linear, nonlinear, and surface-registration transforms present |
| `mask` | 2 | Brain and skull masks present |
| `classify` | 8 | PVE/classification outputs present |
| `surfaces` | 42 | White, gray, mid, resampled, lobe, and GI outputs present |
| `thickness` | 49 | Left/right and full/asymmetry thickness outputs present |
| `verify` | 11 | QC text files and 8 verify PNGs present |
| `VBM` | 4 | GM/WM/CSF/SC smoothed VBM outputs present |

## Numeric QC Metrics

| Metric | Value | Interpretation |
|---|---:|---|
| `MASK_ERROR` | 8.68% | Pass, below 10% |
| `CSF_PERCENT` | 8.94% | Recorded for review |
| `GM_PERCENT` | 47.91% | Recorded for review |
| `WM_PERCENT` | 40.47% | Recorded for review |
| `SC_PERCENT` | 2.68% | Recorded for review |
| `WM_ERROR` | 12.79% | Needs visual confirmation on surface overlays |
| `GM_ERROR` | 9.15% | Needs visual confirmation on surface overlays |
| `LEFT_INTER` | 31 | Pass, below 100 |
| `RIGHT_INTER` | 44 | Pass, below 100 |
| `LEFT_SURF_SURF` | 0 | Pass |
| `RIGHT_SURF_SURF` | 0 | Pass |
| `LEFT_MEANCT` | 3.0246 mm | Plausible; compare with cohort distribution if available |
| `RIGHT_MEANCT` | 3.0026 mm | Plausible; left/right difference is small |
| `LAPLACIAN_MIN` | 8.5783 | No automatic flag |
| `LAPLACIAN_MAX` | 10.3822 | No automatic flag |
| `LAPLACIAN_MEAN` | 10.01275 | No automatic flag |
| `GI_LEFT` | 2.402 | Recorded for review |
| `GI_RIGHT` | 2.437 | Recorded for review |
| `GI_FULL` | 3.396 | Recorded for review |

## Visual QC Review

Images reviewed from `/Users/jaydentong/CIVET_Full_Project/Test/00100/verify`.

| Image | Observation | QC interpretation |
|---|---|---|
| `mni_icbm_00100_verify.png` | Brain mask and nonlinear registration overlays broadly follow the brain boundary; tissue classification is present and surfaces track cortex in the sampled slices. | Acceptable by visual screen; human reviewer should confirm inferior/frontal and temporal boundaries. |
| `mni_icbm_00100_clasp.png` | CLASP surfaces appear continuous bilaterally; no obvious skull attachment or large surface break visible in the montage. | Acceptable by visual screen. |
| `mni_icbm_00100_atlas.png` | Lobular parcellation and sulcal lines are visible and generally follow gyral anatomy; self-intersections are low (`31/44`). | Acceptable by visual screen. |
| `mni_icbm_00100_surfsurf.png` | Surface-surface intersections are `0/0`; no marked intersection hot spots visible. | Pass. |
| `mni_icbm_00100_laplace.png` | Laplacian field is mostly smooth/green with small localized color variation. | No obvious automated QC concern. |
| `mni_icbm_00100_converg.png` | Convergence curves progress to low residuals, with final gray/white traces near the bottom of the log-scale plot. | Acceptable convergence pattern. |
| `mni_icbm_00100_angles.png` | Distortion range shown as min `0.95`, max `1.30`; no extreme widespread distortion visible. | Acceptable by visual screen. |
| `mni_icbm_00100_gradient.png` | Gradient field has regional color variation; no conclusion should be made from this alone without checking the structural overlay. | Use as supporting image; not flagged automatically. |

## Log Review

Status files:

- Failed files: `0`
- Running files: `0`
- Lock files: `0`
- Finished markers: `123`
- Log files: `123`

Warnings found in logs were limited to common processing messages:

- `source volume not UNSIGNED_BYTE, will do conversion now`
- `target volume not UNSIGNED_BYTE, will do conversion now`
- `For optimal results, you should use masking`
- `mincreshape not registered` warning during Laplace grid creation

No `failed`, `fatal`, `segmentation fault`, or blocking `cannot` messages were found in the targeted log scan.

## Human QC Needed

Please have a trained reviewer open these images before final inclusion in analysis:

- `/Users/jaydentong/CIVET_Full_Project/Test/00100/verify/mni_icbm_00100_verify.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/00100/verify/mni_icbm_00100_clasp.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/00100/verify/mni_icbm_00100_atlas.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/00100/verify/mni_icbm_00100_surfsurf.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/00100/verify/mni_icbm_00100_laplace.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/00100/verify/mni_icbm_00100_converg.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/00100/verify/mni_icbm_00100_angles.png`
- `/Users/jaydentong/CIVET_Full_Project/Test/00100/verify/mni_icbm_00100_gradient.png`

Recommended human review focus:

- Confirm brain mask does not remove cortex or include skull/dura.
- Confirm white and gray surfaces follow cortical ribbons on `verify` and `clasp`.
- Confirm atlas sulcal/parcellation lines are anatomically credible.
- Confirm no motion or intensity artifact explains the `WM_ERROR = 12.79%` and `GM_ERROR = 9.15%` values.

## Status

Status: complete CIVET output with automated QC pass; final human QC still needed.  
Evidence: 123 finished stages, no failure/running/lock files, complete verify outputs, passing mask/intersection/surface-surface metrics.  
Problems: no hard failure detected; only routine warnings in logs.  
Recommended next step: mark subject `00100` as usable after human visual confirmation of the verify PNGs.  
Commands generated/run: `civet_scan_outputs.py`, `civet_qc_report.py`, status-file scan, QC text read, verify PNG review, targeted log warning scan.  
Files created: `/Users/jaydentong/CIVET_Full_Project/Test/00100/quality_control_00100.md`  
Human QC needed: yes, final visual acceptance by trained reviewer.
