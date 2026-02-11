#!/usr/bin/env python3
from pathlib import Path
import subprocess
import sys
import os


def get_dynamic_version() -> str | None:
    try:
        out = subprocess.run(
            ["uvx", "uv-dynamic-versioning@latest"],
            check=True,
            capture_output=True,
            text=True,
        )
        return out.stdout.strip()
    except Exception:
        pass


def get_pkg_info_version() -> str | None:
    pkg = Path("PKG-INFO")

    if not pkg.exists():
        return None

    for line in pkg.read_text().splitlines():
        if line.startswith("Version:"):
            return line.split(":", 1)[1].strip()

    return None


if __name__ == '__main__':
    version = (v if (v := get_dynamic_version()) != '0.0.0' else None) or get_pkg_info_version()

    if version is None:
        sys.exit(f"Could not determine version:  {os.environ=}")

    print(version)
    sys.exit(0)
