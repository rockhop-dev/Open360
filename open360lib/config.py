from __future__ import annotations

import os
import tomllib
from dataclasses import dataclass
from pathlib import Path
from typing import Any


class ConfigError(RuntimeError):
    """Raised when Open360 configuration is invalid."""


@dataclass(frozen=True)
class Open360Config:
    app_root: Path
    data_root: Path
    config_path: Path
    config_loaded: bool
    viewer_host: str
    viewer_port: int
    viewer_auto_open: bool
    source_provider: str
    source_path: Path | None

    @property
    def originals_dir(self) -> Path:
        return self.data_root / "originals"

    @property
    def panoramas_dir(self) -> Path:
        return self.data_root / "panoramas"

    @property
    def logs_dir(self) -> Path:
        return self.data_root / "logs"

    @property
    def manifest_path(self) -> Path:
        return self.data_root / "imported-files.tsv"

    @property
    def gallery_dir(self) -> Path:
        return self.data_root / "gallery"


def _default_config_path() -> Path:
    configured = os.environ.get("OPEN360_CONFIG")
    if configured:
        return Path(configured).expanduser().resolve()

    xdg_config_home = os.environ.get("XDG_CONFIG_HOME")
    if xdg_config_home:
        base = Path(xdg_config_home).expanduser()
    else:
        base = Path.home() / ".config"

    return (base / "open360" / "config.toml").resolve()


def _load_toml(path: Path) -> dict[str, Any]:
    if not path.is_file():
        return {}

    try:
        with path.open("rb") as handle:
            loaded = tomllib.load(handle)
    except (OSError, tomllib.TOMLDecodeError) as error:
        raise ConfigError(f"could not read {path}: {error}") from error

    if not isinstance(loaded, dict):
        raise ConfigError(f"configuration root must be a TOML table: {path}")

    return loaded


def _table(config: dict[str, Any], name: str) -> dict[str, Any]:
    value = config.get(name, {})
    if not isinstance(value, dict):
        raise ConfigError(f"[{name}] must be a TOML table")
    return value


def _resolve_path(value: str, *, base: Path) -> Path:
    expanded = os.path.expandvars(os.path.expanduser(value))
    path = Path(expanded)
    if not path.is_absolute():
        path = base / path
    return path.resolve()


def _parse_bool(value: Any, *, key: str) -> bool:
    if isinstance(value, bool):
        return value

    if isinstance(value, str):
        normalised = value.strip().lower()
        if normalised in {"1", "true", "yes", "on"}:
            return True
        if normalised in {"0", "false", "no", "off"}:
            return False

    raise ConfigError(f"{key} must be true or false")


def _parse_port(value: Any, *, key: str) -> int:
    try:
        port = int(value)
    except (TypeError, ValueError) as error:
        raise ConfigError(f"{key} must be an integer") from error

    if not 1 <= port <= 65535:
        raise ConfigError(f"{key} must be between 1 and 65535")

    return port


def load_config(*, default_app_root: Path) -> Open360Config:
    legacy_root = os.environ.get("OPEN360_ROOT")
    app_override = os.environ.get("OPEN360_APP_ROOT")

    if app_override:
        app_root = Path(app_override).expanduser().resolve()
    elif legacy_root:
        app_root = Path(legacy_root).expanduser().resolve()
    else:
        app_root = default_app_root.expanduser().resolve()

    config_path = _default_config_path()
    raw = _load_toml(config_path)
    storage = _table(raw, "storage")
    viewer = _table(raw, "viewer")
    source = _table(raw, "source")

    data_override = os.environ.get("OPEN360_DATA_ROOT")

    if data_override:
        data_root = _resolve_path(data_override, base=Path.cwd())
    elif legacy_root:
        data_root = Path(legacy_root).expanduser().resolve()
    elif "root" in storage:
        root_value = storage["root"]
        if not isinstance(root_value, str) or not root_value.strip():
            raise ConfigError("storage.root must be a non-empty string")
        data_root = _resolve_path(root_value, base=config_path.parent)
    else:
        # Backward-compatible default: code and data remain together.
        data_root = app_root

    viewer_host = os.environ.get(
        "OPEN360_VIEW_HOST",
        viewer.get("host", "127.0.0.1"),
    )
    if not isinstance(viewer_host, str) or not viewer_host.strip():
        raise ConfigError("viewer.host must be a non-empty string")
    viewer_host = viewer_host.strip()

    viewer_port = _parse_port(
        os.environ.get("OPEN360_VIEW_PORT", viewer.get("port", 8000)),
        key="viewer.port",
    )

    viewer_auto_open = _parse_bool(
        os.environ.get(
            "OPEN360_VIEW_AUTO_OPEN",
            viewer.get("auto_open", True),
        ),
        key="viewer.auto_open",
    )

    source_provider_value = os.environ.get(
        "OPEN360_SOURCE_PROVIDER",
        source.get("provider", "auto"),
    )
    if not isinstance(source_provider_value, str):
        raise ConfigError("source.provider must be a string")

    source_provider = source_provider_value.strip().lower()
    allowed_providers = {"auto", "linux-gvfs", "filesystem"}
    if source_provider not in allowed_providers:
        choices = ", ".join(sorted(allowed_providers))
        raise ConfigError(
            f"source.provider must be one of: {choices}"
        )

    source_path_value = os.environ.get(
        "OPEN360_SOURCE_PATH",
        source.get("path"),
    )

    if source_path_value is None:
        source_path = None
    else:
        if not isinstance(source_path_value, str) or not source_path_value.strip():
            raise ConfigError("source.path must be a non-empty string")
        source_path = _resolve_path(
            source_path_value,
            base=config_path.parent,
        )

    if source_provider == "filesystem" and source_path is None:
        raise ConfigError(
            "source.path is required when source.provider is filesystem"
        )

    if source_provider == "linux-gvfs" and source_path is not None:
        raise ConfigError(
            "source.path cannot be used when source.provider is linux-gvfs"
        )

    return Open360Config(
        app_root=app_root,
        data_root=data_root,
        config_path=config_path,
        config_loaded=config_path.is_file(),
        viewer_host=viewer_host,
        viewer_port=viewer_port,
        viewer_auto_open=viewer_auto_open,
        source_provider=source_provider,
        source_path=source_path,
    )


def config_value(config: Open360Config, key: str) -> str:
    values: dict[str, object] = {
        "app.root": config.app_root,
        "storage.root": config.data_root,
        "storage.originals": config.originals_dir,
        "storage.panoramas": config.panoramas_dir,
        "storage.logs": config.logs_dir,
        "storage.manifest": config.manifest_path,
        "storage.gallery": config.gallery_dir,
        "config.path": config.config_path,
        "config.loaded": config.config_loaded,
        "viewer.host": config.viewer_host,
        "viewer.port": config.viewer_port,
        "viewer.auto_open": config.viewer_auto_open,
        "source.provider": config.source_provider,
        "source.path": config.source_path or "",
    }

    if key not in values:
        raise ConfigError(f"unknown configuration key: {key}")

    value = values[key]
    if isinstance(value, bool):
        return "true" if value else "false"
    return str(value)
