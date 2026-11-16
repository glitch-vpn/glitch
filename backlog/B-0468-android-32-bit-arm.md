# B-0468: The app runs on 32-bit ARM phones

Domain: vpn, release
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the release workflow (B-0014); the person
Lands in: libglitchcore, then glitch_vpn_core_plugin (new ref), then this app
Related: B-0014, B-0469

## What happens

The core is built for `arm64-v8a` and `x86_64` only, so release builds leave every other ABI out
(1f09a65c). A phone that runs a 32-bit Android cannot install the app. That covers Android Go, many
cheap phones and TV boxes, often with a 64-bit CPU. v2rayNG and Hiddify ship for it.

## What should happen

- The core's Android build adds `armeabi-v7a` (`GOARCH=arm GOARM=7`,
  `armv7a-linux-androideabi21-clang`), passes its gate, and ships the library in the release zip.
- The plugin bumps to that release.
- The app builds `android-arm` as well and drops the packaging exclusion.
- The GitHub release ships one APK per ABI (`--split-per-abi`), so a phone does not download three
  cores. The AAB serves Play, which splits by ABI itself.
- The app is walked on a 32-bit device or an `armeabi-v7a` emulator image.

## Notes

32-bit Go needs 64-bit atomics 8-byte aligned. xray, mihomo and amneziawg-go all ship armv7 builds of
their own, and the core's code is checked for unaligned `atomic.AddInt64` on struct fields.

2026-11-16: the person's Xiaomi Mi TV Stick (Android TV 10, Amlogic S805Y) runs a 32-bit userspace
only (`armeabi-v7a,armeabi`) on a 64-bit CPU, with 1 GB of RAM and about 100 MB free at idle. It is
the test device: the walk watches the engine's memory as well as the tunnel.

## Walked on the stick, 2026-11-16

qa (Opus), a debug build with the locally built armv7 core (cd87733, unstripped, 71 MB):
- The library loads, and both engines start. Each opens a TUN that Android reports connected, and each
  dials. There was no `dlopen` error, `SIGBUS` or panic.
- The debug app's memory with a tunnel up: about 257–287 MB PSS, peak RSS 286 MB. Our process was never
  killed, and MemAvailable stayed above 200 MB.
- With the phone off adb, the only server was a documentation address, so no real round trip, exit IP or
  load figure has been taken yet. Those wait for the release build with a real server.
- Android TV's VPN consent dialog opens with nothing focused: DPAD_DOWN, DPAD_RIGHT, CENTER accepts.

## Released, 2026-11-16

- Core v0.2.20 (cd87733, reviewed separately, CI green) ships `armeabi-v7a` (71 MB).
- Plugin v0.2.22, app pin 0de27163.
- 663f30b8: the release builds `android-arm`, `-arm64` and `-x64`, with one APK per ABI. The app's own ABI
  split block, which turned Flutter's split off, is gone.
- b1fc5f15: the Gradle heap is cut to 4 GB, so the private repository's 7 GB runner
  holds the build.

Test tag `v0.0.0-ci.6` built three APKs of about 40 MB each, the installer and the sums; the release and
the tag are deleted. The CI-built `armeabi-v7a` APK installs and draws on the stick, seen through scrcpy:
`adb screencap` shows white there.

Left: a real round trip through a server on the stick, with the exit IP and memory under traffic. The
phone, which holds the configs, was off adb.

## Done, 2026-11-16

Walked on the stick (qa, Opus), with the debug build of the pinned v0.2.22 core for `android-arm`:
- A real round trip passed: awg on mihomo, exit NL, read by TV Bro on ipinfo through the tunnel and by
  `nc` from the shell.
- The session lasted about 30 minutes, three of them under steady traffic, with no lmkd kill and no
  crash.
- Memory: PSS 233–320 MB, peak RSS 327 MB. Swap filled to 241 MB under traffic, MemAvailable never below
  123 MB, and the core reported rss 239 MB, goMem 24 MB.
- The Wi-Fi dropped once for two seconds, outside the failures.

Found on the way, not 32-bit and not this card's: B-0480 (first-launch store), B-0481 (IPv6 with no exit
breaks browsing), B-0482 (the IPv6 echo retries), B-0483 (first server not selected).

## Cost

- domain-dev (Sonnet), the core: 96k tokens, 36 calls, 78 min, of which the Docker wait took much.
- domain-reviewer (Opus, low): 38k, 3 calls, under a minute.
- qa (Opus, medium): the local-core walk 183k, 105 calls, 22 min; the first real walk was blocked when
  the stick dropped off adb; the real walk 233k, 169 calls, 45 min.
