# Open360 Architecture

Open360 provides a Linux-native workflow for importing, stitching and
viewing photographs from Samsung Gear 360 cameras. The SM-R210 workflow is
verified, while SM-C200 still-photo stitching is experimental.

## End-to-end workflow

~~~text
Samsung Gear 360
        |
        v
open360-mount
        |
        v
open360-sync
        |
        v
Verified originals archive
        |
        v
open360-stitch
        |
        v
Equirectangular panoramas
        |
        v
open360-gallery
        |
        v
Pannellum browser gallery
~~~

The `open360` command orchestrates these individual stages.

## Commands

### `bin/open360`

The main pipeline controller.

It:

1. mounts the camera;
2. imports and verifies media;
3. stitches photographs that have no existing panorama;
4. regenerates the gallery runtime and JSON manifest;
5. records a pipeline log.

### `bin/open360-mount`

Finds the Gear 360 MTP volume and attempts to mount it through GIO/GVFS.

It also detects when KDE's `kiod6` process owns the camera and prevents
GVFS from opening it.

### `bin/open360-sync`

Imports JPG and MP4 files from the camera.

For each new file it:

1. calculates the source SHA-256 hash;
2. copies into a temporary `.part` file;
3. hashes the copied file;
4. compares the two hashes;
5. renames the file into place only after successful verification;
6. records the import in `imported-files.tsv`.

Nothing is deleted from the camera.

### `bin/open360-stitch`

Wraps the vendored `gear360pano` stitcher.

It reads the camera model from the photograph's EXIF metadata and selects
the corresponding calibrated Hugin template. SM-R210 photographs use
`gear360sm-r210.pto`, while SM-C200 photographs use
`gear360sm-c200.pto`. Missing or unsupported camera models are rejected
rather than being stitched with an unsafe fallback template.

Completed panoramas are written under the matching capture-date directory.

Each photograph is processed inside a temporary workspace created beside
its final panorama. The result is validated with ExifTool and moved into
its final name only after stitching completes successfully. Because the
workspace and destination are on the same filesystem, finalisation is an
atomic rename.

A per-panorama lock prevents duplicate concurrent jobs. Temporary
workspaces and locks are removed after success, failure or interruption,
while a dedicated stitch log is retained under `logs/`.

### `bin/open360-gallery`

Scans the panorama archive and regenerates a writable gallery runtime
under the configured data root:

~~~text
gallery/
├── index.html
├── gallery.json
├── thumbnails/
├── jscss/
└── data -> ../panoramas
~~~

Static viewer assets are copied from the read-only application tree.
Manifest entries are ordered newest first.

### `bin/open360-view`

Regenerates the gallery runtime, starts a local Python HTTP server rooted
only at that runtime and opens the gallery in the default browser.

The server cannot browse the application tree, originals, logs or import
manifest.

### `bin/open360-status`

Reports:

- camera connection and mount state;
- current MTP owner;
- imported media counts;
- stitching backlog;
- gallery count;
- required dependencies;
- configured and effective source-provider readiness;
- first-run versus incomplete gallery state;
- project component health;
- Git status when a repository is present.

## Project directories

~~~text
Application root/
├── bin/                    Executable Open360 commands
├── docs/                   Architecture and development documentation
├── gallery/                Read-only browser-viewer source assets
├── lib/                    Shared shell support
├── open360lib/             Portable Python support
├── providers/              Source-provider implementations
└── vendor/gear360pano/     Vendored upstream stitching components

Data root/
├── gallery/                Generated, web-served gallery runtime
├── logs/                   Import, pipeline and viewer logs
├── originals/              Verified files copied from a source
├── panoramas/              Generated equirectangular photographs
└── imported-files.tsv      Hash-based import record
~~~

## Data ownership

The `originals` directory is the authoritative archive.

Files inside it must never be altered by stitching, gallery generation
or metadata experiments.

Everything under `panoramas` and the generated gallery runtime is
reproducible from the originals.

## Failure isolation

Each pipeline stage is also an independent command.

This means a failure in one component can be investigated without
running the entire workflow.

Examples:

~~~bash
./bin/open360-mount
./bin/open360-sync
./bin/open360-stitch originals/2026-07-18/360_0075.JPG
./bin/open360-gallery
./bin/open360-view
./bin/open360-status
~~~
