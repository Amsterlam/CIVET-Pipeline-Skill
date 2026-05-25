# Surface Template Preflight

## Current status

- CIVET study directory:
  `/Users/jaydentong/CIVET_Full_Project/Test`
- Current confirmed subject folder:
  `00100`
- Current Docker image with the builder:
  `mcin/civet:2.1.1`
- Builder path inside the container:
  `/opt/CIVET/Linux-x86_64/CIVET-2.1.1/average_surface_builder_mc.pl`
- Confirmed option names from the installed builder:
  - `-dir`
  - `-study`
  - `-outdir`
  - `-id-file`
  - `-it`
  - `-sym`
  - `-no-geom`
  - `-numvertices`
  - `-marching-cubes`
  - `-white`
  - `-mid`
  - `-left-mask`
  - `-right-mask`

## What is true right now

You have enough to prepare for average-surface creation, but not enough to
run the full population-template workflow in a meaningful way.

Why:

- The study currently has only one subject folder.
- The official workflow is intended for a QC-passed study cohort, not a
  single-subject output.
- The later steps require editing `CIVET_Processing_Pipeline` and re-running
  surfaces, which should only happen after the white-surface template is
  stable.

## What you can do now

1. Accumulate more QC-passed subject folders under:
   `/Users/jaydentong/CIVET_Full_Project/Test`

2. Make an accepted-subject list file once you know which IDs passed QC.

3. Dry-run the builder environment in Docker:

   ```bash
   docker run -it --rm \
     --platform linux/amd64 \
     -v /Users/jaydentong/CIVET_Full_Project:/data \
     mcin/civet:2.1.1 \
     bash
   ```

   Then inside the container:

   ```bash
   source /opt/CIVET/Linux-x86_64/CIVET-2.1.1/init.sh
   command -v average_surface_builder_mc.pl
   average_surface_builder_mc.pl -help
   ```

4. Prepare the command skeletons for the future cohort-level run.

5. Keep one version-specific caution in mind:
   the PDF/reference workflow mentions `-base-model-path` for the mid-surface
   stage, but that option was not exposed by the installed
   `average_surface_builder_mc.pl -help` in `mcin/civet:2.1.1`.
   Treat that mid-surface command as a runtime re-check item rather than a
   fully frozen command line.

## What you should not do yet

- Do not build the population template from `00100` alone unless you only want
  a technical smoke test.
- Do not edit `%SURFACEmodels` yet.
- Do not re-run CIVET with `-reset-after surface_classify` yet.
- Do not assume the PDF's `-base-model-path` argument is available in every
  CIVET 2.1.1 runtime without checking the builder help first.

## Minimum practical threshold

There is no single hard-coded number in the reference, but in practice this
workflow becomes meaningful only after you have a real study cohort of
QC-accepted subjects.

## Future execution shape

When the cohort is ready, the workflow will look like this:

1. Create `accepted_subjects.dat`
2. Build average white surface without gradient correction
3. Draw left/right masks for gradient correction
4. Build average white surface with gradient correction
5. Edit `%SURFACEmodels`
6. Re-run CIVET from `surface_classify`
7. Build average mid surface
8. Edit `%SURFACEmodels` again

## Working paths for this project

- Base directory inside Docker:
  `/data`
- Study path relative to base:
  `Test`
- Suggested output directory inside the study:
  `/data/Test/avg_surface_template`
- Suggested accepted-subject list:
  `/data/Test/accepted_subjects.dat`
