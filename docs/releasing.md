# Release process

This document describes the source-release process used before Open360 gains
native distribution packages.

## Prepare the version

1. Update `VERSION`.
2. Add the release notes to `CHANGELOG.md`.
3. Run all syntax and smoke tests.
4. Perform a real camera import and stitch acceptance test when camera-facing
   behaviour changed.

## Required checks

~~~bash
for file in bin/open360 bin/open360-mount bin/open360-status \
    bin/open360-stitch bin/open360-sync bin/open360-view \
    lib/open360-common.sh providers/filesystem providers/linux-gvfs \
    install.sh uninstall.sh tests/smoke-*; do
    bash -n "$file" || exit 1
done

PYTHONDONTWRITEBYTECODE=1 python3 -m py_compile \
    bin/open360-config \
    bin/open360-gallery \
    open360lib/config.py \
    open360lib/version.py

./tests/smoke-filesystem-provider
./tests/smoke-gallery-isolation
./tests/smoke-atomic-stitching
./tests/smoke-user-install
~~~

When Node.js is available:

~~~bash
node --check gallery/jscss/open360.js
~~~

## Create the release commit and tag

~~~bash
git status --short --branch
git diff --check
git commit -m "Prepare Open360 VERSION"
git tag -a vVERSION -m "Open360 vVERSION — RELEASE SUMMARY"
~~~

Release tags are annotated so plain `git describe` reports the current
release.

## Create the source archive

~~~bash
git archive \
    --format=tar.gz \
    --prefix=open360-vVERSION/ \
    --output=open360-vVERSION-source.tar.gz \
    vVERSION
~~~

Inspect the archive before publishing it. It must contain `LICENSE`,
`THIRD_PARTY_NOTICES.md`, `VERSION`, `install.sh` and `uninstall.sh`, while
excluding originals, panoramas, logs, generated gallery data and local
configuration.
