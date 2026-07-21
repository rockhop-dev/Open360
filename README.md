# Open360

Open360 is a Linux-native workflow for importing, verifying, stitching
and viewing photographs from the Samsung Gear 360 SM-R210.

## Current workflow

Open360 can:

- detect and mount the camera over MTP;
- identify KDE/GVFS ownership conflicts;
- import JPG and MP4 files;
- verify new imports with SHA-256;
- preserve camera originals unchanged;
- stitch dual-fisheye photographs into equirectangular panoramas;
- generate an isolated browser-gallery runtime under the data root;
- serve and open the gallery locally;
- report project and dependency status.

## Quick start

Import new media, stitch photographs and update the gallery:

~~~bash
./bin/open360
~~~

Open the panorama gallery:

~~~bash
./bin/open360-view
~~~

Check the camera, archive, dependencies and project state:

~~~bash
./bin/open360-status
~~~

## Commands

| Command | Purpose |
|---|---|
| `bin/open360` | Run the complete import, stitch and gallery pipeline |
| `bin/open360-mount` | Detect and mount the Gear 360 |
| `bin/open360-sync` | Import and verify camera media |
| `bin/open360-stitch` | Stitch one imported photograph |
| `bin/open360-gallery` | Regenerate the gallery index |
| `bin/open360-view` | Start and open the browser gallery |
| `bin/open360-status` | Display diagnostic information |

## Project status

The first complete camera-to-browser workflow has passed its end-to-end
acceptance test:

~~~text
new camera photograph
        |
        v
automatic MTP mount
        |
        v
verified import
        |
        v
equirectangular stitch
        |
        v
gallery update
        |
        v
interactive browser viewer
~~~

Open360 remains under active development.

## Third-party components

Open360 currently incorporates selected components from
`ultramango/gear360pano`, including its calibrated SM-R210 Hugin
template. The vendored files retain their upstream MIT licence and
attribution.

The browser viewer uses Pannellum. Its relevant licence information is
retained in the gallery assets. The local viewer serves only the generated
gallery runtime, not originals, logs or application files.

## Documentation

- [Architecture](docs/architecture.md)
- [Technical decisions](docs/decisions.md)
- [Troubleshooting](docs/troubleshooting.md)
- [Acceptance tests](docs/acceptance-tests.md)

## Project documentation

- [Roadmap](docs/roadmap.md)
