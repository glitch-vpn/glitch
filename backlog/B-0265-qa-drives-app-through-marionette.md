# B-0265: QA drives the app through its widgets, not through screen coordinates

Domain: tooling, platform
Kind: idea
Weight: gets in the way
Found: 2026-10-26, the person, on how the QA agent walks the app
Related: B-0256
Milestone: none

## What happens

The QA agent and the coordinator walk the app on the phone by screenshot, reading coordinates off the
image and pressing them with `adb shell input tap` (`android-device` skill). Every step is a
screenshot round trip, a coordinate breaks when anything covers the control (another app's floating
window did on 2026-10-26), text cannot be typed into a field reliably, and the Windows app has no
driver at all.

## What should happen

A trial of Marionette (LeanCode's `marionette_flutter` and its CLI/MCP, Apache-2.0): the agent reads
the app's interactive elements as text and taps, types and scrolls by text or key, on the phone and on
Windows. It runs only in a debug run the agent starts, through an entrypoint outside `lib/` with the
package as a dev dependency, so no release build carries it. System surfaces (VPN consent, the
installer, notifications, the tray, UAC) stay on adb and screenshots.

The trial walks one flow of `docs/qa/agent-flows.md` both ways and compares steps and tokens; if it
holds, the `android-device` skill, a Windows counterpart and the `qa` agent are rewritten around it.

## Outcome

It holds. Taken in as a `dev_dependency` (`marionette_flutter` 0.7.0, Apache-2.0) with the entrypoint
`tool/qa/main_marionette.dart`; the agent side is the `marionette_cli` 0.7.0 global executable
(`dart pub global activate marionette_cli`), run against the VM service URI — no restart of the session.
The `marionette` skill carries the how-to; `qa.md`, `agent-flows.md`, `android-device` and
`windows-host` point to it.

- **Licences:** marionette_flutter, _cli and _mcp Apache-2.0; mcp_dart MIT; vm_service, meta, web, args,
  logging, path, stack_trace BSD-3-Clause. The app takes only marionette_flutter (and its meta and web,
  already present). Its only network code is a localhost screencast socket the CLI asks for; no
  telemetry.
- **No release carries it:** `flutter pub deps --no-dev` names no marionette package; nothing under
  `lib/` imports it; the release AOT `libapp.so` of every ABI holds no `marionette` string.
  `flutter build apk --release` stops at signing on this machine (no release keystore), after the
  compile.
- **No `lib/` change:** `lib/main.dart` already calls `WidgetsFlutterBinding.ensureInitialized`, which
  returns the binding the entrypoint created first. The mascot button is listed as an `InkWell` over its
  label text and the server-select row has a `Semantics` label, so no key or Semantics was added. A text
  field has neither key nor identifier, so it is tapped by bounds then typed with `--focused`.
- **Phone walk** (home, picker K10, provider K11, type, clear, Auto, home): Marionette 11 shell calls,
  no screenshot read, 4 failed commands (the CLI has no `--type` for `enter-text`; a placeholder is not
  matched by `--text`, twice; an empty `--input` is dropped by PowerShell 5.1), all about addressing the
  field. adb: 11 calls, 6 screenshots read, no failure, but another app's floating window sat over the
  lower part of five of the six screens, and Cyrillic cannot be typed with `input text`. Once the
  field's addressing is known Marionette is 7 calls.
- **Windows walk** (advanced shell: its table's search, type, clear, Auto row): 3 calls after the
  listing, no failure, the lone `TextField` is tapped `--type TextField`. The app was stopped by its
  process id afterwards.
- **Not tried:** connecting (the consent dialog is a system surface), the tray, UAC, the installer.
- **Found:** the advanced shell's servers table head (`servers_table.dart:302`) overflows by 36 to 44 px
  in the window the debug run opened, a defect to file separately.
- **Second pass, with the design system taught** (`tool/qa/marionette_configuration.dart`): a field is
  found by its placeholder, a rail item by its tooltip, a bottom-bar item by its `Semantics` label (the
  unselected ones had no text at all, so `_BottomBarItem` gained one; it is also what a screen reader
  was missing). Phone walk (home, picker, provider, type, clear, Auto, home): 11 Marionette calls,
  0 failures, 0 screenshots read, Cyrillic typed without trouble. Against the first pass's 11 calls with
  4 failures, and 7 once the field was known. Windows walk (advanced shell: search by placeholder, type,
  clear, Auto row; Settings, a switch toggled and back, its state read as `on`/`off`): 12 calls, 0
  failures in addressing (two more calls were a mistaken `take-screenshots` without `--output`).
  Settings has no tabs in the advanced shell; the switch is on the page.
- **Not reachable by text:** the interface-scale tiles in Settings (unlabelled gesture detectors).
  `get_logs` was wired but empty: nothing logged during the walk.
- **Overflow on Windows** (advanced shell): client 1180x730 logical at 150 % display scale (144 dpi),
  interface scale 100 %. `servers_table.dart:302` logged 14 overflows of 36 to 44 px at startup, from a
  row laid out 288 px wide, while the table is 648 px wide once settled and its head texts end inside
  it, so the stripe appears to belong to the window's first narrow layout; not confirmed by a
  screenshot.

## Done

cfd1cf2a, 4bd3784a, 88639600: a QA run starts the app from `tool/qa/main_marionette.dart` and drives it
by its widgets; the vendored `marionette-flutter-drive-app` skill sits beside the project's `marionette`
skill. The gaps the first walk found are filed (B-0266, B-0267, B-0268).
