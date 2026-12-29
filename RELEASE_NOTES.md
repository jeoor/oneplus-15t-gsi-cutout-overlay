## v1.0.7

- Replaced provisional 24px padding with a 74px physical inset derived from ColorOS's 21dp left status-bar padding at 560dpi.
- Set portrait and landscape status-bar heights to 135px, matching ColorOS's 38.56dp values at 560dpi.
- Restored 0px top/bottom radius resources; ColorOS runtime uses the 160px common radius for all four corners. The cutout path is unchanged.

## v1.0.6

- Changed rounded-corner content padding from 0px to 24px so the status-bar clock and icons keep a minimum inset from the 160px screen corners.
- Kept the cutout path, corner radii, and status-bar height resources unchanged.

## v1.0.5

- Changed portrait and landscape status-bar heights to 156px and 84px to avoid logical-density scaling.
- Set top and bottom corner radii explicitly to 160px and content padding to 0px.
- Kept the native cutout path centered at x=0; GSI runtime bounds still need confirmation after installation.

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
