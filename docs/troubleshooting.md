# Open360 Troubleshooting

Start with the installed command:

~~~bash
open360-status
~~~

From a source checkout, use `./bin/open360-status` instead.

## Status reports missing core commands

Open360 does not bundle Hugin, Enblend, ExifTool or ImageMagick. Install the
missing command through the Linux distribution's package manager, then run
`open360-status` again.

The connected-camera provider needs `gio` and a working GVFS MTP backend.
`lsusb` and `lsof` improve connection and ownership diagnostics. None of those
GVFS-specific commands are required when importing from an SD card or ordinary
folder through the filesystem provider.

## Gallery runtime says `NOT GENERATED YET`

This is normal on a fresh installation with no generated gallery. Run one of:

~~~bash
open360
open360-gallery
open360-view
~~~

If the status says `MISSING OR INCOMPLETE` instead, a partial gallery runtime
exists or panoramas are present without a usable manifest. Run
`open360-gallery` and review its error output.

## Camera connected but cannot be mounted

Typical error:

~~~text
Unable to open MTP device
~~~

Check which process owns the USB device:

~~~bash
lsusb | grep '04e8:6860'
~~~

Use the reported bus and device numbers:

~~~bash
lsof /dev/bus/usb/BBB/DDD
~~~

If `kiod6` owns it:

1. close Dolphin windows displaying the camera;
2. run:

~~~bash
pkill kiod6
~~~

3. retry Open360.

KDE normally restarts `kiod6` automatically when it is next needed.

## Camera is visible in `lsusb` but absent from Open360

Check GIO's known volumes:

~~~bash
gio mount -li
~~~

The Gear 360 should have an activation root resembling:

~~~text
mtp://Samsung_SAMSUNG_Tizen_DEVICE_IDENTIFIER/
~~~

Try the mount helper directly:

~~~bash
./bin/open360-mount
~~~

## Import reports every file as skipped

This is normal when all camera files already exist in the import
manifest.

Normal repeat imports use the metadata fast path and avoid reading each
complete camera file again. Use `--full-scan` when a complete hash audit is
required.

## Panorama is not generated

Run the stitch command directly:

~~~bash
./bin/open360-stitch originals/YYYY-MM-DD/360_NNNN.JPG
~~~

Then check:

~~~bash
./bin/open360-status
~~~

Required stitching commands include:

~~~text
nona
enblend
exiftool
~~~

Each stitch has a dedicated log under:

~~~text
logs/stitch_YYYY-MM-DD_NAME_TIMESTAMP_PID.log
~~~

A failed stitch should not leave a panorama with its final filename.
Open360 removes its temporary workspace automatically. If a process was
terminated abnormally, a later run may report that it is removing a stale
lock before retrying.

An active-lock message means another Open360 process is already stitching
the same photograph. Allow that process to finish rather than deleting the
lock manually.

## Gallery page does not load correctly

Do not open `gallery/index.html` directly from the filesystem.

Use:

~~~bash
./bin/open360-view
~~~

The gallery should open at:

~~~text
http://127.0.0.1:8000/
~~~

The built-in server has no authentication or HTTPS. Keep it bound to localhost
unless generated panoramas are intentionally being shared on a trusted network.
Open360 prints a warning when the configured host is not a loopback address.

## Port 8000 is already in use

Choose another port:

~~~bash
./bin/open360-view --port 8001
~~~

## Panorama exists but is absent from the gallery

Regenerate the gallery manifest:

~~~bash
./bin/open360-gallery
~~~

Then inspect the resolved gallery runtime and manifest:

~~~bash
GALLERY_DIR="$(./bin/open360-config get storage.gallery)"
python3 -m json.tool "$GALLERY_DIR/gallery.json" | head -n 40
~~~

## Interrupted import

Look for `.part` files:

~~~bash
find originals -type f -name '*.part'
~~~

These are incomplete transfers and are not considered successful
imports.

Review the corresponding file under `logs/` before deleting or retrying
it.

## Logs

Import logs:

~~~text
logs/YYYY-MM-DD_HH-MM-SS.log
~~~

Full pipeline logs:

~~~text
logs/pipeline_YYYY-MM-DD_HH-MM-SS.log
~~~

Viewer server log:

~~~text
logs/viewer.log
~~~
