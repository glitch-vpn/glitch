# B-0159: Every dependency's licence is checked, and none phones home

Domain: release
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0076 (M10)
Depends on: B-0024, B-0140, B-0146
Size: S

## What happens

The audit CLAUDE.md asks for has not been run over the whole tree.

## What should happen

Every entry of `pubspec.lock` and the plugin's native libraries checked for its licence and for traffic
of its own.

## Notes, 2026-11-16 (B-0158)

The app's licences list carries the core, its engines, Wintun, the fonts, the icons and the Flutter
packages, but not the engines' transitive Go modules, whose MIT and BSD notices must travel with copies.
The core's release generates one notices file for them (for instance with `go-licenses`), and the app
registers it as one more entry; checked here with the rest of the audit.

## Card
Goal: Every module and package a release links is named with its licence text in About › Open-source
licences, and none of them starts traffic of its own.
Out of scope: the release's sources and checksums (B-0157); a licence decision for the person (a finding
goes to them as a question, not into code).
Domains: vpn (the core's notices of its Go modules, carried by the plugin), app-ui (the licences list
registers them), release (the audit's record).
Contract: one generated text file of the core's Go module notices, at the core's tag, carried by the
plugin as a package asset; the app reads it as one entry.
Design: none; the licences list as it stands (B-0158).
Copy: none expected.
Runs:
1. Core (`glitch-vpn/libglitchcore`): a make target writes every Go module the release's binaries link
   (the main TUN layer, xray and mihomo, each release target: android arm64, armv7 and x86_64, windows
   amd64, linux amd64) with its licence name and full text, one copy per module, sorted; committed at the
   root; CI fails when it is stale; the release zip carries it.
2. Plugin and pin (the coordinator): the file as a package asset, copied from the core's tag on every bump.
3. App: the file registered as one entry in the core's group; the list's entries match what the shipped
   binary links (tun2socks is linked only in the core's other variant now, B-0246); the audit of every
   `pubspec.lock` entry (licence, and any traffic of its own) recorded on this card.
Flows: none; About › Open-source licences on the phone and Windows, read by the coordinator.
Done when: the core's CI green with the stale check; the plugin and the app pinned to it; the licences
list shows the Go modules' entry; `flutter analyze` clean; the licences tests pass; the audit table on
the card with nothing unexplained.
Base: core main at 27bfcb1 (v0.2.23); app oss at 05247759.

## Decided, 2026-11-17

The audit found `github.com/rasky/go-lzo` (GPL-2.0 only, by its `LICENSE.gpl` and README) linked on every
target through mihomo's OpenVPN outbound (`transport/openvpn/lzo.go`), inside a GPL-3.0 combined work.
The person: replace it with a stub. The core's `go.mod` replaces the module with a small module of the
core's own with the same API, which refuses an LZO-compressed packet; OpenVPN without compression keeps
working, as OpenVPN 2.6 itself refuses compression by default since VORACLE.

## Core and plugin released, 2026-11-17

Core v0.2.24 (main e670ebc): `make notices` writes `THIRD_PARTY_GO_MODULES.txt`, every Go module the
release binaries link (142, the union of the android arm64/armv7/x86_64, linux, Windows DLL and
service builds, from the Makefile's own tags) with every licence its files name and their full texts;
an unrecognised licence file fails the run; CI fails when the file is stale; the release zip carries it.
`github.com/rasky/go-lzo` is replaced by the core's own stub (`third_party/nolzo`): an OpenVPN server
without compression works as before (the uncompressed marker never reaches the stub), one that sends a
compressed packet ends its link. A guard and CI refuse the upstream module.
Plugin v0.2.26 (6f5176d): the file as a package asset, `coreGoModuleNoticesAsset` names its key, CI
compares it with the pinned release.
Reviews: three rounds on the core (Opus), one on the plugin; the module set matched four real target
builds each time.

- Cost: core, domain-dev (Sonnet), about 173k tokens over three rounds, then a second domain-dev (Sonnet,
  high) about 127k; reviews (Opus, high) about 110k, 143k and 66k.

## Card (code, run 3: the app's licences)
Goal: About › Open-source licences shows the Go modules the core links, from the plugin's asset, and its
entries match what the shipped binary links; every `pubspec.lock` entry's licence and any traffic of its
own are checked and recorded here.
Out of scope: the release's sources (B-0157); Wintun beside the core (B-0496).
Domains: app-ui (the licences list), data (none), release (the audit's record).
Contract: `coreGoModuleNoticesAsset` from `package:glitch_vpn_core/glitch_vpn_core.dart` (plugin v0.2.26).
Design: the licences list as it stands (B-0158): one more entry in the core's group.
Copy: none expected; a builder that needs a string stops.
Flows: none; the coordinator reads About › Open-source licences on the phone and Windows.
Done when: the app pinned to plugin v0.2.26 (`pubspec.yaml` ref, `pubspec.lock`); the Go modules entry
in the core's group, read through `LicenseRegistry`; `tun2socks` gone from `component_licences.dart` and
its text from `assets/licenses/` (the main variant does not link it); `docs/map/vpn.md` and the licences
domain file say where the notices come from; the audit table (package, version, licence, traffic of its
own: none / what) for every `pubspec.lock` entry, with anything unexplained raised; `flutter analyze`
clean; the licences tests pass; the goldens that move redrawn and read.
Base: oss at 072f81a1.

## Audit, 2026-11-17

Run over `pubspec.lock` at plugin v0.2.26 (175 entries). Licence: the first LICENSE file in the pub cache
(`F:\dev\pub-cache`), classified by its text. GPL-3.0 compatibility: BSD-2/BSD-3, MIT, ISC, zlib and
Apache-2.0 are all compatible, and there is no GPL, LGPL, AGPL, MPL or unlicensed entry among the 175, so
every one is compatible. Traffic of its own: each package's `lib/` read for `dart:io` clients and sockets,
`package:http`, `dio`, WebSocket and analytics, crash-reporting or telemetry names; every hit was read, and
none starts a connection of its own at runtime, with the notes below. The shipped closure is wide because
`riverpod` depends on `test`, and so on `analyzer`, `coverage`, `vm_service`, `shelf` and `web_socket_channel`;
the compiler drops what the app never calls, and these are tooling.

**Direct, shipped** (29):
camera 0.12.1 BSD-3, collection 1.19.1 BSD-3, common_locale_data 2.2.1 MIT, crypto 3.0.7 BSD-3, cupertino_icons 1.0.9 MIT, drift 2.34.0 MIT, ffi 2.2.0 BSD-3, file_selector 1.1.0 BSD-3, flutter 0.0.0 BSD-3 (Flutter SDK), flutter_localizations 0.0.0 BSD-3 (Flutter SDK), flutter_riverpod 3.3.2 MIT, flutter_secure_storage 9.2.4 BSD-3, flutter_svg 2.3.0 MIT, glitch_vpn_core 0.2.26 MIT, intl 0.20.2 BSD-3, package_info_plus 9.0.1 BSD-3, path 1.9.1 BSD-3, path_provider 2.1.6 BSD-3, qr_flutter 4.1.0 BSD-3, riverpod_annotation 4.0.3 MIT, share_plus 12.0.2 BSD-3, slang 4.18.0 MIT, slang_flutter 4.18.0 MIT, sqlite3 3.5.0 MIT, url_launcher 6.3.2 BSD-3, vector_graphics 1.2.3 BSD-3, window_manager 0.5.2 MIT, yaml 3.1.3 MIT, zxing2 0.2.4 BSD-3

**Transitive, in a shipped package's dependency closure** (112):
_fe_analyzer_shared 99.0.0 BSD-3, analyzer 12.1.0 BSD-3, args 2.7.0 BSD-3, async 2.13.1 BSD-3, boolean_selector 2.1.2 BSD-3, camera_android_camerax 0.7.6 BSD-3, camera_avfoundation 0.10.3+1 BSD-3, camera_web 0.3.5+6 BSD-3, characters 1.4.1 BSD-3, charcode 1.4.0 BSD-3, cli_config 0.2.0 BSD-3, clock 1.1.2 Apache-2.0, code_assets 1.2.1 BSD-3, convert 3.1.2 BSD-3, coverage 1.15.1 BSD-3, cross_file 0.3.5+5 BSD-3, file 7.0.1 BSD-3, file_selector_android 0.5.2+11 Apache-2.0+BSD-3, file_selector_ios 0.5.3+6 BSD-3, file_selector_linux 0.9.4+1 BSD-3, file_selector_macos 0.9.5+1 BSD-3, file_selector_platform_interface 2.7.0 BSD-3, file_selector_web 0.9.5 BSD-3, file_selector_windows 0.9.3+6 BSD-3, fixnum 1.1.1 BSD-3, flutter_plugin_android_lifecycle 2.0.35 BSD-3, flutter_secure_storage_linux 1.2.3 BSD-3, flutter_secure_storage_macos 3.1.3 BSD-3, flutter_secure_storage_platform_interface 1.1.2 BSD-3, flutter_secure_storage_web 1.2.1 BSD-3, flutter_secure_storage_windows 3.1.2 BSD-3, flutter_web_plugins 0.0.0 BSD-3 (Flutter SDK), frontend_server_client 4.0.0 BSD-3, hooks 2.0.2 BSD-3, http 1.6.0 BSD-3, http_multi_server 3.2.2 BSD-3, http_parser 4.1.2 BSD-3, io 1.0.5 BSD-3, jni 1.0.3 BSD-3, jni_flutter 1.0.2 BSD-3, jni_util 1.0.0 BSD-3, js 0.6.7 BSD-3, json_annotation 4.12.0 BSD-3, leak_tracker 11.0.2 BSD-3, leak_tracker_flutter_testing 3.0.10 BSD-3, leak_tracker_testing 3.0.2 BSD-3, logging 1.3.0 BSD-3, matcher 0.12.19 BSD-3, material_color_utilities 0.13.0 Apache-2.0, meta 1.18.0 BSD-3, mime 2.0.0 BSD-3, native_toolchain_c 0.19.2 BSD-3, node_preamble 2.0.2 MIT+BSD-3, objective_c 9.5.0 BSD-3, package_config 2.2.0 BSD-3, package_info_plus_platform_interface 3.2.1 BSD-3, path_parsing 1.1.0 MIT, path_provider_android 2.3.1 BSD-3, path_provider_foundation 2.6.0 BSD-3, path_provider_linux 2.2.2 BSD-3, path_provider_windows 2.3.0 BSD-3, petitparser 7.0.2 MIT, platform 3.1.6 BSD-3, pool 1.5.2 BSD-3, pub_semver 2.2.0 BSD-3, qr 3.0.2 BSD-3, record_use 0.6.0 BSD-3, riverpod 3.3.2 MIT, screen_retriever 0.2.2 MIT, screen_retriever_linux 0.2.2 MIT, screen_retriever_macos 0.2.2 MIT, screen_retriever_platform_interface 0.2.2 MIT, screen_retriever_windows 0.2.2 MIT, serial_csv 0.5.2 MIT, share_plus_platform_interface 6.1.0 BSD-3, shelf 1.4.2 BSD-3, shelf_packages_handler 3.0.2 BSD-3, shelf_static 1.1.3 BSD-3, shelf_web_socket 3.0.0 BSD-3, sky_engine 0.0.0 BSD-3 (Flutter SDK), source_map_stack_trace 2.1.2 BSD-3, source_maps 0.10.13 BSD-3, source_span 1.10.2 BSD-3, stack_trace 1.12.1 BSD-3, state_notifier 1.0.0 MIT, stream_channel 2.1.4 BSD-3, stream_transform 2.1.1 BSD-3, string_scanner 1.4.1 BSD-3, term_glyph 1.2.2 BSD-3, test 1.31.0 BSD-3, test_api 0.7.11 BSD-3, test_core 0.6.17 BSD-3, typed_data 1.4.0 BSD-3, url_launcher_android 6.3.32 BSD-3, url_launcher_ios 6.4.1 BSD-3, url_launcher_linux 3.2.2 BSD-3, url_launcher_macos 3.2.5 BSD-3, url_launcher_web 2.4.3 BSD-3, url_launcher_windows 3.1.5 BSD-3, uuid 4.6.0 MIT, vector_graphics_codec 1.1.13 BSD-3, vector_graphics_compiler 1.3.0 BSD-3, vector_math 2.2.0 BSD-3+zlib, vm_service 15.2.0 BSD-3, watcher 1.2.1 BSD-3, web 1.1.1 BSD-3, web_socket 1.0.1 BSD-3, web_socket_channel 3.0.3 BSD-3, webkit_inspection_protocol 1.2.1 BSD-3, win32 5.15.0 BSD-3, xdg_directories 1.1.0 BSD-3, xml 6.6.1 MIT

**Direct dev** (14):
build_runner 2.15.1 BSD-3, camera_platform_interface 2.15.0 BSD-3, drift_dev 2.34.0 MIT, fake_async 1.3.3 Apache-2.0, flutter_lints 5.0.0 BSD-3, flutter_test 0.0.0 BSD-3 (Flutter SDK), glob 2.1.3 BSD-3, icon_font_generator 4.1.0 MIT, marionette_flutter 0.7.0 Apache-2.0, mocktail 1.0.5 MIT, path_provider_platform_interface 2.1.3 BSD-3, plugin_platform_interface 2.1.8 BSD-3, riverpod_generator 4.0.4 MIT, url_launcher_platform_interface 2.3.2 BSD-3

**Transitive, dev tooling only** (20):
analyzer_buffer 0.3.3 MIT, build 4.0.7 BSD-3, build_config 1.3.2 BSD-3, build_daemon 4.1.3 BSD-3, built_collection 5.1.1 BSD-3, built_value 8.12.6 BSD-3, checked_yaml 2.0.4 BSD-3, cli_util 0.4.2 BSD-3, code_builder 4.11.1 BSD-3, dart_style 3.1.8 BSD-3, freezed_annotation 3.1.0 MIT, graphs 2.3.2 BSD-3, lints 5.1.1 BSD-3, logger 2.7.0 MIT, mockito 5.6.4 Apache-2.0, pubspec_parse 1.5.0 BSD-3, recase 4.1.0 BSD-2, riverpod_analyzer_utils 1.0.0-dev.10 MIT, source_gen 4.2.4 BSD-3, sqlparser 0.44.5 MIT


Traffic, by package (none unless stated):
- `http`, `web_socket_channel`, `web_socket`, `shelf*`, `vm_service`, `test*`, `build_daemon`, `coverage`,
  `webkit_inspection_protocol`, `marionette_flutter`: HTTP and socket libraries or dev servers; nothing in the app's
  `lib/` imports `package:http` or a WebSocket, and a release build carries none of them (debug-only
  Marionette and the VM service listen on localhost).
- `flutter_svg`, `vector_graphics`: can fetch an SVG by URL (`SvgPicture.network`); the app calls neither,
  its SVGs are assets.
- `url_launcher`, `share_plus`: hand an address or a file to the system on a tap; no connection of their own.
- `camera`, `file_selector`, `qr_flutter`, `zxing2`: local capture and parsing.
- `sqlite3` (with `hooks: user_defines: sqlite3: source: sqlite3mc`): its build hook downloads a prebuilt
  SQLite3MultipleCiphers library from the package's release at build time (`lib/src/hook/compile/description.dart`);
  nothing at runtime.
- `flutter_riverpod`, `riverpod`, `logger`, `win32`, `web`, `drift`, `slang`, `icon_font_generator`,
  `native_toolchain_c`, `drift_dev`: the words "firebase", "dio", "sentry", "telemetry", "analytics" and "socket"
  appear in doc comments, API names (`win32`'s Winsock bindings) and JS interop names only.
- `glitch_vpn_core`: no Dart network client; the traffic is the core's, listed in CLAUDE.md's first hard rule.
- The app's own clients are `lib/data/geo`, `lib/data/net` (subscription, geo and check downloads), the addresses
  CLAUDE.md names; they are not packages.

Unexplained, raised for the person or the coordinator:
- The licence of the native SQLite3MultipleCiphers library `sqlite3` fetches at build time is not in the licences
  list, and the audit did not read it: the list's registry holds the `sqlite3` package's LICENSE (MIT, the Dart
  bindings) only.
- Core Go modules the notices file lists under more than one licence: `github.com/xtls/xray-core` (MIT, MPL-2.0),
  `github.com/metacubex/mihomo` (GPL-3.0, MIT), and a few `BSD-2-Clause, GPL-3.0, MIT` modules; the list keeps
  MPL-2.0 and GPL-3.0 for the two engines as before, and the notices file names every licence of every module.
- `LGPL-3.0 with static-linking exception` appears once among the Go modules (`github.com/juju/ratelimit` v1.0.2);
  it is GPL-3.0 compatible, and nothing is needed beyond the notice, but the person may want to read it.

## App merged, 2026-11-17

f510c474: the app pinned to plugin v0.2.26; the core's group lists the Go modules the core links, read
from the plugin's asset; tun2socks and its text gone; every other core entry checked against the
notices. 37b5bb5a: the row's name is a slang key («Модули Go»), the other component names stay literal;
the native SQLite3 Multiple Ciphers library (2.3.6 on SQLite 3.53.3, fetched by the `sqlite3` hook) is
listed with its own MIT text and its bundled notices (AEGIS, miniz, SHA-2, MD5, Argon2, and the public
domain parts), in the packages' group.

Audit: 175 `pubspec.lock` entries, all BSD, MIT, Apache-2.0, ISC or zlib, none GPL-incompatible; none
opens a connection of its own at run time (the `sqlite3` hook downloads its library at build time;
`flutter_svg` can fetch by URL and the app never asks it to). In the Go modules: xray-core «MIT,
MPL-2.0» and mihomo «GPL-3.0, MIT» keep their project licences on their own rows; `juju/ratelimit` is
LGPL-3.0 with a static-linking exception, compatible with the GPL-3.0 work.

Left: reading About › Open-source licences on a device (the next walk).

- Cost: fullstack (Sonnet), about 143k tokens, 65 calls, 10 minutes; the follow-up about 142k, 41 calls,
  9 minutes; copywriter about 64k.
