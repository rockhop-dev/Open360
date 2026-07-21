# Open360 source providers

Open360 separates source discovery from media importing.

A source provider locates a directory containing camera media and prints
that directory to standard output. The importer receives the resolved
directory through `open360-sync --source` and does not need to know how
the source was discovered.

## Linux GVFS provider

`providers/linux-gvfs` locates a mounted Samsung Gear 360 exposed by
GIO/GVFS. Camera mounting remains the responsibility of
`bin/open360-mount`.

The normal connected-camera workflow remains:

```bash
./bin/open360
```

## Filesystem provider

`providers/filesystem` accepts any of these locations:

- the camera media directory itself;
- an SD-card root containing `DCIM/100PHOTO`;
- a copied camera tree containing `Card/DCIM/100PHOTO`.

Run the complete pipeline from an SD card or copied folder with:

```bash
./bin/open360 --source /path/to/source
```

Use `--full-scan` when a complete content-hash audit is desired:

```bash
./bin/open360 --source /path/to/source --full-scan
```

## Provider contract

A provider must:

1. exit with status zero when exactly one usable media directory is found;
2. print only the resolved media-directory path to standard output;
3. write explanations and errors to standard error;
4. return a non-zero status when the source is unavailable or ambiguous.

The media directory supplied to the importer contains supported files at
its top level. Open360 currently recognises JPEG photographs and MP4
videos.

This contract is intentionally small so future Linux, Windows, macOS,
and Wi-Fi providers can feed the same importer.

## Selecting a provider through configuration

The default source can be stored in `~/.config/open360/config.toml`:

```toml
[source]
provider = "filesystem"
path = "/run/media/your-name/CAMERA"
```

With that configuration, the normal command uses the filesystem source
without requiring `--source` each time:

```bash
./bin/open360
```

`source.provider = "auto"` selects the filesystem provider when a path
is configured and otherwise retains the connected-camera GVFS workflow.
Command-line `--provider` and `--source` options override the configured
source for a single run.
