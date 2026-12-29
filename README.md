# OnePlus 15T Android 17 GSI Cutout Overlay

KernelSU RRO for restoring the OnePlus 15T display corner, status-bar spacing, and front camera cutout resources on Android 17 GSI (API 37).

## Verified values

Values were read from the OnePlus 15T ColorOS 17 resources. At 560dpi, both status-bar heights resolve to 38.56dp (about 135px). The active ColorOS SystemUI overlay sets start/end status-bar padding to 21dp/24dp (about 74px/84px); this GSI overlay uses a symmetric 74px physical inset to match the left clock edge. The common corner radius is 160px; ColorOS top/bottom radius resources are 0dp and the runtime uses the common radius for all corners. The cutout path is symmetric around display center with x coordinates from -40px to 40px. Check its runtime bounds on the target GSI before claiming horizontal alignment. After installing this release, verify the APK as provider with the lookup commands below.

| Resource | Value |
| --- | --- |
| `rounded_corner_radius` | `160px` |
| `rounded_corner_radius_top` | `0px` |
| `rounded_corner_radius_bottom` | `0px` |
| `rounded_corner_content_padding` | `74px` |
| `status_bar_height_portrait` | `135px` |
| `status_bar_height_landscape` | `135px` |
| `config_mainBuiltInDisplayCutout` | `M -40,0 L -40,135 L 40,135 L 40,0 Z` |
| `config_mainBuiltInDisplayCutoutRectApproximation` | same cutout path |

All listed dimension values are physical pixels. The cutout path is in native display coordinates, centered at x=0. At 1216px display width its expected bounding box is x=568..648. The 156px portrait height is a starting alignment value and must be checked on the target GSI. Values are device-specific.

## Install

1. Build with `build.ps1` and select `dist\GsiCutoutOverlay-KSU-v1.0.7.zip` (or download the matching ZIP from Releases when published).
2. In KernelSU Manager, open **Modules**, choose **Install from storage**, and select the ZIP.
3. Reboot the GSI.
4. Verify the overlay and resolved value:

   ```sh
   adb shell su -c 'cmd overlay list android'
   adb shell su -c 'cmd overlay lookup --verbose android android:dimen/rounded_corner_radius'
   ```

The lookup should identify `/system/product/overlay/GsiCutoutOverlay/GsiCutoutOverlay.apk` as the resource provider. ColorOS reports a 135px portrait StatusBar frame and top cutout inset. Both status-bar height resources are set to 135px; the actual landscape window frame can depend on the GSI layout.

## Build on Windows

Requirements: PowerShell, Java `keytool`, Android SDK Build Tools (36.0.0 or newer), and ADB. Connect the target GSI with USB debugging enabled, then run:

```powershell
.\build.ps1
```

The script finds the SDK from `ANDROID_SDK_ROOT`, `ANDROID_HOME`, or the `adb` path. If `build\framework-res.apk` is absent, it pulls `/system/framework/framework-res.apk` from the connected device into the ignored local build directory. To use a local framework APK instead:

```powershell
.\build.ps1 -AndroidSdkRoot 'C:\Android\Sdk' -FrameworkResPath 'D:\Images\framework-res.apk'
```

For multiple connected devices, pass `-DeviceSerial SERIAL`.

The script compiles the RRO, links against the local framework resource package, runs `zipalign`, signs the APK with a locally generated key, verifies the APK, and writes the installable ZIP under `dist\`. The ColorOS APKs used to derive the values stay in the ignored local `build\` directory and are not copied into the module ZIP. The framework APK, signing key, password, and generated files stay under the ignored `build\` and `dist\` directories and are not part of the source repository.

A locally generated signing key is sufficient for this preinstalled product-partition RRO on the tested GSI. Keep `build\overlay-signing.jks` and `build\.signing-password` private if you want reproducible signing. The release ZIP already contains a signed APK; you do not need a signing key to install it.

## License

MIT. The original OEM framework APK is not included or redistributed.

