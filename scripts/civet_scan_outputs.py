#!/usr/bin/env python3
"""Audit CIVET output directories, status files, and failed log tails."""

from __future__ import annotations

import argparse
import json
from dataclasses import dataclass, asdict
from pathlib import Path


SUBJECT_DIRS = [
    "native",
    "final",
    "transforms",
    "mask",
    "classify",
    "surfaces",
    "thickness",
    "verify",
    "logs",
]

STATUS_SUFFIXES = (".failed", ".running", ".lock", ".finished")


@dataclass
class SubjectAudit:
    subject_id: str
    path: str
    present_dirs: list[str]
    missing_dirs: list[str]
    status_counts: dict[str, int]
    failed_files: list[str]
    running_files: list[str]
    lock_files: list[str]
    verify_png_count: int
    qc_text_files: list[str]
    thickness_left_count: int
    thickness_right_count: int
    log_tail: dict[str, list[str]]


def is_subject_dir(path: Path) -> bool:
    if not path.is_dir():
        return False
    return any((path / name).exists() for name in SUBJECT_DIRS)


def tail(path: Path, lines: int = 20) -> list[str]:
    try:
        data = path.read_text(errors="replace").splitlines()
    except OSError as exc:
        return [f"Could not read {path}: {exc}"]
    return data[-lines:]


def paired_log(status_file: Path) -> Path:
    for suffix in STATUS_SUFFIXES:
        if status_file.name.endswith(suffix):
            return status_file.with_name(status_file.name[: -len(suffix)] + ".log")
    return status_file.with_suffix(".log")


def audit_subject(path: Path, log_tail_lines: int) -> SubjectAudit:
    present_dirs = [name for name in SUBJECT_DIRS if (path / name).exists()]
    missing_dirs = [name for name in SUBJECT_DIRS if name not in present_dirs]
    status_counts = {suffix[1:]: 0 for suffix in STATUS_SUFFIXES}
    status_files: dict[str, list[Path]] = {suffix: [] for suffix in STATUS_SUFFIXES}

    logs_dir = path / "logs"
    if logs_dir.exists():
        for file_path in logs_dir.rglob("*"):
            if not file_path.is_file():
                continue
            for suffix in STATUS_SUFFIXES:
                if file_path.name.endswith(suffix):
                    status_counts[suffix[1:]] += 1
                    status_files[suffix].append(file_path)

    log_tail = {}
    for failed in status_files[".failed"][:10]:
        log_path = paired_log(failed)
        log_tail[str(log_path)] = tail(log_path, log_tail_lines) if log_path.exists() else ["Matching .log not found."]

    verify_dir = path / "verify"
    thickness_dir = path / "thickness"
    qc_text_files = []
    if verify_dir.exists():
        qc_text_files = [str(p) for p in sorted(verify_dir.glob("*_qc.txt"))]

    return SubjectAudit(
        subject_id=path.name,
        path=str(path),
        present_dirs=present_dirs,
        missing_dirs=missing_dirs,
        status_counts=status_counts,
        failed_files=[str(p) for p in sorted(status_files[".failed"])],
        running_files=[str(p) for p in sorted(status_files[".running"])],
        lock_files=[str(p) for p in sorted(status_files[".lock"])],
        verify_png_count=len(list(verify_dir.glob("*.png"))) if verify_dir.exists() else 0,
        qc_text_files=qc_text_files,
        thickness_left_count=len(list(thickness_dir.glob("*left*.txt"))) if thickness_dir.exists() else 0,
        thickness_right_count=len(list(thickness_dir.glob("*right*.txt"))) if thickness_dir.exists() else 0,
        log_tail=log_tail,
    )


def audit_target(target_dir: Path, log_tail_lines: int) -> dict:
    subject_dirs = [p for p in sorted(target_dir.iterdir()) if is_subject_dir(p)] if target_dir.exists() else []
    audits = [audit_subject(path, log_tail_lines) for path in subject_dirs]
    return {
        "target_dir": str(target_dir),
        "references_txt": str(target_dir / "References.txt") if (target_dir / "References.txt").exists() else None,
        "subject_count": len(audits),
        "subjects": audits,
    }


def print_markdown(result: dict) -> None:
    print("# CIVET Output Audit")
    print()
    print(f"Target directory: `{result['target_dir']}`")
    print(f"Subjects detected: {result['subject_count']}")
    print(f"References.txt: `{result['references_txt']}`" if result["references_txt"] else "References.txt: missing")
    print()

    total_failed = sum(s.status_counts["failed"] for s in result["subjects"])
    total_running = sum(s.status_counts["running"] for s in result["subjects"])
    total_locks = sum(s.status_counts["lock"] for s in result["subjects"])
    print("## Status summary")
    print(f"- failed files: {total_failed}")
    print(f"- running files: {total_running}")
    print(f"- lock files: {total_locks}")
    print()

    print("## Subjects")
    for subject in result["subjects"]:
        problems = []
        if subject.status_counts["failed"]:
            problems.append("failed")
        if subject.status_counts["running"]:
            problems.append("running")
        if subject.status_counts["lock"]:
            problems.append("lock")
        if subject.missing_dirs:
            problems.append("missing dirs")
        status = "WARN" if problems else "OK"
        print(f"- {status} `{subject.subject_id}`")
        print(f"  - dirs present: {', '.join(subject.present_dirs) or '-'}")
        print(f"  - status counts: {subject.status_counts}")
        print(f"  - verify pngs: {subject.verify_png_count}, thickness left/right: {subject.thickness_left_count}/{subject.thickness_right_count}")
        if subject.failed_files:
            print("  - failed files:")
            for failed in subject.failed_files[:10]:
                print(f"    - `{failed}`")
    print()

    if total_failed:
        print("## Failed log tails")
        for subject in result["subjects"]:
            for log_path, lines in subject.log_tail.items():
                print(f"### {subject.subject_id}: `{log_path}`")
                for line in lines:
                    print(f"    {line}")
                print()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target_dir", type=Path)
    parser.add_argument("--log-tail-lines", type=int, default=20)
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()

    result = audit_target(args.target_dir, args.log_tail_lines)
    if args.json:
        print(json.dumps({**result, "subjects": [asdict(s) for s in result["subjects"]]}, indent=2))
    else:
        print_markdown(result)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
