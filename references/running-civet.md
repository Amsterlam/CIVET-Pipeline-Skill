# Running CIVET

## Command-line forms

Enumerating IDs:

```bash
CIVET_Processing_Pipeline -sourcedir <source_dir> -targetdir <target_dir> -prefix <prefix> [options] <id1> <id2> ... -run > <logfile>
```

Using an id file:

```bash
CIVET_Processing_Pipeline -sourcedir <source_dir> -targetdir <target_dir> -prefix <prefix> [options] -id-file <ids.txt> -run > <logfile>
```

Mandatory elements are `-sourcedir`, `-targetdir`, `-prefix`, subject IDs or `-id-file`, and an action such as `-run`.

## Docker path mapping

When CIVET is run through Docker, distinguish clearly between:

- the **host path** on macOS/Linux, used in `-v <host_path>:<container_path>`
- the **container path**, used in `-sourcedir` and `-targetdir`

Generic example:

```bash
docker run -it --rm \
  -v /absolute/host/path:/data \
  mcin/civet:2.1.1 \
  bash
```

Inside that container:

- `/absolute/host/path` on the host becomes `/data`
- CIVET should be pointed at `/data/...`, not the original host path

Example using a single input file stored at:

```text
/Users/jaydentong/CIVET_Full_Project/Test/mni_icbm_00100_t1.mnc
```

Two valid mounting styles:

1. Mount the study directory directly:

```bash
docker run -it --rm \
  --platform linux/amd64 \
  -v /Users/jaydentong/CIVET_Full_Project/Test:/data \
  mcin/civet:2.1.1 \
  CIVET_Processing_Pipeline \
  -prefix mni_icbm \
  -sourcedir /data \
  -targetdir /data \
  -N3-distance 200 \
  -lsq12 \
  -resample-surfaces \
  -thickness tlaplace:tfs:tlink 30:20 \
  -VBM \
  -combine-surface \
  -spawn \
  -run 00100
```

Here `/folder` should be replaced with:

```text
/Users/jaydentong/CIVET_Full_Project/Test
```

2. Mount the project root instead:

```bash
docker run -it --rm \
  --platform linux/amd64 \
  -v /Users/jaydentong/CIVET_Full_Project:/data \
  mcin/civet:2.1.1 \
  CIVET_Processing_Pipeline \
  -prefix mni_icbm \
  -sourcedir /data/Test \
  -targetdir /data/Test \
  -N3-distance 200 \
  -lsq12 \
  -resample-surfaces \
  -thickness tlaplace:tfs:tlink 30:20 \
  -VBM \
  -combine-surface \
  -spawn \
  -run 00100
```

Both resolve to the same input file inside the container. The important rule is:

```text
-v decides how the host filesystem appears inside the container;
-sourcedir and -targetdir must use the container-side path.
```

## Practical recommendation

It is cleaner to separate source and output directories when starting a fresh
CIVET project, for example:

```text
/Users/jaydentong/CIVET_Full_Project/source_mnc
/Users/jaydentong/CIVET_Full_Project/CIVET_output
```

Then mount the project root and run CIVET like this:

```bash
docker run -it --rm \
  --platform linux/amd64 \
  -v /Users/jaydentong/CIVET_Full_Project:/data \
  mcin/civet:2.1.1 \
  CIVET_Processing_Pipeline \
  -prefix mni_icbm \
  -sourcedir /data/source_mnc \
  -targetdir /data/CIVET_output \
  -id-file /data/source_mnc/ids.txt \
  -run
```

Using the same directory for both `-sourcedir` and `-targetdir` can work, but
it mixes raw inputs and generated outputs in one place.

## Common options

- `-N3-distance <value>`: N3 spline distance. BIC notes suggest `200` for 1.5T and around `100-125` for newer 3T scans; older docs also mention `50` for some 3T scans.
- `-headheight <mm>`: neck cropping support; about `170` for young children, `175` for adults.
- `-lsq12`: 12-parameter affine transform.
- `-resample-surfaces`: produce resampled surfaces, vertex-based areas/volumes, and lobar segmentation outputs.
- `-thickness <methods> <fwhm>`: choose thickness method(s), e.g. `tlaplace 30` or method combinations supported by the local CIVET version.
- `-VBM`, `-animal`, `-mean-curvature`: add optional outputs.
- `-mask-blood-vessels`: use only when QC suggests blood vessels interfere with white surface extraction.

## Status and reset actions

Read-only status:

```bash
CIVET_Processing_Pipeline ... -status-from-files -print-status
CIVET_Processing_Pipeline ... -print-status-report
CIVET_Processing_Pipeline ... -print-stages
```

Restart controls:

```bash
-reset-from <stage_name>
-reset-after <stage_name>
-reset-to <stage_name>
-reset-all
-reset-running
```

Restart controls change project state. Require explicit user confirmation before running them.

## Stage names seen in docs

Common stage anchors include `mincbet_mask_stx`, `pve`, `surface_classify`, `extract_white_surface_left`, `extract_white_surface_right`, `gray_surface_left`, `gray_surface_right`, `surface_registration_left`, `surface_registration_right`, `verify_image`, `verify_atlas`, `verify_clasp`, and `verify_civet`.

## CBRAIN

For CBRAIN, generate a checklist rather than automating browser actions unless the user explicitly asks. Check project creation, MINC upload, selected files, selected CIVET task, volume/surface/VBM/ANIMAL/QC options, output download, and QC study creation.
