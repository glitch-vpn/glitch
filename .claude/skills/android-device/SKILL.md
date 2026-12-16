---
name: android-device
description: Installing, running and checking Glitch on an Android phone or emulator over adb — the package ids, why flutter test -d and a clear lose the configs, screenshots, the VPN consent dialog, reading what the tunnel does, the emulator's ABI, and a section per vendor ROM for what it refuses (MIUI first). Load it before installing on, driving or measuring a phone or an emulator.
---

# A phone or an emulator on adb

## adb

- `adb devices -l` lists the devices; with more than one, every command names `-s <serial>`.
- One agent drives a device at a time. Another agent's install or `am start` takes the foreground
  mid-walk and its keys land in the wrong app (2026-11-19); a brief that installs, starts or presses
  keys on a device is launched only while no other run holds that device.
  `AGENTS.local.md` names this machine's phone.
- From Git Bash, adb paths need `MSYS_NO_PATHCONV=1` (`windows-host`).
- The package is `io.github.glitchvpn.glitch`; a debug build is `io.github.glitchvpn.glitch.debug` (`applicationIdSuffix` in
  `android/app/build.gradle.kts`), so both can be on one device. Check which one a command reaches
  before concluding anything from `dumpsys`, `pm path` or `am start`.
- Install with `flutter build apk --debug` and `adb install -r build/app/outputs/flutter-apk/app-github-debug.apk`.
  After `flutter clean`, `flutter run` stops at once with «package identifier or launch activity not
  found»: the launcher is an `<activity-alias>` (the icon disguise), which the tool reads only from a
  built APK, not from the manifest. Build once with `flutter build apk --debug`, then `flutter run`.
- A build started through a link to the checkout stops and names the folder to build from
  (`docs/map/platform.md`, *Android*). An APK already built through a link can still hold no assets:
  the app then crashes on a missing shader and draws blank icons. Count them before installing —
  `unzip -l <apk> | grep -c flutter_assets` is about 280 — and run `flutter clean` and build from the
  real path when it is a handful (`windows-host`, *One path to the checkout*).
- `flutter test -d` uninstalls the package first, and so does a failed reinstall: the configs go, and
  with them the database key the AndroidKeyStore held, which nothing restores — backup is off on
  purpose (`docs/map/platform.md`, *Android*). Never `pm clear` a device whose configs matter.
- A build with a schema change not yet committed goes under a scratch application id, never over a
  device's kept data (`docs/map/data.md`, *The encrypted database*).
- The app's own screens are driven through Marionette, not coordinates (`marionette`); adb and a
  screenshot are for what it cannot see: the consent dialog, the installer, the shade, another app.
- A screenshot: `adb exec-out screencap -p > shot.png`, into your scratch folder. A screenshot of a
  screen holding a config link or a key is never kept.
- Animations off, as Flutter reads it (`MediaQuery.disableAnimations`): `settings put global
  transition_animation_scale 0`, and back to 1.0 after. Flutter's Android side reads that setting, not
  `animator_duration_scale`, which leaves a Flutter animation running (the stick, 2026-11-23).
- A link typed with `adb shell input text` does not arrive as sent: on the stick a `#` came through as a
  space and an escaped `\&` kept its backslash (2026-12-02). Hand a link to the app with `am start -a
  android.intent.action.VIEW -d '<link>'` where the flow allows, and read a typed one back off a
  screenshot before trusting what was stored.
- A remote key held down, with Android's own repeats: `input keyevent --longpress` holds too briefly
  to reach them. Android's `hid` tool registers a virtual remote from a JSON command file pushed to
  `/data/local/tmp` and run with `adb shell hid <file>`, one command per line:
  `{"id":1,"command":"register","name":"QA remote","vid":4660,"pid":22137,"descriptor":[5,12,9,1,161,1,21,0,38,255,3,25,0,42,255,3,117,16,149,1,129,0,192]}`,
  `{"id":1,"command":"delay","duration":2000}`, then `{"id":1,"command":"report","report":[65,0]}`
  (consumer usage 0x41, the D-pad's centre), a `delay` as long as the hold, and
  `{"id":1,"command":"report","report":[0,0]}`. A keyboard's Select usage arrives as an unknown key,
  and `sendevent` is refused by SELinux. The device goes when the tool exits. From Git Bash with
  `MSYS_NO_PATHCONV=1`, `adb push` needs the local file as a Windows path (`cygpath -w`); otherwise
  nothing is pushed and `hid` exits 1 without saying why.
- A made-up subscription for a walk, where the device has none to act on: serve it from this machine
  with a local HTTP server, `adb -s <serial> reverse tcp:<port> tcp:<port>`, and `am start -a
  android.intent.action.VIEW -d "glitch://add/http://127.0.0.1:<port>/sub" <package>`, which opens
  Add configuration with the link filled. Its servers take documentation-range addresses and made-up ids.
  Once the reverse is gone its refresh fails on the device and reaches nothing outside it.
- A `glitch://` link fired with `am start -d` and no package opens a chooser among the Glitch builds
  installed side by side: name the package as the last argument, as above. A device link's code goes
  without its dash (`8ZD-RH3` is `…/8ZDRH3`).

## The tunnel

- The first connect raises the system's VPN consent dialog; until it is accepted nothing connects.
  `adb shell input tap <x> <y>` presses it, read off a screenshot.
- `adb shell dumpsys connectivity` lists the VPN network and the apps outside it; this is how split
  tunnelling is checked, since the app's own package is excluded from the tunnel by the plugin.
- Whether the tunnel is up: `adb shell dumpsys connectivity` shows «VPN CONNECTED» and the VPN network's
  `Uids:`; on MIUI the shell user reads neither `/sys/class/net/tun0/operstate` (permission denied) nor
  the tun in `ip link`.
  Android 10 (the TV stick) prints the VPN as `Transports: WIFI|VPN` beside Wi-Fi, so count `type: VPN`
  rather than grep for `Transports: VPN`.
- Which network the plugin's service follows: in `dumpsys connectivity` the app's request (`RequestorPkg:` the app
  id, `LISTEN_FOR_BEST` from Android 12) sits under the Wi-Fi or cellular `NetworkAgentInfo`, never the VPN's, and
  the VPN's `underlying{[N]}` names that network. Check both after any change to how the service follows networks:
  the default-network callback once handed the app its own VPN, and only this showed it (B-0678, a Pixel 9).
- Whether traffic comes back after a network switch, second by second: a loop in `adb shell` that starts, once a
  second, `GET /` to `1.1.1.1:80` through `nc` under `timeout 4` and logs ok or fail (the shell user is inside the
  tunnel), with Wi-Fi turned off and on by `svc wifi disable` and `enable`. From Git Bash set `MSYS_NO_PATHCONV=1`,
  or `/sdcard` and `/data/local/tmp` are rewritten into Windows paths.
- Whether an app's traffic is in the tunnel: MIUI refuses `run-as <package> cat /proc/<pid>/net/tcp6`.
  `dumpsys connectivity` lists the apps the VPN network carries under `Uids:`, and
  `dumpsys netstats detail` shows a UID's bytes under an ident of `type=17` (the VPN) when they went
  through it.
- On this MIUI build the status bar shows a «VPN» badge while the tunnel is connected, and the key icon
  while it is disconnected.
- Which plugin methods a connect calls: turn on `ext.flutter.profilePlatformChannels` on the running
  debug app (Marionette's VM service) and read each method call's bytes in logcat.
- The core's per-second `Generic: Stats` line (`rx`, `tx`, `linkUp`) is not in logcat: it shows in Info › Logs
  only at log level Debug, read on screen or through Marionette; set the level back to Off after.
- `adb logcat --pid=$(adb shell pidof io.github.glitchvpn.glitch.debug)` follows the app alone. `debugPrint`
  lands there in a release build too, which is why no raw store error is ever printed
  (`docs/map/data.md`, *The encrypted database*).

## The emulator

The core ships for `arm64-v8a` and `x86_64`, so an emulator runs an `x86_64` image. Start one with
`<Android SDK>/emulator/emulator -avd <name>`; `-list-avds` names them, and `AGENTS.local.md` lists this
machine's. An AVD whose skin is missing (the `pixel_8` one) starts with `-skin 1080x2400`. The image has no `curl`: an
HTTP GET piped through `nc` stands in.

Its cellular (`eth0`, 10.0.2.15) and Wi-Fi (`wlan0`, 10.0.2.16) are one NAT with one gateway, and no radio degrades,
so a network change there is not a phone's: a socket left on the cellular network once Wi-Fi is the default is reset
on its first write, where a phone's can go silent (B-0678, walked 2026-12-07). Network-change behaviour is checked on a
phone with a SIM.

## MIUI

`getprop ro.miui.ui.version.name` answers non-empty. MIUI refuses the ordinary flow:

- `adb install -r` completes only after a confirmation MIUI raises some seconds later. Run the install
  in the background, poll `adb shell dumpsys window | grep mCurrentFocus` for `AdbInstallActivity`, and
  tap its install button with `adb shell input tap <x> <y>`: read the coordinates off a screenshot once,
  and keep them in `AGENTS.local.md`. `input tap` needs "USB debugging (Security settings)", which the
  person switches on by hand. The prompt counts down about ten seconds and then cancels itself
  (`INSTALL_FAILED_USER_RESTRICTED`), and the focus poll does not always see it: what holds is tapping
  the button every second and a half for about twenty seconds while the install runs.
- `pm clear` is blocked.
- Share has no Copy target. To read what the app shared, share to «Заметки», read the note with
  `adb shell uiautomator dump` and delete the note afterwards. Copy JSON reads back by focusing a text
  field and tapping Gboard's clipboard chip.
- `git worktree remove` on a tree that built an APK can fail with «Filename too long»: delete it with
  `cmd /c "rd /s /q \\?\<path>"`, then `git worktree prune`.
- MIUI keeps its own Autostart list (app op `10008`), and an app off it is not started for
  `BOOT_COMPLETED`. `adb shell appops get <package> 10008` reads the switch and
  `appops set <package> 10008 allow` sets it.
- MIUI freezes a process without a battery exemption: when the app stops answering while the tunnel
  still carries traffic, check `dumpsys deviceidle whitelist` before reading any code.
- `/sdcard` is fuse, which the package manager may not read: push to `/data/local/tmp`.
- Memory is measured with `dumpsys meminfo <package>` (or `/proc/<pid>/status`). After a ping run the resident size still
  counts the pages Go has freed (`MADV_FREE`) until the system wants them, so a leak is growth that does not end over
  repeated runs, not one high reading.
- `dumpsys gfxinfo` counts no frames of the Flutter app. Measure frame cost on a profile build from the
  app's own frame timeline (DevTools, or the profile build's timeline events), and the process's CPU with `top -n 1`. A profile build gets no `.debug` suffix:
  to install it over a debug build's data, build it under that id and `install -r` it.
- A walk of thousands of servers on the 1 GB TV stick needs a profile build: a debug build's heap grows until the
  low-memory killer ends the app (`marionette`, *Starting the app*).
- When the screen sleeps the app stops drawing: `adb shell svc power stayon true`, and
  `input keyevent KEYCODE_WAKEUP` before a run of taps. Read the orientation off a screenshot before
  computing coordinates.
