# Build a KernelSU RRO module locally. No OEM APK or signing key is downloaded.
[CmdletBinding()]
param(
    [string] $AndroidSdkRoot = '',
    [string] $FrameworkResPath = '',
    [string] $DeviceSerial = ''
)

$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
$buildDir = Join-Path $projectRoot 'build'
$distDir = Join-Path $projectRoot 'dist'
New-Item -ItemType Directory -Force -Path $buildDir, $distDir | Out-Null

if ([string]::IsNullOrWhiteSpace($AndroidSdkRoot)) {
    if ($env:ANDROID_SDK_ROOT) { $AndroidSdkRoot = $env:ANDROID_SDK_ROOT }
    elseif ($env:ANDROID_HOME) { $AndroidSdkRoot = $env:ANDROID_HOME }
    else {
        $adbCommand = Get-Command adb.exe -ErrorAction SilentlyContinue
        if ($adbCommand) {
            $AndroidSdkRoot = Split-Path (Split-Path $adbCommand.Source -Parent) -Parent
        }
    }
}
if ([string]::IsNullOrWhiteSpace($AndroidSdkRoot)) {
    throw 'Android SDK not found. Set ANDROID_SDK_ROOT or pass -AndroidSdkRoot.'
}
$AndroidSdkRoot = (Resolve-Path -LiteralPath $AndroidSdkRoot).Path
$buildToolsRoot = Join-Path $AndroidSdkRoot 'build-tools'
$buildToolDirs = Get-ChildItem -LiteralPath $buildToolsRoot -Directory |
    Where-Object { $_.Name -match '^\d+(\.\d+){1,2}$' } |
    Sort-Object { [version]$_.Name } -Descending
if (-not $buildToolDirs) { throw "No Android Build Tools found under $buildToolsRoot" }
$buildTools = $buildToolDirs[0].FullName
$aapt2 = Join-Path $buildTools 'aapt2.exe'
$zipalign = Join-Path $buildTools 'zipalign.exe'
$apksigner = Join-Path $buildTools 'apksigner.bat'
foreach ($tool in @($aapt2, $zipalign, $apksigner)) {
    if (-not (Test-Path -LiteralPath $tool)) { throw "Missing required Android SDK tool: $tool" }
}

$framework = $FrameworkResPath
if ([string]::IsNullOrWhiteSpace($framework)) {
    $framework = Join-Path $buildDir 'framework-res.apk'
    if (-not (Test-Path -LiteralPath $framework)) {
        $adbPath = Join-Path $AndroidSdkRoot 'platform-tools\adb.exe'
        if (-not (Test-Path -LiteralPath $adbPath)) {
            $adbCommand = Get-Command adb.exe -ErrorAction SilentlyContinue
            if ($adbCommand) { $adbPath = $adbCommand.Source }
            else { throw 'ADB not found. Install platform-tools or pass -FrameworkResPath.' }
        }
        $adbArgs = @()
        if (-not [string]::IsNullOrWhiteSpace($DeviceSerial)) { $adbArgs += @('-s', $DeviceSerial) }
        $adbArgs += @('pull', '/system/framework/framework-res.apk', $framework)
        & $adbPath @adbArgs
        if ($LASTEXITCODE -ne 0) { throw 'Could not pull framework-res.apk. Pass -FrameworkResPath to a local matching APK.' }
    }
}
if (-not (Test-Path -LiteralPath $framework -PathType Leaf)) { throw "framework-res.apk not found: $framework" }
$framework = (Resolve-Path -LiteralPath $framework).Path

$keytoolCommand = Get-Command keytool.exe -ErrorAction SilentlyContinue
if (-not $keytoolCommand) { throw 'Java keytool was not found on PATH.' }
$keyStore = Join-Path $buildDir 'overlay-signing.jks'
$passwordFile = Join-Path $buildDir '.signing-password'
if ((Test-Path -LiteralPath $keyStore) -xor (Test-Path -LiteralPath $passwordFile)) {
    throw 'Signing keystore and local password file must either both exist or both be absent.'
}
if (-not (Test-Path -LiteralPath $keyStore)) {
    $randomBytes = New-Object byte[] 32
    $random = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $random.GetBytes($randomBytes) } finally { $random.Dispose() }
    $password = [BitConverter]::ToString($randomBytes).Replace('-', '')
    Set-Content -LiteralPath $passwordFile -Value $password -Encoding ascii -NoNewline
    & $keytoolCommand.Source -genkeypair -noprompt -alias gsi-cutout-overlay -keystore $keyStore -storepass $password -keypass $password -dname 'CN=OnePlus 15T GSI Cutout Overlay' -keyalg RSA -keysize 2048 -validity 10000
    if ($LASTEXITCODE -ne 0) { throw 'Could not generate the local signing key.' }
} else {
    $password = (Get-Content -LiteralPath $passwordFile -Raw).Trim()
    if ([string]::IsNullOrWhiteSpace($password)) { throw 'Local signing password file is empty.' }
}

$compiled = Join-Path $buildDir 'compiled-resources.zip'
$unsigned = Join-Path $buildDir 'GsiCutoutOverlay-unsigned.apk'
$aligned = Join-Path $buildDir 'GsiCutoutOverlay-aligned.apk'
$signed = Join-Path $buildDir 'GsiCutoutOverlay.apk'
& $aapt2 compile --dir (Join-Path $projectRoot 'res') -o $compiled
if ($LASTEXITCODE -ne 0) { throw 'aapt2 compile failed.' }
& $aapt2 link -o $unsigned --manifest (Join-Path $projectRoot 'AndroidManifest.xml') -I $framework --no-resource-deduping --no-resource-removal $compiled
if ($LASTEXITCODE -ne 0) { throw 'aapt2 link failed.' }
& $zipalign -f -v 4 $unsigned $aligned
if ($LASTEXITCODE -ne 0) { throw 'zipalign failed.' }
& $apksigner sign --ks $keyStore --ks-key-alias gsi-cutout-overlay --ks-pass "pass:$password" --key-pass "pass:$password" --v4-signing-enabled false --out $signed $aligned
if ($LASTEXITCODE -ne 0) { throw 'apksigner sign failed.' }
& $zipalign -c -v 4 $signed
if ($LASTEXITCODE -ne 0) { throw 'APK alignment verification failed.' }
& $apksigner verify --verbose $signed
if ($LASTEXITCODE -ne 0) { throw 'APK signature verification failed.' }

$versionLine = Get-Content -LiteralPath (Join-Path $projectRoot 'module.prop') | Where-Object { $_ -like 'version=*' } | Select-Object -First 1
if (-not $versionLine) { throw 'version is missing from module.prop.' }
$version = $versionLine.Substring('version='.Length)
$stage = Join-Path $buildDir ('module-stage-' + [guid]::NewGuid().ToString('N'))
$overlayDir = Join-Path $stage 'system\product\overlay\GsiCutoutOverlay'
New-Item -ItemType Directory -Force -Path $overlayDir | Out-Null
Copy-Item -LiteralPath (Join-Path $projectRoot 'module.prop') -Destination $stage
Copy-Item -LiteralPath $signed -Destination (Join-Path $overlayDir 'GsiCutoutOverlay.apk')
$zipPath = Join-Path $distDir "GsiCutoutOverlay-KSU-v$version.zip"
Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zipPath -Force

Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
try {
    $entries = @($archive.Entries | Where-Object { -not $_.FullName.EndsWith('/') } | ForEach-Object { $_.FullName })
    $required = @('module.prop', 'system/product/overlay/GsiCutoutOverlay/GsiCutoutOverlay.apk')
    foreach ($entry in $required) {
        if ($entries -notcontains $entry) { throw "Required module entry missing from ZIP: $entry" }
    }
    if ($entries.Count -ne 2) { throw "Unexpected extra files in module ZIP: $($entries -join ', ')" }
} finally {
    $archive.Dispose()
}
$hash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Host "Built: $zipPath"
Write-Host "SHA-256: $hash"
