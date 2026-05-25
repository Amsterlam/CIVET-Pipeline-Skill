# Troubleshooting

Start with file evidence, not guesses. Use `scripts/civet_scan_outputs.py <targetdir>` to list `.failed`, `.running`, `.lock`, and corresponding log tails.

## Status file meanings

- `.finished`: stage completed successfully.
- `.failed`: stage failed; inspect the matching `.log`.
- `.running`: stage was ready/running. Leftover `.running` after a run often means the run was interrupted or incomplete.
- `.lock`: lock file. After a crash it may prevent restart, but deletion changes project state and requires explicit user confirmation.

## Common failure patterns

- Non-standard T1 orientation after DICOM/NIfTI conversion. For DICOM, conversion should preserve coordinates; for NIfTI, use a current converter.
- Empty brain mask causing PVE/tissue classification failure. Inspect input T1 and mask.
- Incorrect linear registration to stereotaxic space.
- White surface extraction failure from self-intersections after surface registration. FAQ notes failures at `extract_white_surface_*` may be unrecoverable in that run.
- Blood vessels misclassified as white matter. Consider `-mask-blood-vessels` only when QC evidence supports it.
- Poor N3/non-uniformity correction producing abnormal surface/thickness patterns.

## Restart guidance

Before recommending restart:

1. Identify the first failed stage.
2. Read the matching `.log` tail and any earlier stage warnings.
3. Check whether downstream `.running` files are merely leftovers from the failure.
4. Decide if the failure is input/QC-related, environment-related, or restartable.

Use `-print-stages` to confirm valid stage names. Use `-reset-from`, `-reset-after`, `-reset-to`, or `-reset-all` only after the user confirms.
