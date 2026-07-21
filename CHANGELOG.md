# Changelog

All notable changes to Open360 are recorded here.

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
