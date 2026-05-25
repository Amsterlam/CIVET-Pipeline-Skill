#!/usr/bin/env python3
"""Summarize CIVET QC CSVs, QC text files, and verify images."""

from __future__ import annotations

import argparse
import csv
import math
from dataclasses import dataclass
from pathlib import Path


QC_THRESHOLDS = {
    "MASK_ERROR": ("max", 10.0, "brain mask error above 10%"),
    "LEFT_INTER": ("max", 100.0, "left mid-surface self-intersections above 100"),
    "RIGHT_INTER": ("max", 100.0, "right mid-surface self-intersections above 100"),
    "LEFT_SURF_SURF": ("max", 500.0, "left gray-white intersections above 500"),
    "RIGHT_SURF_SURF": ("max", 500.0, "right gray-white intersections above 500"),
}


@dataclass
class QCRow:
    source: Path
    row: dict[str, str]


def find_files(root: Path) -> dict[str, list[Path]]:
    return {
        "qc_csv": sorted(root.rglob("civet_*.csv")),
        "qc_txt": sorted(root.rglob("*_civet_qc.txt")),
        "verify_png": sorted(root.rglob("verify/*.png")),
        "qc_html": sorted(root.rglob("civet_*.html")),
    }


def read_qc_csv(path: Path) -> list[QCRow]:
    rows: list[QCRow] = []
    try:
        with path.open(newline="", encoding="utf-8-sig") as handle:
            sample = handle.read(4096)
            handle.seek(0)
            try:
                dialect = csv.Sniffer().sniff(sample)
            except csv.Error:
                dialect = csv.excel
            reader = csv.DictReader(handle, dialect=dialect)
            for row in reader:
                if row:
                    rows.append(QCRow(path, row))
    except OSError:
        return []
    return rows


def norm_key(key: str) -> str:
    return key.strip().upper().replace(" ", "_")


def numeric(value: str) -> float | None:
    try:
        if value is None or str(value).strip() == "":
            return None
        return float(str(value).strip())
    except ValueError:
        return None


def row_id(row: dict[str, str]) -> str:
    for key, value in row.items():
        if norm_key(key) in {"ID", "SUBJECT", "SUBJECT_ID"}:
            return value
    return "(unknown)"


def threshold_flags(rows: list[QCRow]) -> dict[str, list[str]]:
    flags: dict[str, list[str]] = {}
    for qc_row in rows:
        normalized = {norm_key(k): v for k, v in qc_row.row.items()}
        subject_id = row_id(qc_row.row)
        for key, (_, limit, message) in QC_THRESHOLDS.items():
            value = numeric(normalized.get(key, ""))
            if value is not None and value > limit:
                flags.setdefault(subject_id, []).append(f"{key}={value:g}: {message}")
    return flags


def zscore_flags(rows: list[QCRow], min_abs_z: float) -> dict[str, list[str]]:
    if not rows:
        return {}
    keys = sorted({norm_key(k) for qc_row in rows for k in qc_row.row})
    values_by_key: dict[str, list[tuple[str, float]]] = {key: [] for key in keys}
    for qc_row in rows:
        normalized = {norm_key(k): v for k, v in qc_row.row.items()}
        subject_id = row_id(qc_row.row)
        for key in keys:
            value = numeric(normalized.get(key, ""))
            if value is not None:
                values_by_key[key].append((subject_id, value))

    flags: dict[str, list[str]] = {}
    for key, values in values_by_key.items():
        if len(values) < 3:
            continue
        nums = [value for _, value in values]
        mean = sum(nums) / len(nums)
        variance = sum((value - mean) ** 2 for value in nums) / (len(nums) - 1)
        sd = math.sqrt(variance)
        if sd == 0:
            continue
        for subject_id, value in values:
            z = (value - mean) / sd
            if abs(z) >= min_abs_z:
                flags.setdefault(subject_id, []).append(f"{key}={value:g}: z={z:.2f}")
    return flags


def print_markdown(root: Path, files: dict[str, list[Path]], rows: list[QCRow], z_min: float) -> None:
    print("# CIVET QC Report")
    print()
    print(f"Root: `{root}`")
    print()
    print("## Files")
    print(f"- QC CSV files: {len(files['qc_csv'])}")
    print(f"- QC HTML files: {len(files['qc_html'])}")
    print(f"- subject `*_civet_qc.txt` files: {len(files['qc_txt'])}")
    print(f"- verify PNG files: {len(files['verify_png'])}")
    print()

    if files["qc_csv"]:
        print("## QC CSV sources")
        for path in files["qc_csv"]:
            print(f"- `{path}`")
        print()

    print("## Numeric flags")
    combined: dict[str, list[str]] = {}
    for source in (threshold_flags(rows), zscore_flags(rows, z_min)):
        for subject_id, messages in source.items():
            combined.setdefault(subject_id, []).extend(messages)
    if combined:
        for subject_id, messages in sorted(combined.items()):
            print(f"- `{subject_id}`")
            for message in messages:
                print(f"  - {message}")
    else:
        print("- No threshold or z-score flags found in parsed QC CSV rows.")
    print()

    print("## Human QC targets")
    if files["verify_png"]:
        subjects = sorted({path.parent.parent.name for path in files["verify_png"] if path.parent.name == "verify"})
        print(f"- Review verify images for {len(subjects)} subject folder(s).")
        for subject_id in subjects[:50]:
            print(f"  - `{subject_id}`")
    else:
        print("- No `verify/*.png` files found.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", type=Path)
    parser.add_argument("--z-min", type=float, default=2.0, help="absolute z-score threshold for cohort outlier flags")
    args = parser.parse_args()

    files = find_files(args.root)
    rows: list[QCRow] = []
    for path in files["qc_csv"]:
        rows.extend(read_qc_csv(path))
    print_markdown(args.root, files, rows, args.z_min)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
