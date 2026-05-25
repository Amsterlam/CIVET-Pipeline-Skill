#!/usr/bin/env python3
"""Scan a CIVET source directory for conventionally named MINC inputs."""

from __future__ import annotations

import argparse
import json
import re
from collections import defaultdict
from dataclasses import dataclass, asdict
from pathlib import Path


MODALITIES = ("t1", "t2", "pd", "mask")


@dataclass
class SubjectInput:
    prefix: str
    subject_id: str
    files: dict[str, str]

    @property
    def has_t1(self) -> bool:
        return "t1" in self.files


def parse_name(path: Path, prefix: str | None) -> tuple[str, str, str] | None:
    name = path.name
    if not (name.endswith(".mnc") or name.endswith(".mnc.gz")):
        return None

    stem = name.removesuffix(".gz").removesuffix(".mnc")
    if prefix:
        pattern = rf"^{re.escape(prefix)}_(?P<id>.+)_(?P<mod>{'|'.join(MODALITIES)})$"
        match = re.match(pattern, stem, flags=re.IGNORECASE)
        if not match:
            return None
        return prefix, match.group("id"), match.group("mod").lower()

    match = re.match(rf"^(?P<prefix>.+)_(?P<id>.+)_(?P<mod>{'|'.join(MODALITIES)})$", stem, flags=re.IGNORECASE)
    if not match:
        return None
    return match.group("prefix"), match.group("id"), match.group("mod").lower()


def scan_inputs(source_dir: Path, prefix: str | None) -> list[SubjectInput]:
    grouped: dict[tuple[str, str], dict[str, str]] = defaultdict(dict)
    for path in sorted(source_dir.rglob("*")):
        if not path.is_file():
            continue
        parsed = parse_name(path, prefix)
        if not parsed:
            continue
        found_prefix, subject_id, modality = parsed
        grouped[(found_prefix, subject_id)][modality] = str(path)
    return [SubjectInput(p, sid, files) for (p, sid), files in sorted(grouped.items())]


def write_id_file(path: Path, subjects: list[SubjectInput], force: bool = False) -> None:
    if path.exists() and not force:
        raise SystemExit(f"Refusing to overwrite existing id file: {path}. Pass --force to overwrite.")
    ids = [subject.subject_id for subject in subjects if subject.has_t1]
    path.write_text("\n".join(ids) + ("\n" if ids else ""), encoding="utf-8")


def print_markdown(source_dir: Path, subjects: list[SubjectInput]) -> None:
    print("# CIVET Input Scan")
    print()
    print(f"Source directory: `{source_dir}`")
    print(f"Subjects with any recognized files: {len(subjects)}")
    print(f"Subjects with T1: {sum(1 for s in subjects if s.has_t1)}")
    print()
    prefixes = sorted({s.prefix for s in subjects})
    print("## Prefixes")
    for prefix in prefixes:
        count = sum(1 for s in subjects if s.prefix == prefix)
        print(f"- `{prefix}`: {count} subject(s)")
    if not prefixes:
        print("- None detected.")
    print()
    print("## Subjects")
    for subject in subjects:
        missing = [m for m in MODALITIES if m not in subject.files]
        status = "OK" if subject.has_t1 else "MISSING_T1"
        present = ", ".join(sorted(subject.files))
        print(f"- {status} `{subject.subject_id}` prefix `{subject.prefix}` present: {present or '-'}")
        if missing:
            print(f"  - missing optional/required: {', '.join(missing)}")
    print()
    if any(not s.has_t1 for s in subjects):
        print("## Problems")
        print("- At least one recognized subject lacks `_t1.mnc`; CIVET requires T1.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source_dir", type=Path)
    parser.add_argument("--prefix", help="only parse files with this CIVET prefix")
    parser.add_argument("--write-id-file", type=Path, help="write IDs with T1 to this file")
    parser.add_argument("--force", action="store_true", help="overwrite --write-id-file")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()

    subjects = scan_inputs(args.source_dir, args.prefix)
    if args.write_id_file:
        write_id_file(args.write_id_file, subjects, args.force)

    if args.json:
        print(json.dumps([asdict(s) for s in subjects], indent=2))
    else:
        print_markdown(args.source_dir, subjects)
        if args.write_id_file:
            print(f"ID file written: `{args.write_id_file}`")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
