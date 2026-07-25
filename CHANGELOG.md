# Changelog

All notable changes to Open360 are recorded here.

## Unreleased

- Add experimental still-photo stitching support for the Samsung Gear 360 SM-C200.
- Select SM-R210 and SM-C200 Hugin templates from EXIF `Model` metadata.
- Reject photographs with missing or unsupported camera-model metadata instead of using an unsafe fallback template.
- Add automated coverage for both supported models and the model-rejection paths.

## 1.0.0

- Publish the first stable Linux source release after installed real-camera acceptance testing.
- Keep `--version` available even when user configuration is invalid.
- Make fresh-install diagnostics distinguish an ungenerated gallery from a fault.
- Report the effective source provider and validate provider readiness.
- Distinguish required provider commands from optional camera diagnostics.
- Reject installer layouts that could place user data, configuration or launchers inside the replaceable application tree.
- Warn clearly when the unauthenticated gallery server is bound beyond localhost.
- Add release-archive validation and a final installed-camera acceptance checklist.
- Remove the legacy tracked `gallery/data` symlink from source releases.
- Clarify current still-photo and video-support boundaries.

## 0.9.3

- Add the Open360 MIT licence under the Rockhop name.
- Add consolidated third-party notices.
- Introduce a canonical `VERSION` file and `--version` support.
- Add a safe user-local installer and uninstaller.
- Make Git optional for installed releases.
- Accept ImageMagick installations that provide either `magick` or `convert`.
- Add a clean installation, upgrade and uninstall smoke test.

## 0.9.2

- Make panorama stitching atomic and failure-safe.
- Add isolated temporary workspaces, per-image locks and stitch logs.
- Validate completed panorama output before finalisation.
- Harden paths containing spaces in the vendored stitcher.

## 0.9.1

- Move the generated gallery runtime under the writable data root.
- Serve only gallery content rather than the whole application directory.
- Remove unused legacy Video.js and filename-list assets.

## 0.9.0

- Add configurable application and data locations.
- Separate media-source providers from verified importing.
- Add filesystem and SD-card importing alongside Linux GVFS/MTP.
