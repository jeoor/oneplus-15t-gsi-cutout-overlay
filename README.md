# OnePlus 15T Android 17 GSI Cutout Overlay

KernelSU RRO for restoring the OnePlus 15T display corner, status-bar spacing, and front camera cutout resources on Android 17 GSI (API 37).

## Verified values

Corner and cutout geometry use original ColorOS values. Status-bar height is adapted for this GSI: portrait 45dp (~135px) matches the cutout inset, while landscape 28dp (84px) matches the default height because the camera cutout rotates to the side. The portrait window already has a 135px cutout inset, so changing its resource does not visibly change the outer frame. After installing this release, verify the APK as provider with the lookup commands below.

| Resource | Value |
| --- | --- |
| `rounded_corner_radius` | `160px` |
| `rounded_corner_radius_top` | `0dip` |
| `rounded_corner_radius_bottom` | `0dip` |
| `rounded_corner_content_padding` | `0dip` |
| `status_bar_height_portrait` | `45.0dip` |
| `status_bar_height_landscape` | `28.0dip` |
| `config_mainBuiltInDisplayCutout` | `M -40,0 L -40,135 L 40,135 L 40,0 Z` |
| `config_mainBuiltInDisplayCutoutRectApproximation` | same cutout path |

The portrait value is normalized for the GSI 480 dpi scale; the landscape value stays at the 28dp default. Pixel-based corner radius and cutout coordinates remain unchanged. These values are device-specific; check another model before use.

## Install

1. Download `GsiCutoutOverlay-KSU-v1.0.4.zip` from the Releases page.
2. In KernelSU Manager, open **Modules**, choose **Install from storage**, and select the ZIP.
3. Reboot the GSI.
4. Verify the overlay and resolved value:

   ```sh
   adb shell su -c 'cmd overlay list android'
   adb shell su -c 'cmd overlay lookup --verbose android android:dimen/rounded_corner_radius'
   ```

The lookup should identify `/system/product/overlay/GsiCutoutOverlay/GsiCutoutOverlay.apk` as the resource provider.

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

The script compiles the RRO, links against the local framework resource package, runs `zipalign`, signs the APK with a locally generated key, verifies the APK, and writes the installable ZIP under `dist\`. The framework APK, signing key, password, and generated files stay under the ignored `build\` and `dist\` directories and are not part of the source repository.

A locally generated signing key is sufficient for this preinstalled product-partition RRO on the tested GSI. Keep `build\overlay-signing.jks` and `build\.signing-password` private if you want reproducible signing. The release ZIP already contains a signed APK; you do not need a signing key to install it.

## License

MIT. The original OEM framework APK is not included or redistributed.
