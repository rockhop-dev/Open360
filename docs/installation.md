# Installing Open360 on Linux

Open360 currently targets Linux and the Samsung Gear 360 SM-R210. It can import
directly from a connected SM-R210 through GIO/GVFS, or from an SD card or
ordinary folder through the filesystem provider.

Experimental SM-C200 still-photo stitching is also included. Direct C200 camera
mounting and real-camera stitching quality have not yet been validated.

## Requirements

Open360 does not bundle its processing tools. The core workflow requires:

- Bash 4 or newer;
- Python 3.11 or newer, including the standard-library `tomllib` module;
- GNU userland commands used by the scripts, including `sha256sum`, `find`,
  `sort`, `stat`, `date`, `cp`, `mv`, `touch`, `readlink` and `mktemp`;
- ExifTool (`exiftool`);
- Hugin's remapper (`nona`);
- Enblend (`enblend`);
- ImageMagick, providing either `magick` or the compatible `convert` command.

The connected-camera provider additionally requires:

- GIO (`gio`);
- a working GVFS MTP backend supplied by the Linux distribution or desktop.

USB utilities (`lsusb`) and `lsof` are strongly recommended for diagnosing
whether the camera is connected and which desktop process owns it, but the mount
operation itself can still work without those diagnostic commands.

`xdg-open` is optional and is used to open the gallery automatically. The
filesystem and SD-card provider does not require the GVFS-only commands.

Package names differ between distributions. Search the distribution's package
manager for the command names above, then use `open360-status` to confirm that
the required executables are visible in `PATH`.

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
It never overwrites an existing configuration file or user archive. Running the
installer again upgrades the application in place while preserving both.

The application root is replaceable during upgrades, so the installer refuses
custom layouts that put the data root, configuration file or command-launcher
directory inside it.

Ensure `~/.local/bin` is in `PATH`, then check the installation:

~~~bash
open360 --version
open360-status
~~~

On a brand-new installation, `open360-status` may show:

~~~text
Gallery runtime          NOT GENERATED YET
gallery/data link        NOT GENERATED YET
~~~

That is a normal first-run state. The gallery runtime is created by
`open360`, `open360-gallery` or `open360-view`.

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

The application root and data root must not overlap. The configuration file and
launcher directory must not be placed inside the application root.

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

MP4 files are imported and preserved, but the current release stitches and
views still photographs only.

## Upgrading

Extract the newer release and run its installer with the same options. A
recognised prior Open360 user installation is replaced only after the new
application has been staged and validated. Existing configuration and data are
not overwritten.

When changing installation locations, uninstall the old application first or
use a separate launcher directory. The installer deliberately refuses to
replace launchers belonging to another Open360 application root.

## Uninstalling

~~~bash
open360-uninstall
~~~

The uninstaller removes the application and its recognised launchers. It
preserves the configuration file and all originals, panoramas, logs and gallery
data. Remove those separately only after confirming they are no longer needed.

## Test reports

For `1.0.0` and later releases, a useful test report includes:

- distribution and desktop environment;
- Python, Hugin, Enblend, ExifTool and ImageMagick versions;
- whether the source was USB/GVFS, SD card or a copied folder;
- `open360-status` output with personal paths redacted if desired;
- the relevant log file when a stage fails.
