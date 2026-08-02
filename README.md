# Glitch VPN app

## About

Glitch VPN is a cross-platform app providing VPN functionality.

Supported protocols:

- Vless
- Shadowsocks
- Amnezia Wierguard

Supported platforms:

- Android
- Windows

## Base structure

Core functionality separated from app into a plugin - Glitch Vpn Core Plugin
This plugin connected through git submodule.

## Deep Link Guide

### 1. Adding a new deep link

```
lib/services/deep_link_registry.dart        # register scheme/host and path
android/app/src/main/AndroidManifest.xml    # extend intent-filter data entries
lib/screens/<target>.dart                   # consume DeepLinkMatch
lib/screens/profile_screen.dart             # update QR/links when needed
```

### 2. Android auto-verify setup

```
https://<domain>/.well-known/assetlinks.json
```

Example payload:

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "com.yourcompany.glitchvpn",
      "sha256_cert_fingerprints": ["12:34:56:78:90:AB:CD:EF:..."]
    }
  }
]
```

Fingerprint comes from the release signing key (keystore or Play App Signing). Once the file is served, Android auto-verify opens matching URLs directly in the app.

### 3. Windows support (glitchvpn://)

```
MSIX manifest    : <uap:Extension Category="windows.protocol"> ... </uap:Extension>
Optional HTTPS   : <uap:Extension Category="windows.appUriHandler">
Runner           : forward activation args to Flutter (app_links handles the bridge).
```

Steps:

1. Package as MSIX and declare the protocol or domain association.
2. Install the package so Windows registers the handler (or add test keys under HKCU\Software\Classes\glitchvpn\shell\open\command).
3. With the association in place, app_links delivers URIs on Windows just like on Android/iOS.

## Build

### Windows

#### Debug

- Install the Windows 10/11 SDK and enable the `windows` Flutter desktop target (`flutter config --enable-windows-desktop`).
- Fetch dependencies: `flutter pub get`.
- Run with hot reload (`flutter run -d windows`) or build a debug bundle (`flutter build windows --debug`).
- Debug builds output to `build/windows/x64/runner/Debug` and rely on the Flutter tool for signing/manifest handling.

#### Release (MSIX sideload)

0. buy cert from CA (need proof your company)

- [globalsign](https://www.globalsign.com/en/code-signing-certificate#sub-products)
- [sectigo](https://www.sectigo.com/ssl-certificates-tls/code-signing)

1. `flutter pub get`
2. `dart run msix:build`
3. Patch the manifest so the packaged app auto-elevates: run `./tools/patch_msix_manifest.ps1` from a PowerShell prompt in the project root (set `Set-ExecutionPolicy RemoteSigned` if scripts are blocked; use `-ManifestPath` to point at a custom `AppxManifest.xml`).
4. Update signing details in `msix_config` (or run `signtool` manually). If you have a CA-issued `.pfx`, point `msix_config.certificate_path`/`certificate_password` at it. Windows will already trust the package. For self-signed certs, see the section below.
5. `dart run msix:pack` -> the `.msix` lands in `build/windows/x64/runner/Release`.

#### Release (MSIX sideload with self-signed cert)

1. Create a development certificate (one-time):
   ```powershell
   $cert = New-SelfSignedCertificate -Type CodeSigning -Subject "CN=Glitch VPN Dev, O=Glitch VPN" -CertStoreLocation Cert:\CurrentUser\My
   $pwd  = ConvertTo-SecureString -String '1234' -Force -AsPlainText
   Export-PfxCertificate -Cert $cert -FilePath glitchvpn-dev.pfx -Password $pwd
   ```
2. Import the `.pfx` on each Windows test machine so the MSIX is trusted.
   ```powershell
   Import-PfxCertificate -FilePath .\glitchvpn-dev.pfx -Password $pwd -CertStoreLocation Cert:\CurrentUser\TrustedPeople
   ```
   (repeat with `Cert:\LocalMachine\TrustedPeople` if you need it available for all users).
3. In `pubspec.yaml`, set `msix_config.certificate_path: glitchvpn-dev.pfx` and `msix_config.certificate_password: 1234`. During `dart run msix:pack` the tool will sign automatically, or you can run:
   ```powershell
   signtool sign /fd SHA256 /f glitchvpn-dev.pfx /p 1234 build\windows\x64\runner\Release\glitch_vpn.msix
   ```
4. Follow the regular sideload flow: `flutter pub get` -> `dart run msix:build` -> `./tools/patch_msix_manifest.ps1` -> `dart run msix:pack`.
5. Distribute the `.msix` together with the `.cer`/instructions for importing it if testers do not already trust the cert.

#### Release (MSI with WiX Toolset)

1. Install [WiX Toolset v3.11+](https://wixtoolset.org/) and ensure the `bin` directory is on PATH (or pass `-WixToolsetPath`).

- `choco install wixtoolset`

2. `flutter pub get`
3. Build the installer via helper script (defaults to a Release build):
   ```powershell
   ./tools/build_msi.ps1
   ```
   Override the WiX location if needed: `./tools/build_msi.ps1 -WixToolsetPath "C:\Program Files (x86)\WiX Toolset v3.14\bin"`.
4. The script runs `flutter build windows`, harvests files with WiX `heat`, and writes the MSI to `build/installers/windows/msi/glitch_vpn.msi`.
5. Sign the resulting MSI with your production certificate before distributing it (e.g. `signtool sign ...`).

#### Release (Microsoft Store)

1. Configure `msix_config.identity_name`/`publisher` to match the Partner Center registration.
2. Build and patch as above (`dart run msix:build`, `./tools/patch_msix_manifest.ps1`).
3. Sign with the production certificate issued for your company. Store submissions require a trusted certificate.
4. Optionally convert the package to `.msixupload` using the MSIX Packaging Tool or `makeappx`.
5. Upload the package through Partner Center, complete flighting, and let the Store re-sign before publication.

### Android

#### Debug

- Install the Android SDK/NDK and create an emulator or connect a device with USB debugging enabled.
- `flutter pub get`
- `flutter run` (or `flutter build apk --debug` followed by `adb install`).

#### Release (APK sideload)

1. Generate a release keystore (one-time): `keytool -genkeypair -alias glitchvpn -keyalg RSA -keysize 2048 -validity 3650 -keystore glitchvpn.keystore`.
2. Reference the keystore in `android/key.properties` and `android/app/build.gradle`.
3. `flutter build apk --release`
4. Deliver the signed APK directly to users or MDM.

#### Release (Google Play)

1. Ensure versioning (`version`/`versionCode`) is bumped in `pubspec.yaml`.
2. `flutter build appbundle --release` -> creates `build/app/outputs/bundle/release/app-release.aab`.
3. Upload the AAB to the Play Console, run internal testing tracks, then push to production.

## Note

### Android

- Impeller disabled, because it crashed when render WebP, not always, but regularry. Let's left it on Skia, cause app doesn't have heavy graphics to render.

```log
I/GlitchVpnService( 9523): onStartCommand action=com.glitch_vpn.core.ACTION_UPDATE
E/flutter ( 9523): [ERROR:flutter/impeller/renderer/backend/vulkan/command_queue_vk.cc(67)] Break on 'ImpellerValidationBreak' to inspect point of failure: Failed to submit queue: ErrorDeviceLost
E/flutter ( 9523): [ERROR:flutter/lib/ui/painting/image_decoder_impeller.cc(400)] GPU Error submitting image decoding command buffer.
F/libc    ( 9523): FORTIFY: pthread_mutex_lock called on a destroyed mutex (0xb400007ba7fac70c)
E/GoLog   ( 9523): FORTIFY: pthread_mutex_lock called on a destroyed mutex (0xb400007ba7fac70c)
E/flutter ( 9523): [ERROR:flutter/impeller/renderer/backend/vulkan/swapchain/khr/khr_swapchain_impl_vk.cc(58)] Break on 'ImpellerValidationBreak' to inspect point of failure: Fence wait failed: ErrorDeviceLost
E/flutter ( 9523): [ERROR:flutter/impeller/renderer/backend/vulkan/swapchain/khr/khr_swapchain_impl_vk.cc(358)] Break on 'ImpellerValidationBreak' to inspect point of failure: Could not wait for fence.
E/flutter ( 9523): [ERROR:flutter/shell/gpu/gpu_surface_vulkan_impeller.cc(95)] No surface available.
F/libc    ( 9523): Fatal signal 6 (SIGABRT), code -1 (SI_QUEUE) in tid 9793 (mali-event-hand), pid 9523 (app.glitch.vpn)

════════ Exception caught by image resource service ════════════════════════════
The following _Exception was thrown resolving an image frame:
Exception: Failed to submit image decoding command buffer.

When the exception was thrown, this was the stack:

Image provider: AssetImage(bundle: null, name: "assets/images/dog_animated.webp")
Image key: AssetBundleImageKey(bundle: PlatformAssetBundle#ae505(), name: "assets/images/dog_animated.webp", scale: 1.0)
════════════════════════════════════════════════════════════════════════════════
*** *** *** *** *** *** *** *** *** *** *** *** *** *** *** ***
Build fingerprint: 'google/tokay/tokay:16/BP3A.250905.014/13873947:user/release-keys'
Kernel Release: '6.1.134-android14-11-g66e758f7d0c0-ab13748739'
Revision: 'MP1.0'
ABI: 'arm64'
Timestamp: 2025-10-04 22:28:15.745280413+0300
Process uptime: 13s
Executable: /system/bin/app_process64
Cmdline: app.glitch.vpn
pid: 9523, tid: 9793, name: mali-event-hand  >>> app.glitch.vpn <<<
uid: 10485
tagged_addr_ctrl: 0000000000000001 (PR_TAGGED_ADDR_ENABLE)
pac_enabled_keys: 000000000000000f (PR_PAC_APIAKEY, PR_PAC_APIBKEY, PR_PAC_APDAKEY, PR_PAC_APDBKEY)
esr: 0000000092000006 (Data Abort Exception 0x24)
signal 6 (SIGABRT), code -1 (SI_QUEUE), fault addr --------
Abort message: 'FORTIFY: pthread_mutex_lock called on a destroyed mutex (0xb400007ba7fac70c)'
    x0  0000000000000000  x1  0000000000002641  x2  0000000000000006  x3  0000007900848180
    x4  6b6b60621f6a626e  x5  6b6b60621f6a626e  x6  6b6b60621f6a626e  x7  7f7f7f7f7f7f7f7f
    x8  00000000000000f0  x9  c593a276231f8af8  x10 0000000000000001  x11 0000007c64f6c730
    x12 0000000068e1754f  x13 000000007fffffff  x14 00000000097112a2  x15 00000d47ffd57e48
    x16 0000007c64fd70f0  x17 0000007c64fbcd40  x18 000000787d710000  x19 0000000000002533
    x20 0000000000002641  x21 00000000ffffffff  x22 0000000000000000  x23 b400007a97eb2000
    x24 0000007900848500  x25 0000007900848500  x26 0000007900848868  x27 0000000000104000
    x28 0000007900750000  x29 0000007900848200
    lr  0000007c64f5633c  sp  0000007900848180  pc  0000007c64f56360  pst 0000000000001000
    esr 0000000092000006
11 total frames
backtrace:
      #00 pc 0000000000076360  /apex/com.android.runtime/lib64/bionic/libc.so (abort+160) (BuildId: a71d2811a365a7a14a13e3d69b911db6)
      #01 pc 000000000007a340  /apex/com.android.runtime/lib64/bionic/libc.so (__fortify_fatal(char const*, ...)+128) (BuildId: a71d2811a365a7a14a13e3d69b911db6)
      #02 pc 0000000000088dc0  /apex/com.android.runtime/lib64/bionic/libc.so (HandleUsingDestroyedMutex(pthread_mutex_t*, char const*) (.__uniq.8908157144215114713334022205380908012)+64) (BuildId: a71d2811a365a7a14a13e3d69b911db6)
      #03 pc 0000000000088c1c  /apex/com.android.runtime/lib64/bionic/libc.so (pthread_mutex_lock+140) (BuildId: a71d2811a365a7a14a13e3d69b911db6)
      #04 pc 0000000001b9b898  /vendor/lib64/egl/libGLES_mali.so (hal::halp::fence_internal::signal_internal()+24) (BuildId: c7d5867ac22d439ea609958e016c68419584892f)
      #05 pc 0000000001ba22c0  /vendor/lib64/egl/libGLES_mali.so (hal::halp::signal_fence_cb(void*, bool)+32) (BuildId: c7d5867ac22d439ea609958e016c68419584892f)
      #06 pc 0000000001cb85e4  /vendor/lib64/egl/libGLES_mali.so (basep_cpu_queue_process+356) (BuildId: c7d5867ac22d439ea609958e016c68419584892f)
      #07 pc 0000000001cb6914  /vendor/lib64/egl/libGLES_mali.so (basep_process_command_queues+148) (BuildId: c7d5867ac22d439ea609958e016c68419584892f)
      #08 pc 0000000001cb4a2c  /vendor/lib64/egl/libGLES_mali.so (basep_event_thread+236) (BuildId: c7d5867ac22d439ea609958e016c68419584892f)
      #09 pc 00000000000873e4  /apex/com.android.runtime/lib64/bionic/libc.so (__pthread_start(void*) (.__uniq.67847048707805468364044055584648682506)+180) (BuildId: a71d2811a365a7a14a13e3d69b911db6)
      #10 pc 0000000000079c64  /apex/com.android.runtime/lib64/bionic/libc.so (__start_thread+68) (BuildId: a71d2811a365a7a14a13e3d69b911db6)
Lost connection to device.
```
