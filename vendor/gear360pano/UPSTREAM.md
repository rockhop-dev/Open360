# gear360pano

Vendored from:

https://github.com/ultramango/gear360pano

Upstream revision:

f411bc9

Upstream release:

v1.0

Copyright (c) 2016 ultramango

Licensed under the MIT License. See LICENSE in this directory.

Open360 currently uses:

- gear360pano.sh
- gear360sm-c200.pto
- gear360sm-r210.pto

## Open360 local modifications

Open360 carries a small compatibility patch on top of upstream revision
`f411bc9`:

- resolve the script directory safely when installation paths contain spaces;
- quote input, output, template and temporary paths;
- clean ExifTool backup files with spaces-safe operations;
- initialise optional state used by the Open360 invocation;
- process Open360's single explicit input path without shell word splitting.

The projection templates and stitching sequence remain unchanged. Open360's
wrapper provides the separate workspace, locking, output validation and
atomic finalisation behaviour.
