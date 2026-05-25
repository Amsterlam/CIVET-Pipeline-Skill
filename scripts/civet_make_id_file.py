#!/usr/bin/env python3
"""Create a CIVET id file from conventionally named source MINC files."""

from __future__ import annotations

import argparse
from pathlib import Path

from civet_scan_inputs import scan_inputs


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source_dir", type=Path)
    parser.add_argument("--prefix", required=True, help="CIVET filename prefix")
    parser.add_argument("--output", type=Path, required=True, help="id file to create")
    parser.add_argument("--force", action="store_true", help="overwrite existing output")
    args = parser.parse_args()

    subjects = scan_inputs(args.source_dir, args.prefix)
    ids = sorted(s.subject_id for s in subjects if s.has_t1)
    missing_t1 = sorted(s.subject_id for s in subjects if not s.has_t1)

    if args.output.exists() and not args.force:
        raise SystemExit(f"Refusing to overwrite existing file: {args.output}. Pass --force to overwrite.")
    args.output.write_text("\n".join(ids) + ("\n" if ids else ""), encoding="utf-8")

    print(f"Wrote {len(ids)} id(s) to {args.output}")
    if missing_t1:
        print("Skipped subjects without T1:")
        for subject_id in missing_t1:
            print(f"- {subject_id}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
