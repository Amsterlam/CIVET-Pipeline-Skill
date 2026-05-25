#!/usr/bin/env python3
"""Check whether a local shell looks ready for CIVET work."""

from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
from dataclasses import dataclass, asdict
from typing import Iterable


COMMAND_GROUPS = {
    "civet": ["CIVET_Processing_Pipeline", "average_surface_builder_mc.pl"],
    "minc": ["mincheader", "mincinfo", "minc_modify_header", "dcm2mnc", "nii2mnc"],
    "statistics": ["matlab", "R", "average_objects"],
}


@dataclass
class CommandCheck:
    group: str
    command: str
    path: str | None
    runnable: bool | None = None
    note: str = ""


def probe_command(path: str, timeout: float = 3.0) -> tuple[bool | None, str]:
    """Run a minimal help/version probe without assuming consistent flags."""
    for flag in ("-version", "--version", "-help"):
        try:
            result = subprocess.run(
                [path, flag],
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                timeout=timeout,
            )
        except subprocess.TimeoutExpired:
            return None, f"probe timed out with {flag}"
        except OSError as exc:
            return False, str(exc)
        output = (result.stdout or "").strip().splitlines()
        if result.returncode == 0 or output:
            note = output[0][:160] if output else f"returned {result.returncode}"
            return True, note
    return None, "found on PATH, probe inconclusive"


def collect_checks(probe: bool) -> list[CommandCheck]:
    checks: list[CommandCheck] = []
    for group, commands in COMMAND_GROUPS.items():
        for command in commands:
            path = shutil.which(command)
            if path and probe:
                runnable, note = probe_command(path)
            elif path:
                runnable, note = None, "found on PATH"
            else:
                runnable, note = False, "not found on PATH"
            checks.append(CommandCheck(group, command, path, runnable, note))
    return checks


def interesting_environment() -> dict[str, str]:
    keys = {}
    for key, value in sorted(os.environ.items()):
        upper = key.upper()
        if any(token in upper for token in ("CIVET", "MINC", "MNI", "SURFSTAT", "MATLAB", "R_LIBS")):
            keys[key] = value
    return keys


def path_hints() -> list[str]:
    hints = []
    for entry in os.environ.get("PATH", "").split(os.pathsep):
        lower = entry.lower()
        if any(token in lower for token in ("civet", "minc", "mni", "quarantine", "surfstat")):
            hints.append(entry)
    return hints


def print_markdown(checks: Iterable[CommandCheck], env: dict[str, str], hints: list[str]) -> None:
    print("# CIVET Environment Doctor")
    print()
    by_group: dict[str, list[CommandCheck]] = {}
    for check in checks:
        by_group.setdefault(check.group, []).append(check)

    for group, group_checks in by_group.items():
        print(f"## {group}")
        for check in group_checks:
            status = "OK" if check.path else "MISSING"
            path = check.path or "-"
            print(f"- {status} `{check.command}`: {path}")
            if check.note:
                print(f"  - {check.note}")
        print()

    print("## Environment hints")
    if env:
        for key, value in env.items():
            print(f"- `{key}` = `{value}`")
    else:
        print("- No CIVET/MINC/MNI/SurfStat-related environment variables found.")
    print()

    print("## PATH hints")
    if hints:
        for entry in hints:
            print(f"- `{entry}`")
    else:
        print("- No obvious CIVET/MINC/MNI/SurfStat path entries found.")
    print()

    missing_core = [c.command for c in checks if c.group in {"civet", "minc"} and not c.path]
    if missing_core:
        print("## Recommended next step")
        print("- Source the local CIVET/MINC `init.sh` or use CBRAIN outputs if local tools are not installed.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--probe", action="store_true", help="run short help/version probes")
    parser.add_argument("--json", action="store_true", help="emit JSON instead of Markdown")
    args = parser.parse_args()

    checks = collect_checks(args.probe)
    env = interesting_environment()
    hints = path_hints()

    if args.json:
        print(json.dumps({"commands": [asdict(c) for c in checks], "environment": env, "path_hints": hints}, indent=2))
    else:
        print_markdown(checks, env, hints)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
