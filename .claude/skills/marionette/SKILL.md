---
name: marionette
description: Driving the running Glitch app by its widgets instead of screen coordinates — the Marionette debug entrypoint, its configuration, starting the app on the phone and on Windows, and which surfaces still need adb and screenshots. Load it before walking the app on a phone, an emulator or Windows.
---

# Driving the app through Marionette

`marionette-flutter-drive-app` is the reference for the package and its CLI (commands, selectors,
`help-ai`); it is installed by `dart run skills@ get --agent claude --skill marionette-flutter-drive-app`
(`.config/dart_skills/skills_config.json`) and never edited by hand. This file holds only what is
particular to this app and this machine.

`marionette_flutter` is a `dev_dependency`. `tool/qa/main_marionette.dart` is the only entrypoint that
imports it, and nothing under `lib/` does, so a release build never carries it.

## The configuration

`tool/qa/marionette_configuration.dart` teaches Marionette the design system. Text is matched exactly.

- Interactive: `GlitchSurface` and `GlitchSurfaceTarget` with a tap, `GlitchButton`, `ConnectButton`,
  `SelectServerButton`, `ChevronTextButton`, `GlitchField`, `GlitchToggle`, `GlitchCheckbox`.
- Text: a `GlitchField` is its placeholder (the typed value shows on the `TextField` inside it), a
  button its label or semantic label, a toggle or checkbox `on` or `off`, a `Tooltip` its message, a
  `Semantics` its label (Marionette lists a label but does not match it), which is how the side rail's and
  the bottom bar's items are named.
- `debugPrint` is routed into `get_logs` through a `PrintLogCollector`, and still prints. The app
  uses no `logging` or `logger` package.
- `shouldStopTraversalAtElement` stays unset.

A new interactive widget in `lib/core/ui/` or `lib/app/shell/` is added to this list in the same change,
or QA will not find it.

A control no text reaches is a gap in the configuration or a missing `Semantics` label in the app.

## Starting the app

- Windows: `flutter run -t tool/qa/main_marionette.dart -d windows` from the `F:` checkout, in the
  background with its output in a file; the line `A Dart VM Service on Windows is available at:
  http://127.0.0.1:<port>/<token>=/` names the address. The debug process is `glitch.exe`; an
  installed `glitch.exe` and its service are not yours to stop. Stop the run by the debug
  process's id, then `git checkout windows/flutter` (the run rewrites the plugin registrants).
  A walk that connects over TUN needs the app elevated from its start: an unelevated app relaunches
  itself through UAC on Connect, and the new process has no `flutter run` and no Marionette behind
  it. Where the session is unelevated, the person starts the run from an administrator shell with
  `--vmservice-out-file=<scratchpad file>`, and the walk reads the address from that file. Build it
  unelevated first (`flutter build windows --debug -t tool/qa/main_marionette.dart`), so the elevated
  run only relinks; when a build stops on missing `windows/flutter/ephemeral/cpp_client_wrapper`
  sources, `flutter pub get` and that build put them back. The
  installed `glitch.exe` is closed first, by the person, so two apps do not hold the TUN.
  A `glitch://` link reaches the debug run only by starting its `glitch.exe` again with the link as
  the argument (`build/windows/x64/runner/Debug/glitch.exe <link>`): the new process hands it to the
  running window and exits. `start glitch://…` goes to whatever the scheme is registered to, here the
  installed app.
- Android: `flutter build apk --debug -t tool/qa/main_marionette.dart` (it rewrites the plugin
  registrants too: `git checkout windows/flutter` after), then `adb install -r`, then
  `adb shell monkey -p io.github.glitchvpn.glitch.debug -c android.intent.category.LAUNCHER 1` (the launcher entry is an
  activity alias, `<application id>.launcher.Glitch` or its disguise, so `MainActivity` cannot be started by name;
  `android-device`; never an uninstall, `flutter run` falls back to one). The address is in `adb logcat -d | grep "VM service is
  listening"`, and `adb forward tcp:<port> tcp:<port>` reaches it. A build started from the ordinary
  entrypoint has no Marionette: start the app again from this one. Stop it with
  `adb shell am force-stop`, and remove your own forward with `adb forward --remove tcp:<port>`: never
  `--remove-all`, which takes another agent's forward with it. Go back with `press-back-button`, never
  `adb shell input keyevent KEYCODE_BACK`: on the home screen it ends the activity and the VM service with
  it (`am start -n …` brings the same address back). A settings sub-view such as Routing has no route
  to pop either: Back there ends the activity too, so leave it by its own back control.
- For a [fake-provider refresh walk](../../../docs/qa/fake-provider.md), add
  `--dart-define=GLITCH_REFRESH_MINUTES=2` to the `flutter build apk` line above or to `flutter run`
  on Windows.
- Android TV: a Marionette tap, by text or by coordinates, does nothing on the stick (2026-11-24, 2026-12-15).
  Drive the TV with D-pad keys, `adb shell input keyevent`, about 5 s apart (some are still lost), and read it
  through Marionette's listing and screenshots.
- A walk with thousands of servers runs on a profile build, not a debug one: a debug build keeps every emitted
  Riverpod state through the DevTools hook (`RiverpodDevtool.instance.frames`), so a 4 000-server list grows the
  heap by about 1 GB per ping run and the 1 GB TV stick's low-memory killer ends the app. In a profile build
  Marionette's screenshots fail (`LateInitializationError`) while its taps work: take screenshots with
  `adb exec-out screencap`.
- A hot restart of the Windows debug app leaves a black window: restart the app whole.
- The CLI is `dart pub global activate marionette_cli`, once; `--uri ws://127.0.0.1:<port>/<token>=/ws`.

## PowerShell 5.1

- `marionette` is found from PowerShell, not from Git Bash.
- Set `[Console]::OutputEncoding=[Text.Encoding]::UTF8` before a listing or an argument with Cyrillic.
- A `.ps1` script holding Cyrillic is saved as UTF-8 with a BOM: without it PowerShell 5.1 reads it in the
  system code page and fails to parse it.
- An empty quoted argument is dropped: clear a field with `--input=`.
- PowerShell 5.1 strips the double quotes inside a native argument: a JSON sent with `--input` loses all
  of them unless each is escaped as `\"`.
- A multi-line value, a config pasted into the add field, loses its newlines through the
  `marionette.bat` shim, and any value holding `&` (a share link's query) is cut at the first `&`,
  since cmd reads the rest as another command: run the snapshot with the SDK's own
  `F:\dev\flutter\bin\cache\dart-sdk\bin\dart.exe` (not the `dart.bat` shim),
  `<dart.exe> $env:PUB_CACHE\global_packages\marionette_cli\bin\marionette.dart-<version>.snapshot …`,
  and pass the value as its own argument, `--input "<text>"`: `--input=<multi-line>` reads as a
  missing option.
- `adb exec-out screencap -p > file` corrupts the PNG through PowerShell's pipe: `cmd /c "adb exec-out
  screencap -p > file"`. `Start-Process adb` returns the Chocolatey shim's id; the real `adb.exe` it
  starts is a child and is stopped by its own id.
- `take-screenshots --output` takes a file, not a directory, and the app's DPI scaling hides in
  `GetClientRect` from an unaware PowerShell: read the window's logical size from the bounds
  Marionette lists.
- A listing is long: filter it (`Select-String 'Type: (Text|Glitch)'`), and do not pipe it into
  `Select-Object -First` unless a non-zero exit code does not matter.

## Overflows

`get-logs` does not carry a `RenderFlex` overflow: only the `flutter run` output does, so a walk that
hunts one keeps that output in a file and greps it after each step. Flutter prints an error in full only
for the first of a session and one line («Another exception was thrown») after that, and a Marionette tap
on a missing element counts as that first error: `hot-reload` resets the count, and the step repeated
then prints the widget and its constraints.

## What still needs adb and screenshots

Marionette sees the Flutter view only. The VPN consent dialog, the installer's confirmation, the
notification shade, the status bar, another app, the tray, UAC and the installed service are system
surfaces: `adb shell input tap` and a screenshot on the phone (`android-device`), the console and the
window tools on Windows (`windows-host`). Connecting is not tried through Marionette: the first
connect raises the consent dialog. What the screen draws — an overflow stripe, a golden's twin — is a
screenshot too; an overflow also reaches `get_logs` once Marionette is connected, but a line printed
before the first connection is only in the `flutter run` output.

## Traps in the routing screen

- The rules' text editor saves when the field loses focus, and on the phone the bottom bar covers the
  field with the keyboard up: tap a label (the section's title) to leave the field before switching back
  to the table.
- A label can appear twice on one screen (`proxy` is both the catch-all's segment and an outcome): tap by
  the coordinates of the element the listing names, not by its text.
- Routing changes apply on the next connect: disconnect and connect again before measuring a rule.
- `press-key enter` does not reach a multi-line field's Enter on Windows: a real Enter there goes through
  the window (SendKeys), one key per call — a `{TAB 30}` burst once typed into the search field.
- Ticking a row's checkbox puts the selection bar above the rows and moves every row under it: list
  again before the second tap.

## Traps on the phone

- `press-back-button` on the phone's Home sends the app to the background, which recreates the activity and
  resets the chosen group.
- `scroll-to` and `swipe` do not move the phone's Settings list: `adb shell input swipe 540 1800 540
  400` does.
- A multi-line field (a check address, a rule) set with `enter-text` falls out of step with Gboard: its
  Enter then replaces the text with a newline. Type through the keyboard (`adb shell input text`), or
  `enter-text --focused` and then tap outside the field; a field that validates does so when it loses
  focus.
- A toast lasts about four seconds; a tap where it stood after it has gone lands on the sheet's scrim and
  closes the sheet. Find the toast in the listing before tapping its action.
- Once the keyboard rises, the sheet moves up: a tap at a field's old coordinates lands on the scrim
  and closes the sheet. `press-key --key tab` moves from one field to the next reliably (2026-11-23).
- An app started hours ago has lost its «VM service is listening» line from logcat (another app's, Fob's
  included, may be the only one left), and its port answers 403 without the token. `am force-stop` and
  `am start` print a new line; where a restart would disturb what is being kept (a VPN session), drive
  the step with `uiautomator dump`, `input tap` and `input text` instead.
- A process the system started — a boot or an update through the plugin's receivers — runs a headless engine with no
  VM service, so Marionette has nothing to attach to until the app is force-stopped and started from its launcher
  (2026-12-08, the TV stick). Check what a system start did from logcat and `dumpsys connectivity` first, then restart.
