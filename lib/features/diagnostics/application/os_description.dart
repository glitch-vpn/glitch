// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/services.dart';

import '../../../data/vpn/system_kill_switch.dart' show systemSettingsChannel;

/// The OS line of a diagnostics report. Android's own version string is the
/// kernel's, which names the firmware build, so there it is the release the
/// user knows (`Android 14`); Windows reads `Windows <major>.<minor>.<build>`, and any other
/// platform its own name and version.
Future<String> describeOperatingSystem({
  bool? isAndroid,
  bool? isWindows,
  String? operatingSystemVersion,
}) async {
  if (!(isAndroid ?? Platform.isAndroid)) {
    return switch (isWindows ?? Platform.isWindows) {
      true => _windowsName(
        operatingSystemVersion ?? Platform.operatingSystemVersion,
      ),
      false => '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
    };
  }
  try {
    final release = await systemSettingsChannel.invokeMethod<String>(
      'osRelease',
    );
    if (release != null && release.isNotEmpty) return 'Android $release';
  } on PlatformException {
    // The report says only the platform.
  } on MissingPluginException {
    // The same.
  }
  return 'Android';
}

/// `Windows 10.0.22631` from `"Windows 10 Pro" 10.0 (Build 22631)`, whose
/// quoted edition name says 10 on Windows 11; the build number tells them apart.
String _windowsName(String version) {
  final match = RegExp(r'(\d+)\.(\d+)\s*\(Build (\d+)\)').firstMatch(version);
  if (match == null) return 'Windows';
  return 'Windows ${match[1]}.${match[2]}.${match[3]}';
}
