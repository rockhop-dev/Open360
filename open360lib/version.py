from __future__ import annotations

from pathlib import Path


class VersionError(RuntimeError):
    """Raised when the installed Open360 version cannot be read."""


def read_version(app_root: Path) -> str:
    version_path = app_root / "VERSION"

    try:
        version = version_path.read_text(encoding="utf-8").strip()
    except OSError as error:
        raise VersionError(
            f"could not read version file {version_path}: {error}"
        ) from error

    if not version:
        raise VersionError(f"version file is empty: {version_path}")

    return version
