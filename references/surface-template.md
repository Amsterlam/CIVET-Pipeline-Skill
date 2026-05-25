# Average Surface Template Workflow

Use this for creating a population-specific average surface template with `average_surface_builder_mc.pl`. This is a long, high-risk workflow; default to planning and command generation.

## Version note

The documentation workflow and the installed builder script are close, but do
not assume every option string in the PDF is exposed identically by every
CIVET runtime.

For the confirmed `mcin/civet:2.1.1` runtime used in the current project:

- the builder exists at:
  `/opt/CIVET/Linux-x86_64/CIVET-2.1.1/average_surface_builder_mc.pl`
- the marching-cubes flag exposed by `-help` is:
  `-marching-cubes`
- the PDF/reference's `-base-model-path` argument was not exposed by the
  installed builder's `-help`, so treat the mid-surface command as
  version-sensitive and re-confirm the exact invocation in the runtime before
  executing that step

## Workflow

1. Run CIVET with surfaces for study subjects using the default average surface template.
2. Perform QC and retain only accepted subjects.
3. Generate average white surface without gradient correction:

```bash
average_surface_builder_mc.pl -dir <base_dir> -study <study_rel_path> -outdir <avg_surface_dir> -id-file <list.dat> -it 5 -sym -no-geom -numvertices 81920 -marching-cubes -white
```

4. Draw left/right masks for the region where intensity gradient correction applies. Mask value `0` is used on medial plane and brainstem; `1` elsewhere.
5. Generate average white surface with gradient correction:

```bash
average_surface_builder_mc.pl -dir <base_dir> -study <study_rel_path> -outdir <avg_surface_dir> -id-file <list.dat> -it 10 -sym -no-geom -numvertices 81920 -marching-cubes -white -left-mask <left.txt> -right-mask <right.txt>
```

6. Modify `CIVET_Processing_Pipeline` `%SURFACEmodels` to add the new average white surface model and mask.
7. Re-run CIVET with `-reset-after surface_classify` to regenerate cortical surfaces.
8. Generate average mid-cortical surface:

```bash
average_surface_builder_mc.pl -dir <base_dir> -study <study_rel_path> -outdir <avg_surface_dir> -id-file <list.dat> -it 10 -sym -no-geom -numvertices 81920 -marching-cubes -mid
```

If your local/runtime documentation or builder help confirms an additional
mid-surface argument such as `-base-model-path`, adapt the command for that
runtime explicitly rather than assuming it is universal.

9. Modify `%SURFACEmodels` again to add the new average mid-cortical surface model.
10. Add parcellations for the new average surfaces if needed.

## Warnings

- Source CIVET `init.sh` before starting.
- The process can take weeks, especially gradient correction.
- Do not use `-non-linear` for human brains by default; the source docs say it is better suited for macaque brains with lower sulcal variability.
- Do not use `-geom` by default; source docs describe it as mostly experimental.
- Editing `CIVET_Processing_Pipeline` and rerunning from `surface_classify` require explicit user confirmation.
