# Input Preparation

## Required naming

Use MINC files with this CIVET convention:

```text
<prefix>_<id>_t1.mnc
<prefix>_<id>_t2.mnc     optional
<prefix>_<id>_pd.mnc     optional
<prefix>_<id>_mask.mnc   optional
```

The T1 image is required. T2, PD, and native brain mask are optional. T2/PD can support multispectral brain masking and tissue classification. A supplied mask can help when automatic masking includes meninges or dura.

## Practical setup

- Keep source files in a separate source directory.
- When original filenames do not match CIVET conventions, create symbolic links with CIVET names rather than duplicating large images.
- Use `scripts/civet_scan_inputs.py <sourcedir>` to infer prefixes, IDs, and missing modalities.
- Generate an id file with `scripts/civet_make_id_file.py <sourcedir> --prefix <prefix> --output ids.txt`.

## Anonymization

CIVET input MINC headers may include patient information. Before modifying headers in place, confirm with the user and make backups. Safe inspection commands:

```bash
mincheader <file.mnc> | grep patient:
mincheader <file.mnc> | grep '<name-or-id>'
```

Header edits use `minc_modify_header`, for example replacing `patient:full_name`, DICOM name fields, age, birthdate, sex, or history. Treat this as source data modification and require explicit confirmation.

## Input checks

Check:

- Every selected ID has exactly one T1.
- Optional T2/PD pairs are consistent if multispectral processing is planned.
- Prefix and ID parsing match the intended study.
- File extensions are MINC (`.mnc`, optionally compressed where local tools accept it).
- NIfTI/DICOM conversions preserved orientation; problematic orientation is a common CIVET failure source.
