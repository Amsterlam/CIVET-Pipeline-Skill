#!/usr/bin/env bash

# Average surface template command skeleton for this CIVET project.
#
# This file is intentionally a skeleton. Do not run it until:
# 1. you have multiple QC-accepted subjects
# 2. accepted_subjects.dat is finalized
# 3. you are ready to do the long average-surface workflow

set -euo pipefail

BASE_DIR="/data"
STUDY_REL="Test"
OUTDIR="${BASE_DIR}/${STUDY_REL}/avg_surface_template"
ID_FILE="${BASE_DIR}/${STUDY_REL}/accepted_subjects.dat"

source /opt/CIVET/Linux-x86_64/CIVET-2.1.1/init.sh

mkdir -p "${OUTDIR}"

# Step 1: average white surface without gradient correction
average_surface_builder_mc.pl \
  -dir "${BASE_DIR}" \
  -study "${STUDY_REL}" \
  -outdir "${OUTDIR}/white_no_gradient" \
  -id-file "${ID_FILE}" \
  -it 5 \
  -sym \
  -no-geom \
  -numvertices 81920 \
  -marching-cubes \
  -white

# Step 2: after manually drawing masks, average white surface with
# gradient correction
#
# Replace the paths below with the masks you create.
#
# average_surface_builder_mc.pl \
#   -dir "${BASE_DIR}" \
#   -study "${STUDY_REL}" \
#   -outdir "${OUTDIR}/white_with_gradient" \
#   -id-file "${ID_FILE}" \
#   -it 10 \
#   -sym \
#   -no-geom \
#   -numvertices 81920 \
#   -marching-cubes \
#   -white \
#   -left-mask "${OUTDIR}/left_gradient_mask.txt" \
#   -right-mask "${OUTDIR}/right_gradient_mask.txt"

# Step 3: average mid surface after the white-surface model has been adopted
# in CIVET and the study has been re-run from surface_classify
#
# IMPORTANT:
# The PDF/reference workflow mentions an extra -base-model-path argument here,
# but that option does not appear in the -help output of the installed
# CIVET 2.1.1 builder in mcin/civet:2.1.1. Treat the mid-surface invocation
# as version-sensitive and re-confirm the exact command in the runtime
# environment before executing this step.
#
# average_surface_builder_mc.pl \
#   -dir "${BASE_DIR}" \
#   -study "${STUDY_REL}" \
#   -outdir "${OUTDIR}/mid_surface" \
#   -id-file "${ID_FILE}" \
#   -it 10 \
#   -sym \
#   -no-geom \
#   -numvertices 81920 \
#   -marching-cubes \
#   -mid \
#   -base-model-path "${OUTDIR}/white_with_gradient"
