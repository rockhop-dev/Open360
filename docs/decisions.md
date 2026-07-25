# Open360 Decision Record

This file records important technical decisions and the reasoning behind
them.

## Preserve originals unchanged

### Decision

Imported camera files are treated as immutable originals.

### Reason

Stitching algorithms, metadata handling and output formats may improve
over time. Keeping the source files untouched allows all generated
content to be rebuilt safely.

### Consequence

Open360 never edits or deletes an imported original.

---

## Verify imports with SHA-256

### Decision

A newly imported file is hashed before and after copying.

### Reason

MTP transfers can fail or be interrupted. A successful copy command
does not prove that the resulting file is identical to the camera file.

### Consequence

An imported file is only finalised after both hashes match.

---

## Copy through a temporary `.part` file

### Decision

Files are copied to a temporary name before being renamed into place.

### Reason

A partially copied file should never look like a valid completed import.

### Consequence

Interrupted transfers leave a recognisable temporary file rather than a
damaged file with its final name.

---

## Keep pipeline stages separate

### Decision

Mounting, importing, stitching, gallery generation and viewing are
implemented as separate commands.

### Reason

Small components are easier to understand, test and troubleshoot than
one large script.

### Consequence

The main `open360` command coordinates existing stages rather than
implementing every operation itself.

---

## Reuse gear360pano

### Decision

Use the existing MIT-licensed `gear360pano` project and its calibrated
SM-R210 Hugin template.

### Reason

It had already produced good, viewable panoramas during the original
proof of concept.

Reimplementing dual-fisheye projection would have repeated solved work
and delayed the usable camera-to-browser workflow.

### Alternatives considered

- FFmpeg `v360`
- a new Hugin calibration
- a custom projection and blending implementation

### Revisit when

The current stitcher demonstrates a specific quality, compatibility or
maintenance limitation.

---

## Vendor the required stitching files

### Decision

Keep the required `gear360pano` script, template and MIT licence inside
the Open360 repository.

### Reason

This preserves the exact known-good upstream revision and avoids
depending on a separately installed checkout in the user's home
directory.

### Consequence

Upstream attribution and licence files must remain included.

---

## Select stitching templates from EXIF camera metadata

### Decision

Read the photograph's EXIF `Model` value before stitching and explicitly
select the corresponding vendored Hugin template.

`SM-R210` uses `gear360sm-r210.pto`, while `SM-C200` uses
`gear360sm-c200.pto`. Photographs with missing or unsupported model metadata
are rejected.

### Reason

The calibrated templates are specific to each camera model. Silently using a
default template for an unknown photograph could produce distorted or
misaligned output while appearing to succeed.

Explicit model handling preserves the verified SM-R210 workflow and allows
SM-C200 still-photo support to be added without weakening validation.

### Alternatives considered

- continue hard-coding the SM-R210 template;
- inherit `gear360pano`'s fallback to the SM-C200 template;
- infer the camera model from image dimensions or filenames.

### Consequence

Support for any additional camera model requires an explicit model mapping,
a suitable vendored template, automated selection tests and updated
documentation.

SM-C200 support remains experimental until output from genuine C200
photographs has been visually validated.

---

## Use GIO/GVFS for the first MTP implementation

### Decision

Access the camera through its GVFS mount.

### Reason

GVFS exposes the MTP camera through a filesystem-like path and allowed a
working importer to be built quickly.

### Known limitation

KDE's KIO subsystem may claim the camera through `kiod6`, preventing
GVFS from opening it.

### Future possibility

A direct libmtp backend may provide better desktop independence and
headless operation.

---

## Do not kill `kiod6` silently

### Decision

Open360 diagnoses the KDE conflict but does not automatically terminate
the process.

### Reason

A program should not unexpectedly kill a user's desktop service or
interrupt an open file-manager transfer.

### Future possibility

An explicit `--claim-camera` option could request permission before
releasing the KDE-owned device.

---

## Serve the gallery over HTTP

### Decision

Use a local Python HTTP server rather than opening `index.html` directly.

### Reason

The gallery fetches `gallery.json` and panoramic image data. Browser
security restrictions often block these requests from a `file://` page.


---

## Isolate the gallery runtime

### Decision

Generate the runnable gallery under the writable data root and serve
only that directory over HTTP.

Keep the tracked HTML, CSS, JavaScript and Pannellum files in the
application tree as read-only source assets.

### Reason

Packaged application directories may be read-only. Serving the entire
application or data root could also expose source files, originals, logs
or the import manifest.

### Consequence

`open360-gallery` copies the required static assets into the generated
gallery runtime, while `open360-view` uses that runtime as the HTTP
server root.

---

## Avoid a database for now

### Decision

Use a tab-separated import manifest rather than SQLite.

### Reason

The current data model is small and simple. A readable text file is easy
to inspect, back up and debug.

### Revisit when

Open360 needs richer metadata searches, editing, tagging or substantial
multi-camera support.

---

## Keep generated media out of Git

### Decision

Original photographs, panoramas, logs and generated gallery indexes are
ignored by Git.

### Reason

Git should track source code, configuration and documentation, not
large personal media files or reproducible output.

---

## Target a portable architecture

### Decision

Open360's long-term goal is a cross-platform application.

Core importing, verification, stitching, metadata and gallery behaviour
should remain independent of the operating system.

Camera discovery and media transfer should be implemented through
platform-specific providers.

### Current implementation

The first working provider uses GIO and GVFS on Linux.

This provider is a proven reference implementation, not the permanent
definition of how Open360 must access a camera.

### Intended providers

- Linux GIO/GVFS
- Linux direct libmtp
- Windows Portable Devices
- macOS ImageCaptureCore
- ordinary filesystem or SD-card folders
- possible future Wi-Fi camera access

### Reason

Completing and testing one real implementation first establishes the
behaviour that future portable implementations must preserve.

Prematurely designing every platform backend before the workflow was
known would have added abstraction without evidence.

### Consequence

New core features should avoid unnecessary assumptions about Linux
paths, commands or desktop services.

---

## Finalise panoramas atomically

### Decision

Run each stitch inside an isolated workspace located beside the final
panorama, validate the generated image, then rename it into place.

Use a per-panorama lock directory to prevent two processes from stitching
the same photograph simultaneously.

### Reason

The upstream stitcher writes directly to its requested output. A failed or
interrupted blend could otherwise leave a non-empty partial file with the
name of a completed panorama.

Creating the workspace inside the destination directory keeps temporary
and final files on one filesystem, allowing the final rename to be atomic.

### Consequence

Failed or interrupted jobs leave no final panorama and no reusable partial
output. Their diagnostic log remains available under `logs/`. Stale locks
from abnormal termination are detected and removed when no owning process
is still running.

---

## Install application files separately from user data

### Decision

The first public Linux installation method is user-local. It installs
application files under the user's XDG data area, creates command launchers
in `~/.local/bin`, and stores originals and generated media in a separately
configured data root.

The installer may replace only a directory carrying Open360's installation
marker. Upgrades preserve existing configuration and user data. The
uninstaller removes application files and recognised launchers but does not
delete the archive or configuration.

Custom installation paths must keep the replaceable application tree separate
from the durable data root. Configuration and command-launcher directories may
not be placed inside the application root. The installer rejects overlapping
layouts before writing anything.

### Reason

Open360 must support safe upgrades without requiring administrator access or
risking the only copy of a camera original. Separating code from data also
prepares the project for conventional Linux packages and sandboxed formats.

---

## Use a canonical version file

### Decision

The release version is stored in the top-level `VERSION` file. User-facing
commands expose it through `--version`. Git metadata is optional diagnostic
information rather than a runtime requirement.

### Reason

Installed source archives do not necessarily contain a Git repository. A
small tracked version file gives packaged and development installations the
same predictable version source.
