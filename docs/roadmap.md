# Open360 Roadmap

This roadmap records intended direction rather than fixed deadlines.
Version numbers and ordering may change as real-world testing reveals
better priorities.

## Completed foundation

### v0.1–v0.8

- Samsung Gear 360 SM-R210 detection
- Verified and repeatable media importing
- Automatic MTP mount handling
- Known-good panorama stitching
- End-to-end processing pipeline
- Generated gallery metadata and thumbnails
- Responsive searchable panorama gallery
- Fast repeat-import scanning
- Real-world workflow testing

## v0.9 — Configuration and source providers

- Replace hard-coded installation and archive paths with configuration
- Add a filesystem and SD-card import provider
- Separate source discovery from portable import behaviour
- Preserve existing GVFS support as the first Linux camera provider
- Define stable provider behaviour and error reporting

## v0.9.3 — Release infrastructure

- Add project and third-party licensing files
- Add canonical version reporting
- Add safe user-local installation and upgrade support
- Add a data-preserving uninstaller
- Add a clean-install smoke test

## v1.0 — Stable Linux release

### v1.0.0-rc1

- Complete installation and dependency documentation
- Improve first-run diagnostics and installer boundary safety
- Add Git-free release-archive validation
- Run the final installed-camera acceptance checklist
- Gather clean-system and broader-user test feedback

### v1.0.0

- Resolve release-candidate defects
- Record the final installed-camera acceptance result
- Publish the first stable Linux source release

## Post-v1.0 camera compatibility

- Add explicit EXIF camera-model detection before stitching
- Select separate calibrated templates for SM-R210 and SM-C200 photographs
- Reject missing and unsupported camera-model metadata
- Add automated R210 and C200 template-selection coverage
- Validate SM-C200 output using genuine camera photographs
- Keep the SM-R210 workflow as the verified hardware baseline

## v1.1 — Portable application core

- Move portable orchestration out of platform-specific shell scripts
- Expose structured progress, results and errors
- Retain the command-line interface
- Add controlled parallel batch stitching
- Select conservative worker counts based on CPU and memory
- Keep temporary files and logs isolated per stitching job
- Support orderly cancellation and partial failure recovery

## v1.2 — Desktop GUI

- Show camera and source connection status
- Provide graphical import and stitching controls
- Display processing progress and useful error messages
- Provide configuration, logs and diagnostics
- Integrate or embed the existing panorama gallery
- Allow normal use without requiring a terminal

## v1.3 — Gallery management

### Initial management features

- Download generated panoramas
- Assign editable display titles without changing physical filenames
- Hide and restore gallery items
- Move generated or complete items into a recoverable Open360 trash area
- Export a panorama or a panorama plus portable viewer

### Later management features

- Rename physical files while preserving all internal relationships
- Integrate native operating-system sharing facilities
- Consider optional hosted public sharing separately

## Future platform work

- Linux direct-libmtp provider
- Windows Portable Devices provider
- macOS ImageCaptureCore provider
- Native packages or installers
- Flatpak packaging after camera access is proven inside the sandbox
- Possible future Wi-Fi camera provider

## Design principles

- Preserve untouched camera originals by default
- Never perform destructive operations without explicit confirmation
- Prefer recoverable trash over immediate permanent deletion
- Keep platform-specific camera access outside the portable core
- Maintain CLI functionality even after a GUI is introduced
- Optimise only after measuring real-world behaviour
