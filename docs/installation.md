# Installing Open360 on Linux

Open360 currently targets Linux. It can import directly from a connected
Samsung Gear 360 SM-R210 through GIO/GVFS, or from an SD card or ordinary
folder through the filesystem provider.

## Requirements

Open360's core workflow requires these commands:

- Bash 4 or newer
- Python 3.11 or newer
- `sha256sum`
- ExifTool (`exiftool`)
- Hugin's remapper (`nona`)
- Enblend (`enblend`)
- ImageMagick, providing either `magick` or the compatible `convert` command

The Linux GIO/GVFS camera provider additionally uses:

- `gio`
- `lsusb`
- `lsof`

`xdg-open` is optional and is used to open the gallery automatically.
The filesystem and SD-card provider does not require the GVFS-only commands.

## User-local installation

From an extracted Open360 release or a source checkout:

~~~bash
./install.sh
~~~

The default locations are:

~~~text
Application: ~/.local/share/open360/app
Commands:    ~/.local/bin
Config:      ~/.config/open360/config.toml
Data:        ~/Pictures/Open360
~~~

The installer creates command launchers without modifying system directories.
It never deletes or replaces an existing configuration file or user archive.
Running the installer again upgrades the application in place while preserving
configuration and data.

Ensure `~/.local/bin` is in `PATH`, then check the installation:

~~~bash
open360 --version
open360-status
~~~

## Custom locations

~~~bash
./install.sh \
    --app-root "$HOME/Applications/Open360" \
    --bin-dir "$HOME/bin" \
    --data-root "/path/to/Open360 archive"
~~~

Use `--config FILE` when the launchers should always use a non-default
configuration path. `--no-config` is intended for advanced installations that
supply configuration through environment variables.

## First use

Connected camera:

~~~bash
open360
~~~

SD card or copied folder:

~~~bash
open360 --source /path/to/card
~~~

Open the gallery:

~~~bash
open360-view
~~~

## Upgrading

Extract the newer release and run its installer with the same options. A
recognised prior Open360 user installation is replaced only after the new
application has been staged and validated. Existing configuration and data are
not overwritten.

## Uninstalling

~~~bash
open360-uninstall
~~~

The uninstaller removes the application and its launchers. It deliberately
preserves the configuration file and all originals, panoramas, logs and gallery
data. Remove those separately only after confirming they are no longer needed.
