# Open360 configuration

Open360 works without a configuration file. Its backward-compatible
defaults keep application files and user data in the repository and use
the connected Gear 360 through the Linux GIO/GVFS provider.

User configuration is read from:

```text
~/.config/open360/config.toml
```

Set `OPEN360_CONFIG` to use another configuration file. The user-local
installer creates this file automatically and configures the default archive
at `~/Pictures/Open360`; the repository-local defaults are retained for
development checkouts.

## Create a configuration file

Copy the supplied example:

```bash
mkdir -p ~/.config/open360
cp config/open360.example.toml ~/.config/open360/config.toml
```

Inspect the resolved result with:

```bash
./bin/open360-config show
```

## Storage

```toml
[storage]
root = "~/Pictures/Open360"
```

The configured root contains:

```text
originals/
panoramas/
logs/
imported-files.tsv
gallery/
```

Relative paths are resolved relative to the configuration file.
Tilde and environment-variable expansion are supported.

## Source provider

The provider may be `auto`, `linux-gvfs`, or `filesystem`.

```toml
[source]
provider = "auto"
```

`auto` uses the filesystem provider when `source.path` is configured;
otherwise it uses the Linux GVFS provider.

To make an SD card or copied camera folder the default source:

```toml
[source]
provider = "filesystem"
path = "/run/media/your-name/CAMERA"
```

The path may point to the media directory itself, an SD-card root
containing `DCIM/100PHOTO`, or a copied camera tree containing
`Card/DCIM/100PHOTO`.

Command-line options override source configuration for one run:

```bash
./bin/open360 --source /path/to/card
./bin/open360 --provider filesystem --source /path/to/card
./bin/open360 --provider linux-gvfs
```

## Viewer

```toml
[viewer]
host = "127.0.0.1"
port = 8000
auto_open = true
```

Keep the default loopback host unless the gallery is intentionally being
made available to other devices on a trusted network.

Open360's built-in web server does not provide authentication, access control or
HTTPS. When a non-loopback host is configured, anyone able to reach the listening
address can view the generated panoramas. `open360-view` prints a warning in
that mode.

The viewer serves only the generated `gallery/` runtime under the data root. It
does not expose the application tree, originals, logs or import manifest.

## Environment overrides

These variables take precedence over the configuration file:

```text
OPEN360_APP_ROOT
OPEN360_DATA_ROOT
OPEN360_SOURCE_PROVIDER
OPEN360_SOURCE_PATH
OPEN360_VIEW_HOST
OPEN360_VIEW_PORT
OPEN360_VIEW_AUTO_OPEN
```

`OPEN360_ROOT` remains supported as a legacy override for both the
application and data root.
