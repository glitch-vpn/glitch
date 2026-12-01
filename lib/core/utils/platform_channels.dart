// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';

// Channels more than one file of the app talks to; each name is also a constant
// in `MainActivity.kt`.

/// `DOCUMENTS_CHANNEL`: saving a file through the system's picker, reading a
/// picked file up to a limit, and whether any app opens a document.
/// `openDocument` answers `{bytes}`, null for a closed dialog, or the error
/// `TOO_LARGE`, `READ_FAILED`, `NO_PICKER` or `BUSY`.
const documentsChannel = MethodChannel('io.github.glitchvpn/documents');

/// `TELEVISION_CHANNEL`: whether the device is a television, and the keyboard
/// a television's text field shows.
const televisionChannel = MethodChannel('io.github.glitchvpn/television');

/// `DEVICE_CHANNEL`: the device's own facts: the name its user gave it, how much
/// memory it has, and on Windows whether the system has animations off, which
/// the runner also pushes. Named also in `MainActivity.kt` and
/// `windows/runner/flutter_window.cpp`. A channel has one Dart handler, and
/// `systemAnimationsDisabledProvider` holds it for those pushes.
const deviceChannel = MethodChannel('io.github.glitchvpn/device');
