# FAQ Notes

## Average surface models

For CIVET 2.0/2.1 analyses, use the CIVET 2.x marching-cubes average surface and related masks/atlases. Do not mix CIVET 1.x and 2.x models.

## Can CIVET be restarted?

- If failure occurs during white surface extraction such as `extract_white_surface_right`, FAQ notes there may be nothing useful to restart because self-intersections can cause repeated failure.
- If failure occurs during PVE, suspect an empty brain mask or bad/incomplete T1 input first.
- Other stages may be restartable after diagnosis.

## High-resolution surfaces

Older docs describe high-resolution surfaces as not fully ready/disabled in CBRAIN at the time. Treat `-hi-res-surfaces` as requiring local version-specific confirmation.

## When to use `-mask-blood-vessels`

Use it when QC suggests high-intensity blood vessels are being misclassified as white matter and interfering with white surface extraction. Avoid blind use on all scans because thresholding can remove true white matter and create surface defects.
