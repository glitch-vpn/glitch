// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';

// Channels more than one file of the app talks to.

/// LauncherDisguise.kt handles getIdentity, setIdentity and isDisguised.
const launcherChannel = MethodChannel('io.github.glitchvpn/launcher');

/// `DOCUMENTS_CHANNEL`: saving a file through the system's picker, reading a
/// picked file up to a limit, and whether any app opens a document.
/// `openDocument` answers `{bytes}`, null for a closed dialog, or the error
/// `TOO_LARGE`, `READ_FAILED`, `NO_PICKER` or `BUSY`.
const documentsChannel = MethodChannel('io.github.glitchvpn/documents');

/// `TELEVISION_CHANNEL`: the keyboard a television's text field shows.
const televisionChannel = MethodChannel('io.github.glitchvpn/television');

/// `DEVICE_CHANNEL`: the device's own facts: the name its user gave it, how much
/// memory it has, and on Windows the work area under the window and whether the
/// system has animations off, a change of which the runner also pushes. Named
/// also in `MainActivity.kt` and
/// `windows/runner/flutter_window.cpp`. A channel has one Dart handler, and
/// `systemAnimationsDisabledProvider` holds it for those pushes.
const deviceChannel = MethodChannel('io.github.glitchvpn/device');

/// `Notices.CHANNEL`: the notices posted to Android's shade. Dart calls
/// `createChannels`, `post`, `cancel`, `activeIds`, `channelStates`, `openChannel` and
/// `takeLaunchNotice`; the
/// host calls `opened` with the id of a notice a tap on the shade opened.
const noticesChannel = MethodChannel('io.github.glitchvpn/notices');

/// `BackgroundRefresh.CHANNEL`: the periodic refresh. In the activity's engine
/// Dart calls `schedule` and `cancel` and the host calls `runDue` and
/// `refreshed`; in the headless engine Dart calls `done`.
const backgroundChannel = MethodChannel('io.github.glitchvpn/background');

/// `SelfUpdate.CHANNEL`: the GitHub flavour's self-update bridge on Android.
/// Reports `supportedAbis`, checks and opens unknown-sources settings, installs
/// a verified APK through `PackageInstaller`.
const selfUpdateChannel = MethodChannel('io.github.glitchvpn/self_update');

/// `SecretClipboard.CHANNEL`: `copy` puts a text on the clipboard marked as a
/// secret. Named also in `windows/runner/flutter_window.cpp`.
const secretClipboardChannel = MethodChannel(
  'io.github.glitchvpn/secret_clipboard',
);
