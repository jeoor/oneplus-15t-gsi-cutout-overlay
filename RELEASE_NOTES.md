## v1.0.4

- Set portrait status-bar height to 45dp (135px at 480 dpi) to match the cutout. Set landscape height to 28dp, matching the GSI default 84px height and AOSP cutout guidance.
- Kept the 160px corner radius and 135px cutout path unchanged.
- Bumped the module version so KernelSU can update it over v1.0.3.

## v1.0.3

- Converted portrait and landscape status-bar heights from 38.56dp at ColorOS 560 dpi to 45dp at GSI 480 dpi, preserving a 135px physical height.
- Kept the pixel-based 160px corner radius and 135px cutout path unchanged.
- Updated the build and install version to 1.0.3.

## v1.0.2

- OnePlus 15T author attribution set to `kayro`.
- Kept the eight overlay resources equal to the original system's effective values.
- Added an explicit Android resource map and a local one-command Windows build script.
- The release ZIP contains only the module metadata and signed overlay APK.
