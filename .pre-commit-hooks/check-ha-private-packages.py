#!/usr/bin/env python3
"""Block reintroduction of private Home Assistant packages or device identifiers.

Output is intentionally redacted: only the file path, line number, and rule name
are printed, never the matched text.
"""

# pylint: disable=invalid-name

import re
import sys
from pathlib import Path

FORBIDDEN_FILENAMES = {
    "energy-package-configmap.yaml",
    "health-package-configmap.yaml",
}

LINE_RULES: tuple[tuple[str, re.Pattern[str]], ...] = (
    (
        "legacy-ha-package-configmap",
        re.compile(r"^\s*name:\s*homeassistant-(?:energy|health)-package\s*$"),
    ),
    (
        "shelly-physical-id",
        re.compile(r"shelly[a-z0-9_]*_[0-9a-f]{12}", re.IGNORECASE),
    ),
    (
        "aqara-lock-reference",
        re.compile(r"aqara_smart_lock", re.IGNORECASE),
    ),
)


def scan_file(path: str) -> list[str]:
    """Return redacted findings for a single file."""
    findings: list[str] = []
    if Path(path).name in FORBIDDEN_FILENAMES:
        findings.append(f"{path}: forbidden-legacy-package-file")
    try:
        content = Path(path).read_text(encoding="utf-8", errors="replace")
    except OSError:
        return findings
    for lineno, line in enumerate(content.splitlines(), start=1):
        for rule_name, pattern in LINE_RULES:
            if pattern.search(line):
                findings.append(f"{path}:{lineno}: {rule_name}")
    return findings


def main(paths: list[str]) -> int:
    """Scan the provided paths and fail without printing matched values."""
    failed = False
    for path in paths:
        for finding in scan_file(path):
            print(finding)
            failed = True
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
