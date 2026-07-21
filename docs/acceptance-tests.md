# Open360 Acceptance Tests

## MVP end-to-end acceptance test

Date: 2026-07-18

Status: PASS

### Preconditions

- Open360 camera-to-browser workflow installed
- Samsung Gear 360 SM-R210 available
- camera contained one newly captured photograph
- existing media had already been imported and stitched

### Procedure

1. Capture a new photograph.
2. Connect the camera by USB.
3. Run:

~~~bash
./bin/open360
~~~

4. Run:

~~~bash
./bin/open360-view
~~~

### Expected result

The new photograph should be:

1. detected on the camera;
2. copied to the originals archive;
3. verified using SHA-256;
4. placed under its capture-date directory;
5. stitched into an equirectangular panorama;
6. added to the gallery JSON manifest;
7. viewable interactively in the browser.

### Observed result

All expected stages completed successfully.

The new photograph was imported, verified, stitched and made viewable in
the browser gallery.

---

## Repeat-run acceptance test

Status: PASS

### Procedure

Run the complete pipeline again without adding new camera media:

~~~bash
./bin/open360
~~~

### Expected result

- existing camera media is skipped;
- no duplicate originals are created;
- completed panoramas are not regenerated;
- gallery generation succeeds;
- no errors are reported.

### Observed result

Existing files were skipped, existing panoramas were not regenerated and
the pipeline completed without errors.

---

## MTP ownership diagnostic test

Status: PASS

### Procedure

Allow KDE's `kiod6` process to claim the camera, then run Open360.

### Expected result

Open360 should identify the ownership conflict and provide a clear
remedy rather than reporting an unexplained mount failure.

### Observed result

Open360 correctly reported that KDE owned the camera and advised closing
Dolphin and running:

~~~bash
pkill kiod6
~~~

After releasing the device, Open360 mounted the camera and completed
successfully.

---

## Automatic camera-mount test

Status: PASS

### Procedure

1. Disconnect the camera.
2. Reconnect it without manually mounting it.
3. Ensure KDE is not holding the device.
4. Run:

~~~bash
./bin/open360
~~~

### Expected result

Open360 should mount the MTP volume automatically and continue into the
import stage.

### Observed result

The camera was mounted automatically and the pipeline continued
successfully.

---

## Gallery runtime isolation smoke test

Status: AUTOMATED

Run:

~~~bash
./tests/smoke-gallery-isolation
~~~

### Expected result

- gallery generation succeeds with a read-only application root;
- runtime assets, manifest and thumbnails are written under the data root;
- the HTTP server exposes the gallery runtime only;
- application files, originals and logs return HTTP 404.

---

## Atomic stitching smoke test

Status: AUTOMATED

Run:

~~~bash
./tests/smoke-atomic-stitching
~~~

### Expected result

- paths containing spaces are processed correctly;
- a simulated blend failure leaves no final panorama;
- temporary workspaces and locks are removed after failure and success;
- an active lock prevents duplicate concurrent stitching;
- a stale lock is recovered safely;
- a completed panorama is validated before atomic finalisation;
- failed and successful jobs retain separate diagnostic logs.

## User-local installation and upgrade

Run:

~~~bash
./tests/smoke-user-install
~~~

The test uses temporary paths containing spaces and verifies that:

- the application, launchers and configuration are installed;
- every installed command reports the canonical version;
- gallery runtime files are written under the data root;
- an installed release does not require Git;
- reinstalling preserves existing configuration and user data;
- uninstalling removes only application files and recognised launchers;
- an unrelated command in the launcher directory is never overwritten.

## Installer boundary safety

Run:

~~~bash
./tests/smoke-installer-boundaries
~~~

The test verifies that the installer refuses layouts where:

- the application and data roots are the same or nested;
- the data root is `/`;
- configuration or launcher directories are inside the application root;
- the application root overlaps the source tree.

---

## Release archive validation

Status: AUTOMATED

After creating the versioned source archive, run:

~~~bash
./tests/check-release-archive \
    open360-vVERSION-source.tar.gz \
    VERSION
~~~

### Expected result

- archive paths are safe and contained under one versioned directory;
- required source, licence and attribution files are present;
- local configuration, originals, panoramas, logs and generated gallery files
  are absent;
- every command reports the same version;
- syntax checks and all smoke tests pass from the extracted Git-free archive.

---

## v1.0 installed-camera acceptance test

Status: PASS — 2026-07-21

This test was completed using the installed `v1.0.0` release archive rather
than the development checkout.

### Preconditions

- install from the `v1.0.0` source archive rather than from the development
  checkout;
- all dependencies report `OK` in `open360-status`;
- connect an SM-R210 containing at least one newly captured JPEG;
- preserve an existing imported photograph so repeat-run behaviour is exercised.

### Procedure

1. Run `open360-status` and save the output.
2. Run `open360`.
3. Confirm that the new source file is hashed, copied, verified and finalised.
4. Confirm that the corresponding panorama is stitched successfully.
5. Run `open360-view` and inspect the new panorama interactively.
6. Stop the viewer and run `open360` again without taking another photograph.
7. Run `open360 --full-scan` once to exercise the audit path.
8. Run `open360-status` again.

### Expected result

- the new photograph is imported exactly once;
- the original is unchanged after stitching and gallery generation;
- the panorama is complete and viewable;
- the repeat run uses the fast skip path and does not restitch;
- the full scan content-hashes existing source media without duplicating it;
- all stages exit successfully and the final status reports no problems;
- originals, panoramas, gallery data and logs remain under the configured data
  root rather than the application root.

### Test record

~~~text
Distribution: CachyOS
Desktop environment: KDE Plasma
Open360 version: 1.0.0
Source provider: linux-gvfs
Camera firmware: Not recorded
Result: PASS
Notes: A newly captured photograph completed verified import, atomic stitching,
gallery generation and interactive viewing from an isolated installed release.
~~~
