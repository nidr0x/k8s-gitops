#!/usr/bin/env python3
"""Fail when Kubernetes Secrets or SOPS secret files contain unencrypted values."""

import re
import sys

import yaml

NON_YAML_SECRET_RE = re.compile(
    r"(?:(^|/)secrets\.(conf|env|json)|\.sops\.(conf|env|json))$"
)


def check_secret_doc(path: str, doc: dict, index: int) -> list[str]:
    """Validate a single Kubernetes Secret YAML document."""
    errors: list[str] = []
    if doc.get("kind") != "Secret":
        return errors

    if "sops" not in doc:
        errors.append(f"{path} (doc {index}): Secret missing top-level 'sops' block")

    for section in ("data", "stringData"):
        mapping = doc.get(section)
        if not isinstance(mapping, dict):
            continue
        for key, value in mapping.items():
            if not (isinstance(value, str) and value.startswith("ENC[")):
                errors.append(
                    f"{path} (doc {index}): {section}.{key} is not SOPS-encrypted"
                )
    return errors


def check_file(path: str) -> list[str]:
    """Check a YAML or non-YAML secret file for unencrypted values."""
    with open(path, encoding="utf-8") as handle:
        content = handle.read()

    if NON_YAML_SECRET_RE.search(path):
        if "sops" not in content or "ENC[" not in content:
            return [f"{path}: non-YAML secret file is not SOPS-encrypted"]
        return []

    errors: list[str] = []
    for index, doc in enumerate(yaml.safe_load_all(content), start=1):
        if isinstance(doc, dict):
            errors.extend(check_secret_doc(path, doc, index))
    return errors


def main(paths: list[str]) -> int:
    """Report unencrypted Secret documents or fields in the provided files."""
    failed = False
    for path in paths:
        for error in check_file(path):
            print(error)
            failed = True
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
