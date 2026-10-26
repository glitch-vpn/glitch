---
name: marionette
description: Driving the running Glitch VPN app by its widgets instead of screen coordinates — the Marionette debug entrypoint, the marionette CLI against the VM service, tapping and typing by text, and which surfaces still need adb and screenshots. Load it before walking the app on a phone, an emulator or Windows.
---

# Driving the app through Marionette

Marionette's own skill, `marionette-flutter-drive-app`, is the reference for the package and its CLI;
this one holds only what is particular to this app and this machine. That skill is installed from the
package by `dart run skills@ get --agent claude --skill marionette-flutter-drive-app`, recorded in
`.config/dart_skills/skills_config.json`, and never edited by hand: the same command, after the
package moves, brings it level.

The app is read as text — its interactive elements, their labels and bounds — and tapped, typed into
and scrolled by text, key or position, on the phone and on Windows alike. No screenshot is needed to
find a control, and a floating window of another app does not hide one from it. It runs in a debug
build only: `marionette_flutter` is a `dev_dependency`, and `tool/qa/main_marionette.dart` is the one
file that imports it. Nothing under `lib/` does, so a release build never carries it.

## Starting the app

- Windows: `flutter run -t tool/qa/main_marionette.dart -d windows`, in the background, its output in a
  file. The line `A Dart VM Service on Windows is available at: http://127.0.0.1:<port>/<token>=/`
  names the address.
- Android: `flutter build apk --debug -t tool/qa/main_marionette.dart`, then
  `adb install -r` and `adb shell am start -n app.glitch.vpn.debug/app.glitch.vpn.MainActivity`
  (`android-device`, never an uninstall: `flutter run` falls back to one when an install fails).
  The address is in `adb logcat -d | grep "VM service is listening"`; `adb forward tcp:<port> tcp:<port>`
  reaches it. A running debug build started from the ordinary entrypoint has no Marionette: start the
  app again from this one.
- The agent's side is the `marionette` CLI, `dart pub global activate marionette_cli` once, and needs
  no restart of the session: every command is `marionette --uri ws://127.0.0.1:<port>/<token>=/ws <command>`.
  Under Windows PowerShell 5.1 it is `marionette`, not found from Git Bash.

## Commands

- `get-interactive-elements` lists what can be tapped: type, text or label, bounds. Read it after
  every step instead of a screenshot; filter the output (`Where-Object { $_ -match 'Text:' }`) since the
  full list is long.
- `tap --text "<label>"`, `--key`, or `--x --y` from the bounds a listing gave. `--text` matches a
  `Text` or a `Semantics` label, so a row, a tab and an icon button with a tooltip are tapped by name.
- A text field has no key and its placeholder is not matched by `--text`: tap it by its bounds, then
  `enter-text --focused --input "<text>"`. Clearing is `--input=` with nothing after the `=`; PowerShell
  5.1 drops an empty quoted argument.
- `press-back-button`, `scroll-to`, `swipe`, `press-key`, `take-screenshots`, `get-logs`, `hot-reload`
  and `marionette help-ai` for the rest.
- The mascot connect button is an `InkWell` over the text of its label: it is listed and tapped by
  that text. Connecting is not tried here: the first connect raises the system's consent dialog.

## What still needs adb and screenshots

Marionette sees the Flutter view only. The VPN consent dialog, the installer's confirmation, the
notification shade, the status bar, another app, the tray, UAC and the installed service are system
surfaces: `adb shell input tap` and a screenshot on the phone (`android-device`), the console and the
window tools on Windows (`windows-host`). A look at what the screen really draws — an overflow stripe,
a golden's twin — is a screenshot too.

The trial that settled this (B-0265): the same walk of the home screen, the server picker, a provider's
list, its search and Auto took about eleven calls either way. Through adb it read six screenshots; through
Marionette none, and the one stumble was finding how to address the search field.
