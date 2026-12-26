"""Install the pinned LocalThings integration and its Python dependency."""

from __future__ import annotations

import io
import json
import os
import shutil
import subprocess
import sys
import tarfile
import tempfile
from pathlib import Path
from urllib.request import urlopen

# renovate: datasource=github-releases depName=mbillow/localthings
VERSION = "v0.43.0"
ARCHIVE_URL = (
    f"https://github.com/mbillow/localthings/archive/refs/tags/{VERSION}.tar.gz"
)
# renovate: datasource=pypi depName=smartthings-local
DEPENDENCY = "smartthings-local==0.1.29"

# Home Assistant 2026.8.3 provides these versions.  thinqconnect==1.0.13
# still uses OpenSSL.crypto.X509Req, which was removed in pyOpenSSL 26.3.
PYTHON_DEPENDENCIES = (
    DEPENDENCY,
    "pyOpenSSL==26.2.0",
    "cryptography==48.0.1",
    "cffi==2.0.0",
)

MANAGED_DEPENDENCY_PATTERNS = (
    "OpenSSL",
    "pyopenssl-*.dist-info",
    "cryptography",
    "cryptography-*.dist-info",
    "cryptography.libs",
    "cffi",
    "cffi-*.dist-info",
    "_cffi_backend*.so",
    "pycparser",
    "pycparser-*.dist-info",
    "smartthings_local",
    "smartthings_local-*.dist-info",
)

config_dir = Path(os.environ.get("LOCALTHINGS_CONFIG_DIR", "/config"))
custom_components_dir = config_dir / "custom_components"
deps_dir = config_dir / "deps"
target_dir = custom_components_dir / "localthings"
marker_path = deps_dir / ".localthings-installed.json"
expected_marker = {
    "version": VERSION,
    "dependencies": list(PYTHON_DEPENDENCIES),
}

custom_components_dir.mkdir(parents=True, exist_ok=True)
deps_dir.mkdir(parents=True, exist_ok=True)

if (target_dir / "manifest.json").is_file() and marker_path.is_file():
    try:
        INSTALLED_MARKER = json.loads(marker_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        INSTALLED_MARKER = None
    if INSTALLED_MARKER == expected_marker:
        print(
            f"LocalThings {VERSION} and dependencies already installed; skipping download"
        )
        sys.exit(0)

with urlopen(ARCHIVE_URL, timeout=60) as response:
    archive_data = response.read()

with tarfile.open(fileobj=io.BytesIO(archive_data), mode="r:gz") as archive:
    archive.extractall(config_dir, filter="data")

source_candidates = list(
    config_dir.glob(
        f"localthings-{VERSION.removeprefix('v')}/custom_components/localthings"
    )
)
if len(source_candidates) != 1:
    raise RuntimeError(
        "Pinned LocalThings archive did not contain one custom component"
    )

source_dir = source_candidates[0]
shutil.rmtree(target_dir, ignore_errors=True)
shutil.copytree(source_dir, target_dir)
shutil.rmtree(source_dir.parents[1], ignore_errors=True)

for pattern in MANAGED_DEPENDENCY_PATTERNS:
    for path in deps_dir.glob(pattern):
        if path.is_dir() and not path.is_symlink():
            shutil.rmtree(path)
        else:
            path.unlink()

subprocess.run(
    [
        os.environ.get("PYTHON", "python"),
        "-m",
        "pip",
        "install",
        "--disable-pip-version-check",
        "--no-cache-dir",
        "--upgrade",
        "--force-reinstall",
        "--target",
        str(deps_dir),
        *PYTHON_DEPENDENCIES,
    ],
    check=True,
)

with tempfile.NamedTemporaryFile(
    mode="w",
    encoding="utf-8",
    dir=deps_dir,
    prefix=".localthings-installed.",
    suffix=".tmp",
    delete=False,
) as tmp_file:
    json.dump(expected_marker, tmp_file, indent=2)
    tmp_file.write("\n")
    tmp_path = Path(tmp_file.name)
os.replace(tmp_path, marker_path)

print(f"Installed LocalThings {VERSION} and {', '.join(PYTHON_DEPENDENCIES)}")
