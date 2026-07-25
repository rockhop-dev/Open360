# Release process

This document describes the source-release process used before Open360 gains
native distribution packages.

## Prepare the version

1. Update `VERSION`.
2. Add the release notes to `CHANGELOG.md`.
3. Update release-status wording in `README.md` when appropriate.
4. Run syntax and smoke tests.
5. Perform a real camera import and stitch acceptance test when camera-facing
   behaviour changed.
6. For a release candidate or final release, test the installed commands rather
   than relying only on the source checkout.

Release-candidate versions use forms such as `1.0.0-rc1`, while final
releases use forms such as `1.0.0`. Git tags add the leading `v`, for example
`v1.0.0-rc1` and `v1.0.0`.

## Required checks

~~~bash
for file in \
    bin/open360 \
    bin/open360-mount \
    bin/open360-status \
    bin/open360-stitch \
    bin/open360-sync \
    bin/open360-view \
    lib/open360-common.sh \
    providers/filesystem \
    providers/linux-gvfs \
    install.sh \
    uninstall.sh \
    tests/check-release-archive \
    tests/smoke-* \
    vendor/gear360pano/gear360pano.sh
do
    bash -n "$file" || exit 1
done

python3 - <<'PYEOF'
from pathlib import Path

for name in (
    "bin/open360-config",
    "bin/open360-gallery",
    "open360lib/config.py",
    "open360lib/version.py",
):
    path = Path(name)
    compile(path.read_text(encoding="utf-8"), str(path), "exec")
PYEOF

./tests/smoke-filesystem-provider
./tests/smoke-gallery-isolation
./tests/smoke-atomic-stitching
./tests/smoke-installer-boundaries
./tests/smoke-user-install
~~~

When Node.js is available:

~~~bash
node --check gallery/jscss/open360.js
~~~

## Create the release commit and annotated tag

~~~bash
VERSION="$(<VERSION)"

git status --short --branch
git diff --check
git add -A
git commit -m "Prepare Open360 $VERSION"
git tag -a "v$VERSION" -m "Open360 v$VERSION — RELEASE SUMMARY"
~~~

Release tags are annotated so plain `git describe` reports the current release.

## Create and validate the source archive

~~~bash
VERSION="$(<VERSION)"
ARCHIVE="open360-v$VERSION-source.tar.gz"

git archive \
    --format=tar.gz \
    --prefix="open360-v$VERSION/" \
    --output="$ARCHIVE" \
    "v$VERSION"

./tests/check-release-archive "$ARCHIVE" "$VERSION"
sha256sum "$ARCHIVE" > "$ARCHIVE.sha256"
~~~

Use `--quick` for a structural and syntax-only archive check while iterating.
The published release must pass the default full check with all smoke tests.

The archive checker extracts the release into an isolated temporary directory
and verifies:

- safe archive paths and exactly one versioned top-level directory;
- required source, licence and attribution files;
- absence of Git data, local configuration, originals, panoramas, logs and
  generated gallery files;
- executable permissions and consistent `--version` output;
- Bash, Python and optional JavaScript syntax;
- the complete automated smoke-test suite from the extracted, Git-free release.

Inspect the final listing as a human as well:

~~~bash
tar -tzf "$ARCHIVE" | sed -n '1,200p'
~~~

## Final acceptance test

Before tagging `1.0.0`, install the release archive into a clean temporary or
secondary user environment and run the checklist in
[`acceptance-tests.md`](acceptance-tests.md). At minimum, complete one full
SM-R210 workflow:

~~~text
new camera photograph
→ verified import
→ panorama stitch
→ gallery generation
→ browser viewing
→ repeat run with no duplicate import or restitch
~~~

For any release that changes camera-model detection, template selection or
stitching behaviour, also test every available supported model.

SM-C200 support must remain labelled experimental until a genuine C200
photograph has been stitched and visually inspected. Record the source camera,
input dimensions, selected template and result in `acceptance-tests.md`.

Record the environment and result in the acceptance-test document before the
final tag is published.
