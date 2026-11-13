// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/services.dart';

// The same name is `SYSTEM_SETTINGS_CHANNEL` in `MainActivity.kt`.
const _systemSettings = MethodChannel('app.glitch.vpn/system_settings');

/// The OS line of a diagnostics report. Android's own version string is the
/// kernel's, which names the firmware build, so there it is the release the
/// user knows (`Android 14`); Windows reads `Windows <version>`, and any other
/// platform its own name and version.
Future<String> describeOperatingSystem({
  bool? isAndroid,
  bool? isWindows,
}) async {
  if (!(isAndroid ?? Platform.isAndroid)) {
    return switch (isWindows ?? Platform.isWindows) {
      true => 'Windows ${Platform.operatingSystemVersion}',
      false => '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
    };
  }
  try {
    final release = await _systemSettings.invokeMethod<String>('osRelease');
    if (release != null && release.isNotEmpty) return 'Android $release';
  } on PlatformException {
    // The report says only the platform.
  } on MissingPluginException {
    // The same.
  }
  return 'Android';
}
