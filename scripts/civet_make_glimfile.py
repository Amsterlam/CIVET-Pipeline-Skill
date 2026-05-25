#!/usr/bin/env python3
"""Create a space-delimited SurfStat .csv glimfile from CIVET thickness outputs."""

from __future__ import annotations

import argparse
import csv
from pathlib import Path


def read_ids(path: Path | None, target_dir: Path) -> list[str]:
    if path:
        return [line.strip() for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]
    ids = []
    for child in sorted(target_dir.iterdir()):
        if child.is_dir() and (child / "thickness").exists():
            ids.append(child.name)
    return ids


def read_covariates(path: Path | None, id_column: str) -> tuple[list[str], dict[str, dict[str, str]]]:
    if not path:
        return [], {}
    with path.open(newline="", encoding="utf-8-sig") as handle:
        reader = csv.DictReader(handle)
        if not reader.fieldnames:
            raise SystemExit(f"No header found in covariates CSV: {path}")
        if id_column not in reader.fieldnames:
            raise SystemExit(f"Covariates CSV lacks id column `{id_column}`. Fields: {reader.fieldnames}")
        fields = [field for field in reader.fieldnames if field != id_column]
        rows = {row[id_column]: {field: row.get(field, "") for field in fields} for row in reader}
    return fields, rows


def find_thickness(subject_dir: Path, prefix: str | None, method: str, fwhm: str, side: str) -> Path | None:
    thickness_dir = subject_dir / "thickness"
    if not thickness_dir.exists():
        return None
    patterns = []
    prefix_part = f"{prefix}_{subject_dir.name}_" if prefix else "*"
    patterns.append(f"{prefix_part}*native_rms_rsl*{method}*{fwhm}*{side}.txt")
    patterns.append(f"{prefix_part}*native_rms_rsl*{method}*{side}.txt")
    patterns.append(f"*native_rms_rsl*{method}*{fwhm}*{side}.txt")
    patterns.append(f"*native_rms_rsl*{method}*{side}.txt")
    for pattern in patterns:
        matches = sorted(thickness_dir.glob(pattern))
        if matches:
            return matches[0]
    return None


def render_path(path: Path, mode: str, base_dir: Path) -> str:
    if mode == "absolute":
        return str(path.resolve())
    try:
        return str(path.relative_to(base_dir))
    except ValueError:
        return str(path)


def write_rows(path: Path, header: list[str] | None, rows: list[list[str]], force: bool) -> None:
    if path.exists() and not force:
        raise SystemExit(f"Refusing to overwrite existing file: {path}. Pass --force to overwrite.")
    with path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.writer(handle, delimiter=" ", lineterminator="\n", quoting=csv.QUOTE_MINIMAL)
        if header:
            writer.writerow(header)
        writer.writerows(rows)


def require_csv_suffix(path: Path, label: str) -> None:
    if path.suffix.lower() != ".csv":
        raise SystemExit(
            f"{label} must end in .csv for SurfStat glimfile naming: {path}"
        )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target_dir", type=Path)
    parser.add_argument("--prefix", help="CIVET prefix used in thickness filenames")
    parser.add_argument("--ids", type=Path, help="optional id file")
    parser.add_argument("--covariates", type=Path, help="optional CSV with an ID column")
    parser.add_argument("--id-column", default="ID")
    parser.add_argument("--method", default="tlink")
    parser.add_argument("--fwhm", default="30mm")
    parser.add_argument("--path-mode", choices=["absolute", "relative"], default="absolute")
    parser.add_argument("--output", type=Path, required=True, help="space-delimited .csv SurfStat glimfile without header")
    parser.add_argument("--headers-output", type=Path, help="optional space-delimited .csv headered copy for human reference")
    parser.add_argument("--force", action="store_true")
    args = parser.parse_args()
    require_csv_suffix(args.output, "--output")
    if args.headers_output:
        require_csv_suffix(args.headers_output, "--headers-output")

    ids = read_ids(args.ids, args.target_dir)
    cov_fields, cov_rows = read_covariates(args.covariates, args.id_column)
    header = ["ID", *cov_fields, "ThicknessLeft", "ThicknessRight"]
    rows: list[list[str]] = []
    missing: list[str] = []
    paths_with_spaces: list[str] = []

    for subject_id in ids:
        subject_dir = args.target_dir / subject_id
        left = find_thickness(subject_dir, args.prefix, args.method, args.fwhm, "left")
        right = find_thickness(subject_dir, args.prefix, args.method, args.fwhm, "right")
        if not left or not right:
            missing.append(subject_id)
            continue
        left_text = render_path(left, args.path_mode, args.target_dir)
        right_text = render_path(right, args.path_mode, args.target_dir)
        if " " in left_text or " " in right_text:
            paths_with_spaces.extend([left_text, right_text])
        cov_values = [cov_rows.get(subject_id, {}).get(field, "") for field in cov_fields]
        rows.append([subject_id, *cov_values, left_text, right_text])

    write_rows(args.output, None, rows, args.force)
    if args.headers_output:
        write_rows(args.headers_output, header, rows, args.force)

    print(f"Wrote {len(rows)} row(s) to {args.output}")
    if args.headers_output:
        print(f"Wrote headered reference copy to {args.headers_output}")
    if missing:
        print("Skipped IDs with missing left/right thickness files:")
        for subject_id in missing:
            print(f"- {subject_id}")
    if paths_with_spaces:
        print("Warning: SurfStat textread workflows may fail on paths containing spaces:")
        for path_text in paths_with_spaces[:20]:
            print(f"- {path_text}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
